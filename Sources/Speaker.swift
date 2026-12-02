import AVFoundation
import Foundation

/// 用系统自带的语音合成朗读，完全离线，不用联网也不用 Key。
final class Speaker: ObservableObject {

    private let synth = AVSpeechSynthesizer()
    private var sessionReady = false

    func speak(_ text: String, voiceID: String = "", rate: Float = 0.45) {
        guard !text.isEmpty else { return }

        if !sessionReady {
            let session = AVAudioSession.sharedInstance()
            try? session.setCategory(.playback, mode: .spokenAudio, options: [.duckOthers])
            try? session.setActive(true)
            sessionReady = true
        }

        synth.stopSpeaking(at: .immediate)

        let utter = AVSpeechUtterance(string: text)
        if !voiceID.isEmpty, let v = AVSpeechSynthesisVoice(identifier: voiceID) {
            utter.voice = v
        } else {
            utter.voice = AVSpeechSynthesisVoice(language: "en-US")
        }
        utter.rate = rate
        synth.speak(utter)
    }

    func stop() {
        synth.stopSpeaking(at: .immediate)
    }

    /// 设备上所有英语音色。带 "premium"/"enhanced" 的是在
    /// 设置 → 辅助功能 → 朗读内容 → 声音 里下载过的高音质版本。
    static var englishVoices: [AVSpeechSynthesisVoice] {
        AVSpeechSynthesisVoice.speechVoices()
            .filter { $0.language.hasPrefix("en") }
            .sorted { ($0.language, $0.name) < ($1.language, $1.name) }
    }
}
