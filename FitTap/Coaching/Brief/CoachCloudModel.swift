import Foundation
import FoundationModels
#if DEBUG && canImport(ClaudeForFoundationModels)
import ClaudeForFoundationModels
#endif

/// The one place that says which large, server-side model writes the
/// coach's longer texts, such as the brief.
///
/// The shipping plan is Apple's Private Cloud Compute model, which needs
/// an entitlement Apple hasn't granted yet. Until then, debug builds can
/// stand in Claude for it, so the feature can be built and its writing
/// judged. Both are used through the same session type, so swapping one
/// for the other is a change to `makeSession` alone; `CoachAI` and the
/// screens never know which model answered.
///
/// > Important: Claude is debug-only and needs the developer's own API
/// > key, which reaches the app from the git-ignored
/// > `Config/Secrets.xcconfig` through the `ClaudeAPIKey` entry in
/// > Info.plist. A key is readable inside any app built with it, so this
/// > path is compiled out of release builds entirely. Without a key, or
/// > without the Claude package linked to the app, there is no cloud
/// > model and callers fall back to Swift-written text.
enum CoachCloudModel {
    /// A fresh session with the chosen cloud model, briefed with
    /// `instructions`; nil when no cloud model can be used in this build.
    static func makeSession(instructions: String, model choice: CoachCloudModelChoice) -> LanguageModelSession? {
        #if DEBUG && canImport(ClaudeForFoundationModels)
        guard let key = claudeAPIKey else { return nil }
        let name: ClaudeModel = switch choice {
        case .opus: .opus5_5
        case .sonnet: .sonnet5_5
        case .haiku: .haiku5_5
        }
        let model = ClaudeLanguageModel(name: name, auth: .apiKey(key))
        return LanguageModelSession(model: model, instructions: instructions)
        #else
        return nil
        #endif
    }

    /// Whether `makeSession` would give a session right now.
    static var isAvailable: Bool { unavailableNote == nil }

    /// Why there is no cloud model, in a sentence that names what to fix;
    /// nil when there is one. Only ever printed to the debug console, and
    /// it never contains the key itself.
    static var unavailableNote: String? {
        #if !DEBUG
        return "this is a release build, and Claude is debug-only"
        #elseif !canImport(ClaudeForFoundationModels)
        return "the ClaudeForFoundationModels library isn't linked to the FitTap target"
        #else
        guard let value = Bundle.main.object(forInfoDictionaryKey: "ClaudeAPIKey") as? String else {
            return "Info.plist has no ClaudeAPIKey entry"
        }
        if value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            // Debug.xcconfig sets a marker of its own, so an empty key can be
            // traced to one of two causes: the config never reached this
            // build, or it did and the secrets file gave it nothing.
            let probe = Bundle.main.object(forInfoDictionaryKey: "DebugConfigProbe") as? String
            guard probe == "attached" else {
                return """
                    the key is empty because Config/Debug.xcconfig was not applied to this build \
                    (its marker reads "\(probe ?? "nothing")"). Set it as the FitTap target's Debug configuration \
                    file, then clean the build folder and build again.
                    """
            }
            return """
                Config/Debug.xcconfig was applied, but it got no CLAUDE_API_KEY from Config/Secrets.xcconfig. \
                That file is missing, or its key line isn't exactly "CLAUDE_API_KEY = <your key>" on one line \
                with nothing after the key.
                """
        }
        if value.hasPrefix("$(") {
            return "the ClaudeAPIKey entry in Info.plist still reads \(value): the build setting was never filled in"
        }
        return nil
        #endif
    }

    #if DEBUG && canImport(ClaudeForFoundationModels)
    /// The key from Info.plist; nil when it is empty, or when the build
    /// setting behind it was never filled in and the entry still reads
    /// "$(CLAUDE_API_KEY)".
    private static var claudeAPIKey: String? {
        guard
            let value = Bundle.main.object(forInfoDictionaryKey: "ClaudeAPIKey") as? String,
            case let key = value.trimmingCharacters(in: .whitespacesAndNewlines),
            !key.isEmpty,
            !key.hasPrefix("$(")
        else { return nil }
        return key
    }
    #endif
}
