import Foundation
import ComposableArchitecture

struct FocusSessionClient: Sendable {
    var load: @Sendable () -> FocusSessionSnapshot? = { nil }
    var save: @Sendable (FocusSessionSnapshot?) -> Void = { _ in }
}

extension FocusSessionClient: DependencyKey {
    static let liveValue = Self(
        load: {
            guard let data = UserDefaults.standard.data(forKey: "rhythm.activeSession.v1") else { return nil }
            return try? JSONDecoder().decode(FocusSessionSnapshot.self, from: data)
        },
        save: { snapshot in
            if let snapshot, let data = try? JSONEncoder().encode(snapshot) {
                UserDefaults.standard.set(data, forKey: "rhythm.activeSession.v1")
            } else if snapshot == nil {
                UserDefaults.standard.removeObject(forKey: "rhythm.activeSession.v1")
            }
        }
    )
    static let testValue = Self()
}
extension DependencyValues {
    var focusSessionClient: FocusSessionClient {
        get { self[FocusSessionClient.self] }
        set { self[FocusSessionClient.self] = newValue }
    }
}
