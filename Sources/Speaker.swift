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
        } else if let best = Speaker.bestEnglishVoice {
            // 没手动选音色时，自动用设备上质量最高的那个（Premium > Enhanced）
            utter.voice = best
        } else {
            utter.voice = AVSpeechSynthesisVoice(language: "en-US")
        }
        utter.rate = rate
        synth.speak(utter)
    }

    func stop() {
        synth.stopSpeaking(at: .immediate)
    }

    /// 设备上所有英语音色，质量高的排前面。
    static var englishVoices: [AVSpeechSynthesisVoice] {
        AVSpeechSynthesisVoice.speechVoices()
            .filter { $0.language.hasPrefix("en") }
            .sorted { a, b in
                if a.quality.rawValue != b.quality.rawValue {
                    return a.quality.rawValue > b.quality.rawValue
                }
                if a.language != b.language { return a.language < b.language }
                return a.name < b.name
            }
    }

    /// 自动挑一个“最好听”的英文音色：优先 en-US，其次同等质量里的其他英语口音。
    static var bestEnglishVoice: AVSpeechSynthesisVoice? {
        let all = englishVoices
        guard !all.isEmpty else { return nil }
        let topQuality = all[0].quality.rawValue
        let top = all.filter { $0.quality.rawValue == topQuality }
        if let us = top.first(where: { $0.language == "en-US" }) { return us }
        return top.first
    }

    /// 设备上是否已经装了高质量（增强/优质）英文音色。
    static var hasHighQualityVoice: Bool {
        englishVoices.contains { $0.quality != .default }
    }

    /// 当前某个音色 id 的显示质量标签。
    static func qualityLabel(_ id: String) -> String {
        guard let v = AVSpeechSynthesisVoice(identifier: id) else { return "" }
        switch v.quality {
        case .premium: return "优质"
        case .enhanced: return "增强"
        default: return ""
        }
    }
}
