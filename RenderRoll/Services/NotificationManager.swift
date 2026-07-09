import Foundation
import UserNotifications

enum NotificationManager {
    static func requestAuthorizationIfNeeded() async {
        do {
            let center = UNUserNotificationCenter.current()
            let settings = await center.notificationSettings()
            guard settings.authorizationStatus == .notDetermined else { return }
            _ = try await center.requestAuthorization(options: [.alert, .badge, .sound])
        } catch {
            print("Notification authorization failed: \(error)")
        }
    }

    static func scheduleDevelopmentComplete(for roll: FilmRoll) {
        guard let readyAt = roll.readyAt else { return }

        let content = UNMutableNotificationContent()
        content.title = "필름 현상이 완료됐어요"
        content.body = "\(roll.presentationDisplayName) 롤을 이제 확인할 수 있어요."
        content.sound = .default

        let interval = max(readyAt.timeIntervalSinceNow, 1)
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: interval, repeats: false)
        let request = UNNotificationRequest(
            identifier: "development-\(roll.id.uuidString)",
            content: content,
            trigger: trigger
        )

        UNUserNotificationCenter.current().add(request)
    }
}
