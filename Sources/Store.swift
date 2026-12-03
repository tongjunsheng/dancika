import Foundation
import SwiftUI

// MARK: - 数据模型

struct Word: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var word: String
    var meaning: String
    var example: String = ""
    var box: Int = 0
    var due: Date? = nil
    var correct: Int = 0
    var wrong: Int = 0
    var lastSeen: Date? = nil
}

struct AnswerLog: Codable {
    var date: Date
    var correct: Bool
}

struct Prefs: Codable {
    var voiceID: String = ""
    var rate: Float = 0.45
    var dailyGoal: Int = 20
    // 大模型，只用于按主题生成词表
    var llmKey: String = ""
    var llmBase: String = "https://api.deepseek.com"
    var llmModel: String = "deepseek-chat"

    init() {}

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        voiceID = try c.decodeIfPresent(String.self, forKey: .voiceID) ?? ""
        rate = try c.decodeIfPresent(Float.self, forKey: .rate) ?? 0.45
        dailyGoal = try c.decodeIfPresent(Int.self, forKey: .dailyGoal) ?? 20
        llmKey = try c.decodeIfPresent(String.self, forKey: .llmKey) ?? ""
        llmBase = try c.decodeIfPresent(String.self, forKey: .llmBase) ?? "https://api.deepseek.com"
        llmModel = try c.decodeIfPresent(String.self, forKey: .llmModel) ?? "deepseek-chat"
    }
}

// MARK: - 数据仓库

final class Store: ObservableObject {

    @Published var words: [Word] = []
    @Published var logs: [AnswerLog] = []
    @Published var prefs: Prefs = Prefs()
    @Published var banner: String = ""

    private let fileURL: URL

    init() {
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        fileURL = dir.appendingPathComponent("dancika.json")
        load()
    }

    // MARK: 读写

    private struct Payload: Codable {
        var words: [Word]
        var logs: [AnswerLog]
        var prefs: Prefs
    }

    func load() {
        guard let data = try? Data(contentsOf: fileURL) else { return }
        if let p = try? JSONDecoder().decode(Payload.self, from: data) {
            words = p.words
            logs = p.logs
            prefs = p.prefs
        }
        // 老版本要是存了一个“紧凑版”音色，这里自动放开，改用设备上质量最高的音色
        if !prefs.voiceID.isEmpty,
           Speaker.qualityLabel(prefs.voiceID).isEmpty,
           Speaker.hasHighQualityVoice {
            prefs.voiceID = ""
        }
    }

    func save() {
        let p = Payload(words: words, logs: logs, prefs: prefs)
        guard let data = try? JSONEncoder().encode(p) else { return }
        try? data.write(to: fileURL, options: .atomic)
    }

    // MARK: 判分

    static func normalize(_ s: String) -> String {
        var t = s.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        t = t.replacingOccurrences(of: "’", with: "'")
        t = t.replacingOccurrences(of: "‘", with: "'")
        while t.contains("  ") { t = t.replacingOccurrences(of: "  ", with: " ") }
        for art in ["a ", "an ", "the "] where t.hasPrefix(art) {
            t = String(t.dropFirst(art.count))
        }
        let junk = CharacterSet(charactersIn: " .,!?;:")
        return t.trimmingCharacters(in: junk)
    }

    static func matches(_ input: String, _ target: String) -> Bool {
        let u = normalize(input)
        if u.isEmpty { return false }
        let variants = target.split(whereSeparator: { "/;|；".contains($0) }).map(String.init)
        return variants.contains { normalize($0) == u }
    }

    // MARK: 取词

    func nextWord() -> Word? {
        let now = Date()
        let cutoff = now.addingTimeInterval(-90)

        let due = words.filter { w in
            guard let d = w.due else { return false }
            if d > now { return false }
            if let ls = w.lastSeen, ls > cutoff { return false }
            return true
        }.sorted { ($0.lastSeen ?? .distantPast) < ($1.lastSeen ?? .distantPast) }

        if let w = due.first { return w }

        if let w = words.first(where: { $0.due == nil }) { return w }

        return words
            .filter { ($0.due ?? .distantFuture) <= now }
            .sorted { ($0.lastSeen ?? .distantPast) < ($1.lastSeen ?? .distantPast) }
            .first
    }

    // MARK: 判分与排期

