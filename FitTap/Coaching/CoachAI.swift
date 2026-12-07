import Foundation
import FoundationModels

/// The one door to the language model for everything the coach says.
///
/// Screens never touch a model session. They ask this for words and get
/// them back; which model runs, how it is briefed, and what happens when
/// it can't answer all stay in here. Today it writes the suggestion card
/// on the progress screen and the notes under each new best on a finished
/// workout; the Analysis screen's cloud call belongs here too when it is
/// built.
///
/// The rules still decide. This only puts a decision that `CoachEngine`
/// already made into words, and when the model is missing or refuses it
/// hands back the fixed text from `SuggestionWording`, so a card is never
/// empty and never wrong about the advice.
///
/// Each card gets its own session, used once and thrown away. A session
/// remembers everything said in it: sharing one would let the last card's
/// wording leak into the next, and the on-device model's small memory
/// (about 4,096 tokens) would fill up after a few cards.
@MainActor
final class CoachAI {
    /// A session whose model is already loaded, waiting for the next card.
    private var warmSession: LanguageModelSession?

    /// Why the model can't write right now; nil when it can. Read fresh
    /// each time, since the user may turn Apple Intelligence on, or its
    /// download may finish, while the app is open.
    var unavailableReason: CoachAIUnavailableReason? {
        switch SystemLanguageModel.default.availability {
        case .available: nil
        case .unavailable(.deviceNotEligible): .notSupported
        case .unavailable(.appleIntelligenceNotEnabled): .turnedOff
        // Not ready, and any reason Apple adds later: both mean "on, but
        // not usable yet" as far as the user is concerned.
        case .unavailable: .notReady
        }
    }

    /// Loads the model ahead of time so the first words of a card come
    /// sooner. Call it when a card is likely soon, such as when the Stats
    /// tab opens; calling it again while a session is waiting does nothing.
    func prewarm() {
        guard warmSession == nil, case .available = SystemLanguageModel.default.availability else { return }
        let session = LanguageModelSession(instructions: SuggestionPrompt.instructions)
        session.prewarm()
        warmSession = session
    }

    /// Writes one suggestion card, piece by piece as the model produces it.
    ///
    /// Each value is the whole card so far: first a growing title, then the
    /// title with a growing message. Showing the latest value is all a
    /// screen has to do. The stream ends after the finished card.
    ///
    /// It never fails. If the model isn't available, refuses the request
    /// (its safety filter does that now and then, even for harmless text)
    /// or breaks off halfway, the last value is the fixed text for the same
    /// suggestion, replacing whatever was written so far.
    ///
    /// - Parameter weight: the weight of the latest session, already
    ///   formatted ("32.5 kg"). Nil skips the model and gives the fixed
    ///   text, since the title can't name a weight it doesn't have.
    func card(for suggestion: Suggestion, weight: String?) -> AsyncStream<SuggestionText> {
        let fixed = SuggestionWording.text(for: suggestion)
        let availability = SystemLanguageModel.default.availability
        guard let weight, case .available = availability else {
            Self.debugPrint("[on-device card] FIXED TEXT for \(suggestion). Weight: \(weight ?? "missing"). Model: \(availability)")
            return AsyncStream { continuation in
                continuation.yield(fixed)
                continuation.finish()
            }
        }

        let session = warmSession ?? LanguageModelSession(instructions: SuggestionPrompt.instructions)
        warmSession = nil
        let prompt = SuggestionPrompt.prompt(for: suggestion, weight: weight)
        Self.debugPrint("[on-device card] ASKING the on-device model for \(suggestion), weight \(weight)")

        return AsyncStream { continuation in
            let writing = Task {
                do {
                    var latest: SuggestionText?
                    for try await snapshot in session.streamResponse(to: prompt, generating: SuggestionCopy.self) {
                        // Nothing to show until the title has its first word.
                        guard let title = snapshot.content.title, !title.isEmpty else { continue }
                        let text = SuggestionText(title: title, message: snapshot.content.message ?? "")
                        latest = text
                        continuation.yield(text)
                    }
                    Self.debugPrint("[on-device card] WROTE: \(latest?.title ?? "nothing") | \(latest?.message ?? "")")
                } catch is CancellationError {
                    // The screen went away; there is nobody to show a card to.
                    Self.debugPrint("[on-device card] STOPPED: the screen went away before the card was finished")
                } catch {
                    Self.debugPrint("[on-device card] FIXED TEXT for \(suggestion). The model failed: \(error)")
                    continuation.yield(fixed)
                }
                continuation.finish()
            }
            // Leaving the screen stops the model instead of letting it
            // finish a card nobody will read.
            continuation.onTermination = { _ in writing.cancel() }
        }
    }

