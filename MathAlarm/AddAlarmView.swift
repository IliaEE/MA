import SwiftUI

enum AlarmEditMode: Identifiable {
    case add
    case edit(Alarm)
    
    var id: String {
        switch self {
        case .add: return "add"
        case .edit(let alarm): return alarm.id.uuidString
        }
    }
}

struct AddAlarmView: View {
    @EnvironmentObject var alarmManager: AlarmManager
    @Environment(\.dismiss) private var dismiss
    
    let mode: AlarmEditMode
    
    @State private var selectedTime = Date()
    @State private var label = "Alarm"
    @State private var repeatDays: Set<Weekday> = []
    @State private var difficulty: Difficulty = .medium
    @State private var showDeleteConfirmation = false
    
    private var isEditing: Bool {
        if case .edit = mode { return true }
        return false
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.duoBg.ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        timePickerSection
                        repeatSection
                        difficultySection
                        
                        if isEditing {
                            deleteButton
                        }
                    }
                    .padding(16)
                    .padding(.bottom, 100)
                }
                
                // Save button
                VStack {
                    Spacer()
                    Button(isEditing ? "Save Changes" : "Create Alarm") {
                        saveAlarm()
                    }
                    .buttonStyle(DuoGreenButtonStyle())
                    .padding(.horizontal, 16)
                    .padding(.bottom, 16)
                }
            }
            .navigationTitle(isEditing ? "Edit Alarm" : "New Alarm")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(.duoTextSecondary)
                }
            }
            .onAppear {
                loadExistingAlarm()
            }
            .alert("Delete Alarm?", isPresented: $showDeleteConfirmation) {
                Button("Delete", role: .destructive) {
                    if case .edit(let alarm) = mode {
                        alarmManager.deleteAlarm(alarm)
                    }
                    dismiss()
                }
                Button("Cancel", role: .cancel) {}
            }
        }
    }
    
    // MARK: - Time Picker
    
    private var timePickerSection: some View {
        VStack(spacing: 0) {
            DatePicker("Time", selection: $selectedTime, displayedComponents: .hourAndMinute)
                .datePickerStyle(.wheel)
                .labelsHidden()
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.white)
                .shadow(color: .black.opacity(0.04), radius: 6, y: 3)
        )
    }
    
    // MARK: - Repeat Days
    
    private var repeatSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("REPEAT")
                .font(.system(size: 12, weight: .bold, design: .rounded))
                .foregroundColor(.duoTextSecondary)
                .tracking(1)
            
            HStack(spacing: 8) {
                ForEach(Weekday.allCases, id: \.rawValue) { day in
                    Button {
                        if repeatDays.contains(day) {
                            repeatDays.remove(day)
                        } else {
                            repeatDays.insert(day)
                        }
                    } label: {
                        Text(day.initial)
                            .font(.system(size: 15, weight: .bold, design: .rounded))
                            .frame(width: 42, height: 42)
                            .foregroundColor(repeatDays.contains(day) ? .white : .duoTextSecondary)
                            .background(
                                Circle()
                                    .fill(repeatDays.contains(day) ? Color.duoGreen : Color.white)
                            )
                            .overlay(
                                Circle()
                                    .stroke(repeatDays.contains(day) ? Color.duoGreenDark : Color.duoGrayLight, lineWidth: 2)
                            )
                    }
                }
            }
            .frame(maxWidth: .infinity)
        }
    }
    
    // MARK: - Difficulty
    
    private var difficultySection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("DIFFICULTY")
                .font(.system(size: 12, weight: .bold, design: .rounded))
                .foregroundColor(.duoTextSecondary)
                .tracking(1)
            
            VStack(spacing: 8) {
                ForEach(Difficulty.allCases, id: \.rawValue) { diff in
                    let diffColor = difficultyColor(diff)
                    let diffBgColor = difficultyBgColor(diff)
                    
                    Button {
                        difficulty = diff
                    } label: {
                        HStack {
                            Text(diff.emoji)
                            Text(diff.rawValue)
                                .font(.system(size: 16, weight: .semibold, design: .rounded))
                                .foregroundColor(.duoText)
                            
                            Spacer()
                            
                            Text("\(diff.pairsCount) pairs")
                                .font(.system(size: 14, design: .rounded))
                                .foregroundColor(.duoTextSecondary)
                            
                            if difficulty == diff {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(diffColor)
                            }
                        }
                        .padding(16)
                        .background(
                            RoundedRectangle(cornerRadius: 14)
                                .fill(difficulty == diff ? diffBgColor.opacity(0.3) : Color.white)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 14)
                                .stroke(difficulty == diff ? diffColor : Color.duoGrayLight, lineWidth: difficulty == diff ? 2 : 1.5)
                        )
                    }
                }
            }
        }
    }
    
    private func difficultyColor(_ diff: Difficulty) -> Color {
        switch diff {
        case .easy: return .duoEasyGreen
        case .medium: return .duoYellow
        case .hard: return .duoRed
        }
    }
    
    private func difficultyBgColor(_ diff: Difficulty) -> Color {
        switch diff {
        case .easy: return .duoEasyGreenLight
        case .medium: return .duoOrangeLight
        case .hard: return .duoRedLight
        }
    }
    
    // MARK: - Delete Button
    
    private var deleteButton: some View {
        Button {
            showDeleteConfirmation = true
        } label: {
            HStack {
                Image(systemName: "trash")
                Text("Delete Alarm")
            }
            .font(.system(size: 16, weight: .semibold, design: .rounded))
            .foregroundColor(.duoRed)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.duoRedLight.opacity(0.5))
            )
        }
    }
    
    // MARK: - Logic
    
    private func loadExistingAlarm() {
        if case .edit(let alarm) = mode {
            let calendar = Calendar.current
            var components = calendar.dateComponents([.year, .month, .day], from: Date())
            components.hour = alarm.hour
            components.minute = alarm.minute
            if let date = calendar.date(from: components) {
                selectedTime = date
            }
            label = alarm.label
            repeatDays = alarm.repeatDays
            difficulty = alarm.difficulty
        }
    }
    
    private func saveAlarm() {
        let calendar = Calendar.current
        let hour = calendar.component(.hour, from: selectedTime)
        let minute = calendar.component(.minute, from: selectedTime)
        
        switch mode {
        case .add:
            let alarm = Alarm(
                hour: hour,
                minute: minute,
                isEnabled: true,
                label: label.isEmpty ? "Alarm" : label,
                repeatDays: repeatDays,
                difficulty: difficulty
            )
            alarmManager.addAlarm(alarm)
            
        case .edit(let existing):
            let updated = Alarm(
                id: existing.id,
                hour: hour,
                minute: minute,
                isEnabled: existing.isEnabled,
                label: label.isEmpty ? "Alarm" : label,
                repeatDays: repeatDays,
                difficulty: difficulty
            )
            alarmManager.updateAlarm(updated)
        }
        
        dismiss()
    }
}
