#if DEBUG
import Foundation

/// Keeps every brief the cloud model writes, with exactly what it was
/// sent, as a file on the device. Debug builds only.
///
/// The files are for comparing models later: the same inputs can be run
/// through Apple's cloud model once it is available, and its briefs set
/// beside the ones kept here. Each file is one JSON document in the app's
/// Documents folder, under `CoachBriefSamples`, named by time and
/// exercise. Delete the ones not worth keeping.
enum BriefSampleLog {
    /// One saved brief: what went in, what came out, and whether the
    /// number check passed.
    private struct Sample: Encodable {
        let date: Date
        let model: String
        let exercise: String
        let instructions: String
        let facts: String
        let text: String
        let unknownNumbers: [String]
        let slotProblems: [String]
    }

    /// Saves one brief. A failure to save is only printed: losing a sample
    /// must never get in the way of showing the brief.
    static func save(model: String, exercise: String, instructions: String, facts: String, text: String, unknownNumbers: [String], slotProblems: [String]) {
        let sample = Sample(
            date: .now,
            model: model,
            exercise: exercise,
            instructions: instructions,
            facts: facts,
            text: text,
            unknownNumbers: unknownNumbers,
            slotProblems: slotProblems,
        )
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        do {
            let folder = URL.documentsDirectory.appending(path: "CoachBriefSamples")
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            let stamp = Date.now.formatted(.iso8601.year().month().day().time(includingFractionalSeconds: false))
                .replacing(":", with: "-")
            let name = exercise.replacing(/[^A-Za-z0-9]+/, with: "-")
            let file = folder.appending(path: "\(stamp)-\(name)-\(model).json")
            try encoder.encode(sample).write(to: file)
            print("🟡 CoachAI: SAVED SAMPLE \(file.path())")
        } catch {
            print("🟡 CoachAI: could not save the sample: \(error)")
        }
    }
}
#endif