    /// Writes the note under one new best on a finished workout, piece by
    /// piece: each value is the whole note so far. Like `card(for:weight:)`
    /// it never fails: without the model, or if it refuses or breaks off,
    /// the last value is the fixed text from `NewBestWording`.
    func newBestNote(for facts: NewBestFacts) -> AsyncStream<String> {
        let fixed = NewBestWording.text(for: facts)
        let availability = SystemLanguageModel.default.availability
        guard case .available = availability else {
            Self.debugPrint("[on-device note] FIXED TEXT for the new best on \(facts.exerciseName). Model: \(availability)")
            return AsyncStream { continuation in
                continuation.yield(fixed)
                continuation.finish()
            }
        }
        // A session of its own: the suggestion card's waiting session is
        // briefed for suggestions.
        let session = LanguageModelSession(instructions: NewBestPrompt.instructions)
        let prompt = NewBestPrompt.prompt(for: facts)
        Self.debugPrint("[on-device note] ASKING the on-device model about the new best on \(facts.exerciseName)")

        return AsyncStream { continuation in
            let writing = Task {
                do {
                    var latest = ""
                    for try await snapshot in session.streamResponse(to: prompt, generating: NewBestCopy.self) {
                        guard let note = snapshot.content.note, !note.isEmpty else { continue }
                        latest = note
                        continuation.yield(note)
                    }
                    Self.debugPrint("[on-device note] WROTE: \(latest)")
                } catch is CancellationError {
                    Self.debugPrint("[on-device note] STOPPED: the screen went away before the note was finished")
                } catch {
                    Self.debugPrint("[on-device note] FIXED TEXT for the new best on \(facts.exerciseName). The model failed: \(error)")
                    continuation.yield(fixed)
                }
                continuation.finish()
            }
            continuation.onTermination = { _ in writing.cancel() }
        }
    }

    /// Says in the Xcode console which path a card took: written by the
    /// model, or the fixed text and why. The card looks the same to the
    /// user either way, so this is the only way to tell a model that isn't
    /// there from one that refused. Debug builds only.
    /// Whether a brief would be written by a cloud model right now. When
    /// false, `brief(for:fallback:model:)` only hands back its fallback, so a
    /// screen can skip the wait and keep its own text.
    var writesBrief: Bool { CoachCloudModel.isAvailable }

    /// Why there is no cloud model in this build, in a sentence; nil when
    /// there is one. For debug output only.
    var briefUnavailableNote: String? { CoachCloudModel.unavailableNote }

    /// Has the cloud model analyse an exercise's progression, and hands
    /// the text back piece by piece as it is written.
    ///
    /// Each value is the whole text so far. The stream never fails: with
    /// no cloud model its only value is `fallback`, and if the model
    /// errors or breaks off, `fallback` is the last value and replaces
    /// what was written.
    ///
    /// This is the one job that never touches the on-device model. It
    /// asks for free text, not a fixed shape, and for the deepest
    /// reasoning the model offers, since an analysis is worth a few
    /// seconds more.
    ///
    /// > Important: Nothing here stops a wrong number. The finished text
    /// > is compared with its facts (`BriefNumberCheck`) and any number
    /// > that wasn't given is printed, but the text is shown regardless.
    /// > That is fine while the writing is being judged in debug builds,
    /// > and must change before real users see it.
    ///
    /// - Parameter model: which cloud model writes it. The choice only
    ///   exists while models are being compared.
    func brief(for facts: BriefFacts, fallback: String, model: CoachCloudModelChoice) -> AsyncStream<String> {
        let name = model.modelID
        guard let session = CoachCloudModel.makeSession(instructions: BriefPrompt.instructions, model: model) else {
            Self.debugPrint("[cloud brief] NOT ASKED: \(CoachCloudModel.unavailableNote ?? "no cloud model")")
            return AsyncStream { continuation in
                continuation.yield(fallback)
                continuation.finish()
            }
        }
        let prompt = BriefPrompt.prompt(for: facts)
        Self.debugPrint("[cloud brief] ASKING \(name) about \(facts.exerciseName). Sent:\n\(prompt)")

        return AsyncStream { continuation in
            let writing = Task {
                do {
                    var latest = ""
                    let stream = session.streamResponse(
                        to: prompt,
                        contextOptions: ContextOptions(reasoningLevel: .deep),
                    )
                    for try await snapshot in stream {
                        guard !snapshot.content.isEmpty else { continue }
                        if latest.isEmpty {
                            Self.debugPrint("[cloud brief] FIRST WORDS arrived")
                        }
                        latest = snapshot.content
                        continuation.yield(latest)
                    }
                    guard !latest.isEmpty else {
                        Self.debugPrint("[cloud brief] SWIFT TEXT shown: the model answered with nothing")
                        continuation.yield(fallback)
                        continuation.finish()
                        return
                    }
                    let unknown = BriefNumberCheck.unknownNumbers(in: latest, facts: prompt)
                    Self.debugPrint("[cloud brief] \(name) WROTE:\n\(latest)")
                    Self.debugPrint(
                        unknown.isEmpty
                            ? "[cloud brief] number check: every number was in the facts"
                            : "[cloud brief] number check: NOT in the facts: \(unknown)"
                    )
                    #if DEBUG
                    BriefSampleLog.save(
                        model: name,
                        exercise: facts.exerciseName,
                        instructions: BriefPrompt.instructions,
                        facts: prompt,
                        text: latest,
                        unknownNumbers: unknown,
                    )
                    #endif
                } catch is CancellationError {
                    Self.debugPrint("[cloud brief] STOPPED: the screen went away before it was finished")
                } catch {
                    Self.debugPrint("[cloud brief] SWIFT TEXT shown. \(name) failed: \(error)")
                    continuation.yield(fallback)
                }
                continuation.finish()
            }
            continuation.onTermination = { _ in writing.cancel() }
        }
    }

    private nonisolated static func debugPrint(_ message: String) {
        #if DEBUG
        print("🟡 CoachAI: \(message)")
        #endif
    }
}
