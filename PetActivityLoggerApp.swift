import SwiftUI
import UserNotifications

@main
struct PetActivityLoggerApp: App {
    @State private var logger = PetActivityLogger()

    init() {
        NotificationManager.shared.requestAuthorizationIfNeeded()
        NotificationManager.shared.scheduleFeedingReminder(hour: 8, minute: 0)
        NotificationManager.shared.scheduleFeedingReminder(hour: 18, minute: 0)
    }

    var body: some Scene {
        WindowGroup {
            DashboardView(logger: logger)
        }
    }
}
