import AVFoundation
import UIKit
import Combine

class AudioService: ObservableObject {
    @Published var isPlaying = false
    
    private var audioPlayer: AVAudioPlayer?
    private var timer: Timer?
    
    init() {
        configureAudioSession()
    }
    
    private func configureAudioSession() {
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .default, options: [.mixWithOthers])
            try session.setActive(true)
        } catch {
            print("Audio session error: \(error)")
        }
    }
    
    func startAlarm() {
        guard !isPlaying else { return }
        isPlaying = true
        
        // Use system alarm sound
        playSystemAlarmSound()
        
        // Repeat every 3 seconds
        timer = Timer.scheduledTimer(withTimeInterval: 3.0, repeats: true) { [weak self] _ in
            self?.playSystemAlarmSound()
        }
        
        // Vibrate
        startHapticFeedback()
    }
    
    func stopAlarm() {
        isPlaying = false
        audioPlayer?.stop()
        timer?.invalidate()
        timer = nil
    }
    
    private func playSystemAlarmSound() {
        // Try to use a bundled alarm sound, fallback to system sound
        if let url = Bundle.main.url(forResource: "alarm_sound", withExtension: "mp3") {
            do {
                audioPlayer = try AVAudioPlayer(contentsOf: url)
                audioPlayer?.volume = 1.0
                audioPlayer?.play()
            } catch {
                playFallbackSound()
            }
        } else {
            playFallbackSound()
        }
    }
    
    private func playFallbackSound() {
        // Use system sound as fallback
        AudioServicesPlayAlertSound(SystemSoundID(1005)) // System alarm
        AudioServicesPlaySystemSound(kSystemSoundID_Vibrate)
    }
    
    private func startHapticFeedback() {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.warning)
    }
    
    func playCorrectFeedback() {
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()
    }
    
    func playIncorrectFeedback() {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.error)
        AudioServicesPlaySystemSound(kSystemSoundID_Vibrate)
    }
    
    func playVictoryFeedback() {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
    }
}
