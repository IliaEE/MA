import SwiftUI

@main
struct MathAlarmApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    @StateObject private var alarmManager = AlarmManager()
    @StateObject private var audioService = AudioService()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(alarmManager)
                .environmentObject(audioService)
                .onAppear {
                    NotificationService.shared.requestPermission()
                }
                .onReceive(NotificationCenter.default.publisher(for: .alarmTriggered)) { notification in
                    if let alarmIDString = notification.userInfo?["alarmID"] as? String,
                       let alarmID = UUID(uuidString: alarmIDString),
                       let alarm = alarmManager.alarms.first(where: { $0.id == alarmID }) {
                        alarmManager.triggerAlarm(alarm)
                    }
                }
        }
    }
}
