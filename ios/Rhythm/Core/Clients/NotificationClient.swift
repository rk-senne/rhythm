import Foundation
import ComposableArchitecture

@DependencyClient
struct NotificationClient {
    var requestAuthorization: @Sendable () async throws -> Bool = { true }
    var scheduleRitualReminder: @Sendable (Date) async throws -> Void
    var cancelRitualReminder: @Sendable () async -> Void = {}
}

extension NotificationClient: DependencyKey {
    static let liveValue = NotificationClient(
        requestAuthorization: {
            try await UNUserNotificationCenter.current()
                .requestAuthorization(options: [.alert, .sound, .badge])
        },
        scheduleRitualReminder: { date in
            let center = UNUserNotificationCenter.current()
            let settings = await center.notificationSettings()
            guard settings.authorizationStatus == .authorized || settings.authorizationStatus == .provisional else { return }
            guard !Task.isCancelled else { return }
            let content = UNMutableNotificationContent()
            content.title = "Time for your ritual"
            content.body = "Breathe, hydrate, and reflect."
            content.sound = .default
            let trigger = UNTimeIntervalNotificationTrigger(
                timeInterval: max(1, date.timeIntervalSinceNow), repeats: false
            )
            let request = UNNotificationRequest(identifier: "rhythm.active-focus", content: content, trigger: trigger)
            try await center.add(request)
        },
        cancelRitualReminder: {
            UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ["rhythm.active-focus"])
        }
    )
}

import UserNotifications

extension DependencyValues {
    var notificationClient: NotificationClient {
        get { self[NotificationClient.self] }
        set { self[NotificationClient.self] = newValue }
    }
}
