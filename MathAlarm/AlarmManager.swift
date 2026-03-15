import Foundation
import Combine

class AlarmManager: ObservableObject {
    @Published var alarms: [Alarm] = []
    @Published var activeAlarm: Alarm?
    @Published var showAlarmDismiss = false
    
    private let storageKey = "saved_alarms"
    
    init() {
        loadAlarms()
    }
    
    // MARK: - CRUD
    
    func addAlarm(_ alarm: Alarm) {
        alarms.append(alarm)
        if alarm.isEnabled {
            NotificationService.shared.scheduleAlarm(alarm)
        }
        saveAlarms()
    }
    
    func updateAlarm(_ alarm: Alarm) {
        if let index = alarms.firstIndex(where: { $0.id == alarm.id }) {
            alarms[index] = alarm
            if alarm.isEnabled {
                NotificationService.shared.scheduleAlarm(alarm)
            } else {
                NotificationService.shared.cancelAlarm(alarm)
            }
            saveAlarms()
        }
    }
    
    func deleteAlarm(_ alarm: Alarm) {
        NotificationService.shared.cancelAlarm(alarm)
        alarms.removeAll { $0.id == alarm.id }
        saveAlarms()
    }
    
    func toggleAlarm(_ alarm: Alarm) {
        var updated = alarm
        updated.isEnabled.toggle()
        updateAlarm(updated)
    }
    
    // MARK: - Trigger
    
    func triggerAlarm(_ alarm: Alarm) {
        activeAlarm = alarm
        showAlarmDismiss = true
    }
    
    func dismissAlarm() {
        if let alarm = activeAlarm, alarm.repeatDays.isEmpty {
            var updated = alarm
            updated.isEnabled = false
            updateAlarm(updated)
        }
        activeAlarm = nil
        showAlarmDismiss = false
    }
    
    // For demo/testing purposes
    func triggerTestAlarm() {
        let testAlarm = alarms.first ?? Alarm(
            hour: Calendar.current.component(.hour, from: Date()),
            minute: Calendar.current.component(.minute, from: Date()),
            label: "Test Alarm",
            difficulty: .medium
        )
        triggerAlarm(testAlarm)
    }
    
    // MARK: - Persistence
    
    private func saveAlarms() {
        if let encoded = try? JSONEncoder().encode(alarms) {
            UserDefaults.standard.set(encoded, forKey: storageKey)
        }
    }
    
    private func loadAlarms() {
        guard let data = UserDefaults.standard.data(forKey: storageKey),
              let decoded = try? JSONDecoder().decode([Alarm].self, from: data) else { return }
        alarms = decoded
    }
}