    @discardableResult
    func submit(id: UUID, answer: String) -> (Bool, Word?) {
        guard let idx = words.firstIndex(where: { $0.id == id }) else { return (false, nil) }
        var w = words[idx]
        let ok = Store.matches(answer, w.word)

        if ok {
            w.box = min(w.box + 1, 6)
            let hours: Double
            switch w.box {
            case 1: hours = 4
            case 2: hours = 24
            default: hours = min(pow(2.0, Double(w.box - 2)) * 24, 60 * 24)
            }
            w.due = Date().addingTimeInterval(hours * 3600)
            w.correct += 1
        } else {
            w.box = 0
            w.due = Date()
            w.wrong += 1
        }
        w.lastSeen = Date()

        words[idx] = w
        logs.append(AnswerLog(date: Date(), correct: ok))
        save()
        return (ok, w)
    }

    // MARK: 词库维护

    func add(word: String, meaning: String) -> Bool {
        let w = word.trimmingCharacters(in: .whitespacesAndNewlines)
        let m = meaning.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !w.isEmpty, !m.isEmpty else { return false }
        guard !words.contains(where: { $0.word.lowercased() == w.lowercased() }) else { return false }
        words.insert(Word(word: w, meaning: m), at: 0)
        save()
        return true
    }

    func delete(_ id: UUID) {
        words.removeAll { $0.id == id }
        save()
    }

    @discardableResult
    func importText(_ text: String, replace: Bool) -> (Int, Int) {
        let parsed = Store.parse(text)
        if replace {
            words = []
            logs = []
        }
        var added = 0
        var skipped = 0
        for (w, m) in parsed {
            if words.contains(where: { $0.word.lowercased() == w.lowercased() }) {
                skipped += 1
                continue
            }
            words.insert(Word(word: String(w.prefix(80)), meaning: String(m.prefix(300))), at: 0)
            added += 1
        }
        save()
        banner = "导入 \(added) 个，跳过重复 \(skipped) 个"
        return (added, skipped)
    }

    static func parse(_ text: String) -> [(String, String)] {
        var out: [(String, String)] = []
        let lines = text
            .replacingOccurrences(of: "\r\n", with: "\n")
            .split(separator: "\n")
            .map(String.init)
            .filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }

        for (i, line) in lines.enumerated() {
            let low = line.lowercased()
            if i == 0 && (low.hasPrefix("word") || line.hasPrefix("单词")) { continue }
            if let pair = splitLine(line) { out.append(pair) }
        }
        return out
    }

    static func splitLine(_ line: String) -> (String, String)? {
        for sep in ["\t", ",", "，", ";", "；", "|", "="] {
            if let r = line.range(of: sep) {
                let w = String(line[..<r.lowerBound]).trimmingCharacters(in: .whitespaces)
                let m = String(line[r.upperBound...]).trimmingCharacters(in: .whitespaces)
                if !w.isEmpty && !m.isEmpty { return (w, m) }
            }
        }
        // 连续两个以上空格
        if let r = line.range(of: "  ") {
            let w = String(line[..<r.lowerBound]).trimmingCharacters(in: .whitespaces)
            let m = String(line[r.upperBound...]).trimmingCharacters(in: .whitespaces)
            if !w.isEmpty && !m.isEmpty { return (w, m) }
        }
        // 英文单词 + 空格 + 中文
        let parts = line.split(separator: " ", maxSplits: 1).map(String.init)
        if parts.count == 2 {
            let w = parts[0].trimmingCharacters(in: .whitespaces)
            let m = parts[1].trimmingCharacters(in: .whitespaces)
            let isWord = w.range(of: "^[A-Za-z][A-Za-z'’\\-\\.]*$", options: .regularExpression) != nil
            let hasCJK = m.range(of: "\\p{Han}", options: .regularExpression) != nil
            if isWord && hasCJK { return (w, m) }
        }
        return nil
    }

    // MARK: 统计

    var total: Int { words.count }
    var learned: Int { words.filter { $0.box > 0 }.count }
    var dueCount: Int { words.filter { if let d = $0.due { return d <= Date() } else { return false } }.count }

    var todayCount: Int {
        let start = Calendar.current.startOfDay(for: Date())
        return logs.filter { $0.date >= start }.count
    }

    var todayRight: Int {
        let start = Calendar.current.startOfDay(for: Date())
        return logs.filter { $0.date >= start && $0.correct }.count
    }

    var accuracy: Int {
        guard !logs.isEmpty else { return 0 }
        return Int((Double(logs.filter { $0.correct }.count) / Double(logs.count) * 100).rounded())
    }

    var streak: Int {
        let cal = Calendar.current
        let days = Set(logs.map { cal.startOfDay(for: $0.date) })
        var cur = cal.startOfDay(for: Date())
        var n = 0
        while days.contains(cur) {
            n += 1
            guard let prev = cal.date(byAdding: .day, value: -1, to: cur) else { break }
            cur = prev
        }
        return n
    }
}
