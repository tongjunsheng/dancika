import AVFoundation
import Foundation

/// 朗读：优先播放内置真人级音频（Resources/audio/*.mp3），
/// 没有对应录音时退回系统语音合成（完全离线）。
final class Speaker: NSObject, ObservableObject {

    private let synth = AVSpeechSynthesizer()
    private var player: AVAudioPlayer?
    private var sessionReady = false

    private func activateSession() {
        guard !sessionReady else { return }
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback, mode: .spokenAudio, options: [.duckOthers])
        try? session.setActive(true)
        sessionReady = true
    }

    func speak(_ text: String, voiceID: String = "", rate: Float = 0.45) {
        guard !text.isEmpty else { return }
        activateSession()

        synth.stopSpeaking(at: .immediate)
        player?.stop()
        player = nil

        // 1) 有内置录音就放录音
        if let url = Speaker.audioURL(for: text) {
            if let p = try? AVAudioPlayer(contentsOf: url) {
                p.enableRate = true
                p.rate = min(max(rate / 0.5, 0.5), 2.0)
                p.prepareToPlay()
                p.play()
                player = p
                return
            }
        }

        // 2) 否则用系统音色合成
        let utter = AVSpeechUtterance(string: text)
        if !voiceID.isEmpty, let v = AVSpeechSynthesisVoice(identifier: voiceID) {
            utter.voice = v
        } else if let best = Speaker.bestEnglishVoice {
            utter.voice = best
        } else {
            utter.voice = AVSpeechSynthesisVoice(language: "en-US")
        }
        utter.rate = rate
        synth.speak(utter)
    }

    func stop() {
        synth.stopSpeaking(at: .immediate)
        player?.stop()
        player = nil
    }

    // MARK: - 内置音频

    /// 把单词转成和打包音频一致的文件名：小写、只留英文数字、其余变下划线。
    static func slug(_ s: String) -> String {
        var out = ""
        for scalar in s.lowercased().unicodeScalars {
            let v = scalar.value
            let isDigit = v >= 48 && v <= 57
            let isLower = v >= 97 && v <= 122
            if isDigit || isLower {
                out.unicodeScalars.append(scalar)
            } else {
                out.append("_")
            }
        }
        while out.contains("__") {
            out = out.replacingOccurrences(of: "__", with: "_")
        }
        return out.trimmingCharacters(in: CharacterSet(charactersIn: "_"))
    }

    /// 音频在 bundle 里的位置可能是 audio/、Resources/audio/ 或根目录，
    /// 三种都试一遍，避免打包结构变化导致找不到录音。
    private static let audioSubdirs: [String?] = ["audio", "Resources/audio", nil]

    static func audioURL(for text: String) -> URL? {
        let key = slug(text)
        guard !key.isEmpty else { return nil }
        for dir in audioSubdirs {
            if let u = Bundle.main.url(forResource: key, withExtension: "mp3", subdirectory: dir) {
                return u
            }
        }
        return nil
    }

    /// App 里是否带了内置音频包
    static var hasBundledAudio: Bool {
        for dir in audioSubdirs {
            if Bundle.main.urls(forResourcesWithExtension: "mp3", subdirectory: dir)?.isEmpty == false {
                return true
            }
        }
        return false
    }

    // MARK: - 系统音色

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

    /// 自动挑一个“最好听”的英文音色：优先 en-US。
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

    /// 某个音色 id 的质量标签。
    static func qualityLabel(_ id: String) -> String {
        guard let v = AVSpeechSynthesisVoice(identifier: id) else { return "" }
        switch v.quality {
        case .premium: return "优质"
        case .enhanced: return "增强"
        default: return ""
        }
    }
}
