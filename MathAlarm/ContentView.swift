import SwiftUI

struct ContentView: View {
    @EnvironmentObject var alarmManager: AlarmManager
    @EnvironmentObject var audioService: AudioService
    
    var body: some View {
        ZStack {
            AlarmListView()
            
            // Alarm dismiss overlay
            if alarmManager.showAlarmDismiss, let alarm = alarmManager.activeAlarm {
                AlarmDismissView(alarm: alarm)
                    .transition(.opacity)
                    .zIndex(100)
            }
        }
        .animation(.easeInOut(duration: 0.3), value: alarmManager.showAlarmDismiss)
    }
}
