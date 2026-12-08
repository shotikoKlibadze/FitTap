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
    /// false, `brief(for:model:)` throws at once, so a screen can skip the
    /// wait and keep its own text.
    var writesBrief: Bool { CoachCloudModel.isAvailable }

    /// Why there is no cloud model in this build, in a sentence; nil when
    /// there is one. For debug output only.
    var briefUnavailableNote: String? { CoachCloudModel.unavailableNote }

    /// Has the cloud model write a coach's brief on an exercise, and hands
    /// it back piece by piece as it is written.
    ///
    /// Each value is the whole brief so far: first a growing analysis,
    /// then the choices one after another, each filling in as it is
    /// written. Showing the latest value is all a screen has to do.
    ///
    /// The stream throws when there is nothing to show: no cloud model in
    /// this build, an error from the model, or an empty answer. The screen
    /// then keeps its own Swift-written text.
    ///
    /// This is the one job that never touches the on-device model, and it
    /// asks for the deepest reasoning the model offers, since an analysis
    /// is worth a few seconds more.
    ///
    /// > Important: The model chooses the three choices and their numbers
    /// > itself. The finished brief is checked twice, for numbers that
    /// > weren't in its facts (`BriefNumberCheck`) and for a choice in the
    /// > wrong slot (`BriefSlotCheck`), but both only print what they find:
    /// > the brief is shown regardless. That
    /// > is fine while models are being compared in debug builds, and must
    /// > change before real users act on it.
    ///
    /// - Parameter model: which cloud model writes it. The choice only
    ///   exists while models are being compared.
    func brief(for facts: BriefFacts, model: CoachCloudModelChoice) -> AsyncThrowingStream<Brief, Error> {
        let name = model.modelID
        guard let session = CoachCloudModel.makeSession(instructions: BriefPrompt.instructions, model: model) else {
            Self.debugPrint("[cloud brief] NOT ASKED: \(CoachCloudModel.unavailableNote ?? "no cloud model")")
            return AsyncThrowingStream { $0.finish(throwing: CoachAIError.noCloudModel) }
        }
        let prompt = BriefPrompt.prompt(for: facts)
        Self.debugPrint("[cloud brief] ASKING \(name) about \(facts.exerciseName). Sent:\n\(prompt)")

        return AsyncThrowingStream { continuation in
            let writing = Task {
                do {
                    var latest: Brief?
                    let stream = session.streamResponse(
                        to: prompt,
                        generating: BriefCopy.self,
                        contextOptions: ContextOptions(reasoningLevel: .deep),
                    )
                    for try await snapshot in stream {
                        let brief = Self.brief(from: snapshot.content)
                        guard !brief.analysis.isEmpty else { continue }
                        if latest == nil {
                            Self.debugPrint("[cloud brief] FIRST WORDS arrived")
                        }
                        latest = brief
                        continuation.yield(brief)
                    }
                    guard let latest else {
                        Self.debugPrint("[cloud brief] SWIFT TEXT shown: \(name) answered with nothing")
                        continuation.finish(throwing: CoachAIError.emptyAnswer)
                        return
                    }
                    let text = Self.text(of: latest)
                    let unknown = BriefNumberCheck.unknownNumbers(in: text, facts: prompt)
                    Self.debugPrint("[cloud brief] \(name) WROTE:\n\(text)")
                    Self.debugPrint(
                        unknown.isEmpty
                            ? "[cloud brief] number check: every number was in the facts"
                            : "[cloud brief] number check: NOT in the facts: \(unknown)"
                    )
                    let slotProblems = BriefSlotCheck.problems(in: latest, history: facts.history)
                    Self.debugPrint(
                        slotProblems.isEmpty
                            ? "[cloud brief] slot check: each slot holds the right kind of choice"
                            : "[cloud brief] slot check: BROKEN: " + slotProblems.joined(separator: "; ")
                    )
                    #if DEBUG
                    BriefSampleLog.save(
                        model: name,
                        exercise: facts.exerciseName,
                        instructions: BriefPrompt.instructions,
                        facts: prompt,
                        text: text,
                        unknownNumbers: unknown,
                        slotProblems: slotProblems,
                    )
                    #endif
                    continuation.finish()
                } catch is CancellationError {
                    Self.debugPrint("[cloud brief] STOPPED: the screen went away before it was finished")
                    continuation.finish()
                } catch {
                    Self.debugPrint("[cloud brief] SWIFT TEXT shown. \(name) failed: \(error)")
                    continuation.finish(throwing: error)
                }
            }
            continuation.onTermination = { _ in writing.cancel() }
        }
    }

    /// Turns what the model has filled in so far into a `Brief`. A choice
    /// shows as soon as it has a title; whatever it is still missing is
    /// left empty.
    private nonisolated static func brief(from copy: BriefCopy.PartiallyGenerated) -> Brief {
        let slots: [(BriefSlot, BriefCopy.Choice.PartiallyGenerated?)] = [
            (.recommended, copy.recommended),
            (.harder, copy.harder),
            (.alternative, copy.alternative),
        ]
        let choices = slots.compactMap { slot, choice -> BriefChoice? in
            guard let choice, let title = choice.title, !title.isEmpty else { return nil }
            return BriefChoice(
                slot: slot,
                title: title,
                target: choice.target ?? "",
                weight: choice.weight.flatMap { $0 > 0 ? $0 : nil },
                reps: choice.reps.flatMap { $0 > 0 ? $0 : nil },
                reason: choice.reason ?? "",
                tags: choice.tags ?? [],
            )
        }
        return Brief(analysis: copy.analysis ?? "", choices: choices)
    }

    /// The brief as plain text, for the debug console, the number check and
    /// the saved samples.
    private nonisolated static func text(of brief: Brief) -> String {
        let choices = brief.choices.map { choice in
            let tags = choice.tags.isEmpty ? "" : " [\(choice.tags.map { "\($0)" }.joined(separator: ", "))]"
            return "\(choice.slot): \(choice.title) · \(choice.target)\(tags)\n   \(choice.reason)"
        }
        return ([brief.analysis, ""] + choices).joined(separator: "\n")
    }

    private nonisolated static func debugPrint(_ message: String) {
        #if DEBUG
        print("🟡 CoachAI: \(message)")
        #endif
    }
}
