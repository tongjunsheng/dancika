import Foundation

/// 调用大模型按主题生成词表。
/// 只在「AI 生成词表」这一下联网，背单词全程离线。
enum LLMService {

    struct WordPair {
        let word: String
        let meaning: String
    }

    enum LLMError: LocalizedError {
        case noKey
        case badURL
        case http(Int, String)
        case parse
        case network(String)

        var errorDescription: String? {
            switch self {
            case .noKey:
                return "还没填 API Key。去「设置 → 大模型」填一个 DeepSeek 的 Key（sk- 开头）"
            case .badURL:
                return "接口地址不对，检查「设置 → 大模型」里的地址"
            case .http(let code, let msg):
                return "接口返回 \(code)：\(msg)"
            case .parse:
                return "模型返回的内容没能解析出单词，换个说法再试一次"
            case .network(let msg):
                return "网络错误：\(msg)"
            }
        }
    }

    private struct ChatResponse: Decodable {
        struct Choice: Decodable {
            struct Message: Decodable { let content: String }
            let message: Message
        }
        let choices: [Choice]
    }

    static func generate(topic: String, count: Int, prefs: Prefs) async throws -> [WordPair] {
        guard !prefs.llmKey.trimmingCharacters(in: .whitespaces).isEmpty else {
            throw LLMError.noKey
        }

        var base = prefs.llmBase.trimmingCharacters(in: .whitespaces)
        if base.isEmpty { base = "https://api.deepseek.com" }
        while base.hasSuffix("/") { base.removeLast() }
        guard let url = URL(string: base + "/chat/completions") else { throw LLMError.badURL }

        let prompt = """
        请生成 \(count) 个「\(topic)」主题的实用英语单词或短语，给中文母语的学习者用。
        严格要求：
        1. 只输出结果，不要任何解释、编号、表头、注释或 Markdown 代码块标记。
        2. 每行一个，格式必须是：英文,中文释义
        3. 中文释义简短，多个义项用分号隔开。
        4. 不要重复，不要过于生僻的词，优先高频实用。
        """

        let body: [String: Any] = [
            "model": prefs.llmModel.isEmpty ? "deepseek-chat" : prefs.llmModel,
            "messages": [["role": "user", "content": prompt]],
            "temperature": 0.7,
            "max_tokens": 3000,
            "stream": false
        ]

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.timeoutInterval = 60
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(prefs.llmKey)", forHTTPHeaderField: "Authorization")
        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await URLSession.shared.data(for: request)
        } catch {
            throw LLMError.network(error.localizedDescription)
        }

        guard let http = response as? HTTPURLResponse else { throw LLMError.badURL }
        guard (200..<300).contains(http.statusCode) else {
            let raw = String(data: data, encoding: .utf8) ?? ""
            throw LLMError.http(http.statusCode, String(raw.prefix(200)))
        }

        let decoded = try JSONDecoder().decode(ChatResponse.self, from: data)
        guard let content = decoded.choices.first?.message.content else { throw LLMError.parse }

        let pairs = parse(content)
        guard !pairs.isEmpty else { throw LLMError.parse }
        return pairs
    }

    // MARK: 解析模型输出

    static func parse(_ raw: String) -> [WordPair] {
        var out: [WordPair] = []
        var seen = Set<String>()

        for line in raw.split(separator: "\n") {
            var s = String(line).trimmingCharacters(in: .whitespaces)
            if s.isEmpty { continue }
            if s.hasPrefix("```") { continue }
            // 去掉 "1. " "- " "• " 之类的编号
            s = s.replacingOccurrences(of: "^[\\-\\*•\\s]*\\d+[\\.\\)、]\\s*",
                                       with: "", options: .regularExpression)
            s = s.replacingOccurrences(of: "^[\\-\\*•]\\s*", with: "", options: .regularExpression)

            guard let pair = splitLine(s) else { continue }
            let key = pair.word.lowercased()
            if seen.contains(key) { continue }
            seen.insert(key)
            out.append(pair)
        }
        return out
    }

    private static func splitLine(_ line: String) -> WordPair? {
        for sep in [",", "，", "\t", "：", ":"] {
            if let r = line.range(of: sep) {
                let w = String(line[..<r.lowerBound]).trimmingCharacters(in: .whitespaces)
                let m = String(line[r.upperBound...]).trimmingCharacters(in: .whitespaces)
                if !w.isEmpty, !m.isEmpty,
                   w.rangeOfCharacter(from: .letters) != nil {
                    return WordPair(word: w, meaning: m)
                }
            }
        }
        return nil
    }
}
