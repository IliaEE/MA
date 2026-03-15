import SwiftUI

struct AlarmListView: View {
    @EnvironmentObject var alarmManager: AlarmManager
    @State private var showAddAlarm = false
    @State private var editingAlarm: Alarm?
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.duoBg.ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Custom big header
                    HStack(alignment: .center) {
                        Image("maskot")
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: 64, height: 64)
                        
                        Text("MathAlarm")
                            .font(.system(size: 34, weight: .bold, design: .rounded))
                            .foregroundColor(.duoText)
                        
                        Spacer()
                        
                        HStack(spacing: 12) {
                            #if DEBUG
                            Button("Test") {
                                alarmManager.triggerTestAlarm()
                            }
                            .font(.system(size: 14, weight: .medium, design: .rounded))
                            .foregroundColor(.duoBlue)
                            #endif
                            
                            Button {
                                showAddAlarm = true
                            } label: {
                                Image(systemName: "plus.circle.fill")
                                    .font(.system(size: 32))
                                    .foregroundColor(.duoGreen)
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
                    .padding(.bottom, 12)
                    
                    if alarmManager.alarms.isEmpty {
                        Spacer()
                        emptyState
                        Spacer()
                    } else {
                        alarmList
                    }
                }
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $showAddAlarm) {
                AddAlarmView(mode: .add)
            }
            .sheet(item: $editingAlarm) { alarm in
                AddAlarmView(mode: .edit(alarm))
            }
        }
    }
    
    // MARK: - Empty State
    
    private var emptyState: some View {
        VStack(spacing: 20) {
            Image(systemName: "alarm.fill")
                .font(.system(size: 70))
                .foregroundColor(.duoGreen.opacity(0.3))
            
            Text("No Alarms Yet")
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .foregroundColor(.duoText)
            
            Text("Create your first math alarm\nand wake up your brain!")
                .font(.system(size: 16, design: .rounded))
                .foregroundColor(.duoTextSecondary)
                .multilineTextAlignment(.center)
            
            Button("Add Alarm") {
                showAddAlarm = true
            }
            .buttonStyle(DuoGreenButtonStyle())
            .frame(width: 200)
            .padding(.top, 12)
        }
    }
    
    // MARK: - Alarm List
    
    private var alarmList: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(alarmManager.alarms.sorted(by: { ($0.hour * 60 + $0.minute) < ($1.hour * 60 + $1.minute) })) { alarm in
                    AlarmRow(alarm: alarm) {
                        editingAlarm = alarm
                    }
                }
            }
            .padding(16)
        }
    }
}

// MARK: - Alarm Row

struct AlarmRow: View {
    let alarm: Alarm
    let onEdit: () -> Void
    
    @EnvironmentObject var alarmManager: AlarmManager
    
    /// Toggle tint based on alarm difficulty
    private var toggleTint: Color {
        switch alarm.difficulty {
        case .easy: return .duoEasyGreen
        case .medium: return .duoYellow
        case .hard: return .duoRed
        }
    }
    
    var body: some View {
        Button(action: onEdit) {
            HStack(spacing: 16) {
                // Time only — large SF Pro Rounded
                Text(alarm.timeString)
                    .font(.system(size: 52, weight: .medium, design: .rounded))
                    .foregroundColor(alarm.isEnabled ? .duoText : .duoGray)
                    .tracking(-1)
                
                Spacer()
                
                // Toggle — colored by difficulty level
                Toggle("", isOn: Binding(
                    get: { alarm.isEnabled },
                    set: { _ in alarmManager.toggleAlarm(alarm) }
                ))
                .tint(toggleTint)
                .labelsHidden()
            }
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color.white)
                    .shadow(color: .black.opacity(0.04), radius: 6, y: 3)
            )
        }
        .buttonStyle(.plain)
        .contextMenu {
            Button(role: .destructive) {
                withAnimation {
                    alarmManager.deleteAlarm(alarm)
                }
            } label: {
                Label("Delete", systemImage: "trash")
            }
        }
    }
}
