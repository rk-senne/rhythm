import Foundation
import ComposableArchitecture

struct RecoveryDraft: Codable, Equatable, Sendable {
    let sessionID: UUID
    let step: String
    let hydrated: Bool
    let didBreathe: Bool
    let journal: String
    let mood: String?
}

struct RecoveryDraftClient: Sendable {
    var load: @Sendable () -> RecoveryDraft? = { nil }
    var save: @Sendable (RecoveryDraft?) throws -> Void = { _ in }
}

extension RecoveryDraftClient: DependencyKey {
    private static func url() throws -> URL {
        let directory = try FileManager.default.url(for: .applicationSupportDirectory, in: .userDomainMask, appropriateFor: nil, create: true)
        var folder = directory.appendingPathComponent("RhythmPrivate", isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        var values = URLResourceValues()
        values.isExcludedFromBackup = true
        try folder.setResourceValues(values)
        return folder.appendingPathComponent("recovery-draft.json")
    }
    static let liveValue = Self(
        load: {
            guard let file = try? url(), let data = try? Data(contentsOf: file) else { return nil }
            return try? JSONDecoder().decode(RecoveryDraft.self, from: data)
        },
        save: { draft in
            let file = try url()
            if let draft {
                try JSONEncoder().encode(draft).write(to: file, options: [.atomic, .completeFileProtection])
            } else if FileManager.default.fileExists(atPath: file.path) {
                try FileManager.default.removeItem(at: file)
            }
        }
    )
    static let testValue = Self()
}

extension DependencyValues {
    var recoveryDraftClient: RecoveryDraftClient {
        get { self[RecoveryDraftClient.self] }
        set { self[RecoveryDraftClient.self] = newValue }
    }
}
