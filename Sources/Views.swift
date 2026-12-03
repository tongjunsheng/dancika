import SwiftUI
import Foundation
import CoreFoundation
import UniformTypeIdentifiers
import AVFoundation

@main
struct DanCiKaApp: App {
    @StateObject private var store = Store()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(store)
                .preferredColorScheme(.dark)
        }
    }
}

struct RootView: View {
    var body: some View {
        TabView {
            StudyView()
                .tabItem { Label("背单词", systemImage: "rectangle.on.rectangle") }
            WordsView()
                .tabItem { Label("词库", systemImage: "list.bullet") }
            StatsView()
                .tabItem { Label("进度", systemImage: "chart.bar.fill") }
            SettingsView()
                .tabItem { Label("设置", systemImage: "gearshape") }
        }
        .tint(Color(red: 0.36, green: 0.55, blue: 1.0))
    }
}

// MARK: - 背单词

struct StudyView: View {
    @EnvironmentObject var store: Store
    @StateObject private var speaker = Speaker()

    @State private var current: Word?
    @State private var input: String = ""
    @State private var feedback: FeedbackData?
    @FocusState private var focused: Bool

    struct FeedbackData {
        let correct: Bool
        let word: String
        let mine: String
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    if let w = current {
                        progressHeader
                        questionCard(w)

                        if let f = feedback {
                            feedbackCard(f)
                        } else {
                            answerBox
                        }
                    } else {
                        finishedView
                    }
                }
                .padding(18)
            }
            .background(Color(uiColor: .systemBackground))
            .navigationTitle("背单词")
            .navigationBarTitleDisplayMode(.inline)
            .scrollDismissesKeyboard(.interactively)
            .onAppear { if current == nil { next() } }
        }
    }

    // MARK: 组件

    private var progressHeader: some View {
        VStack(spacing: 6) {
            HStack {
                Text("今日 \(store.todayCount) / \(store.prefs.dailyGoal)")
                Spacer()
                if store.dueCount > 0 {
                    Text("待巩固 \(store.dueCount)")
                }
            }
            .font(.caption)
            .foregroundStyle(.secondary)

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color(uiColor: .secondarySystemBackground))
                    Capsule()
                        .fill(LinearGradient(colors: [Color(red: 0.36, green: 0.55, blue: 1), .green],
                                             startPoint: .leading, endPoint: .trailing))
                        .frame(width: geo.size.width * ratio)
                }
            }
            .frame(height: 8)
        }
    }

    private var ratio: CGFloat {
        let goal = max(store.prefs.dailyGoal, 1)
        return min(CGFloat(store.todayCount) / CGFloat(goal), 1)
    }

    private func questionCard(_ w: Word) -> some View {
        VStack(spacing: 10) {
            Text(w.due == nil ? "新词" : "巩固")
                .font(.caption2)
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(Capsule().fill(Color.blue.opacity(0.15)))
                .foregroundStyle(.blue)

            Text(w.meaning)
                .font(.system(size: 30, weight: .semibold))
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.6)

            Text(hint(of: w.word))
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 30)
        .padding(.horizontal, 16)
        .background(RoundedRectangle(cornerRadius: 20).fill(Color(uiColor: .secondarySystemBackground)))
    }

    private func hint(of word: String) -> String {
        let letters = word.filter { $0.isLetter }
        guard let first = letters.first else { return "" }
        return "\(String(first).uppercased()) · \(letters.count) 个字母"
    }

    private var answerBox: some View {
        VStack(spacing: 12) {
            TextField("输入英文", text: $input)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .focused($focused)
                .font(.system(size: 22, weight: .medium))
                .multilineTextAlignment(.center)
                .padding(.vertical, 14)
                .background(RoundedRectangle(cornerRadius: 14).fill(Color(uiColor: .secondarySystemBackground)))
                .submitLabel(.done)
                .onSubmit { submit(force: false) }

            HStack(spacing: 10) {
                Button {
                    submit(force: true)
                } label: {
                    Text("不会")
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                }
                .background(RoundedRectangle(cornerRadius: 14).fill(Color(uiColor: .secondarySystemBackground)))

                Button {
                    submit(force: false)
                } label: {
                    Text("提交")
                        .fontWeight(.semibold)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                }
                .background(RoundedRectangle(cornerRadius: 14).fill(Color(red: 0.36, green: 0.55, blue: 1)))
                .foregroundStyle(.white)
            }
            .font(.body)
        }
    }

    private func feedbackCard(_ f: FeedbackData) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(f.correct ? "✅ 对了" : "❌ 正确答案")
                .font(.subheadline)
                .foregroundStyle(f.correct ? .green : .red)

            Text(f.word)
                .font(.system(size: 30, weight: .bold))
                .foregroundStyle(f.correct ? Color.primary : Color.green)

            if !f.correct {
                Text("你写的是：\(f.mine)")
                    .font(.footnote)
                    .foregroundStyle(.red)
                    .strikethrough()
            }

            HStack(spacing: 10) {
                Button {
                    speak(f.word)
                } label: {
                    Label("再听一遍", systemImage: "speaker.wave.2.fill")
                        .font(.footnote)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                        .background(Capsule().fill(Color(uiColor: .tertiarySystemBackground)))
                }
                Spacer()
            }
            .padding(.top, 4)

            Button {
                next()
            } label: {
                Text("继续")
                    .fontWeight(.semibold)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
            }
            .background(RoundedRectangle(cornerRadius: 14).fill(Color(red: 0.36, green: 0.55, blue: 1)))
            .foregroundStyle(.white)
            .padding(.top, 6)
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill((f.correct ? Color.green : Color.red).opacity(0.1))
                .overlay(RoundedRectangle(cornerRadius: 18)
                    .stroke((f.correct ? Color.green : Color.red).opacity(0.35), lineWidth: 1))
        )
    }

    private var finishedView: some View {
        VStack(spacing: 12) {
            Text("🎉").font(.system(size: 46))
            Text("这个词库今天刷完了").font(.headline)
            Text("去「词库」导入更多，或者明天再来")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .padding(.top, 80)
    }

    // MARK: 逻辑

    private func next() {
        input = ""
        feedback = nil
        current = store.nextWord()
        focused = current != nil
    }

    private func submit(force: Bool) {
        guard let w = current, feedback == nil else { return }
        let text = input.trimmingCharacters(in: .whitespacesAndNewlines)
        if !force && text.isEmpty { return }

        let (ok, updated) = store.submit(id: w.id, answer: text)
        let word = updated?.word ?? w.word
        feedback = FeedbackData(correct: ok, word: word, mine: text)
        focused = false
        speak(word)
    }

    private func speak(_ text: String) {
        speaker.speak(text, voiceID: store.prefs.voiceID, rate: store.prefs.rate)
    }
}

// MARK: - 词库

struct WordsView: View {
    @EnvironmentObject var store: Store
    @StateObject private var speaker = Speaker()
    @State private var query = ""
    @State private var showImport = false

    var filtered: [Word] {
        let q = query.trimmingCharacters(in: .whitespaces)
        guard !q.isEmpty else { return store.words }
        return store.words.filter {
            $0.word.localizedCaseInsensitiveContains(q) || $0.meaning.contains(q)
        }
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ForEach(filtered) { w in
                        HStack {
                            Button {
                                speaker.speak(w.word, voiceID: store.prefs.voiceID, rate: store.prefs.rate)
                            } label: {
                                Image(systemName: "speaker.wave.2.fill")
                                    .foregroundStyle(.blue)
                            }
                            .buttonStyle(.borderless)

                            VStack(alignment: .leading, spacing: 2) {
                                Text(w.word).font(.subheadline.weight(.semibold))
                                Text(w.meaning).font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                        }
                    }
                    .onDelete { idx in
                        for i in idx { store.delete(filtered[i].id) }
                    }
                } header: {
                    Text("共 \(store.total) 个")
                }
            }
            .searchable(text: $query, prompt: "搜索单词或释义")
            .navigationTitle("词库")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showImport = true
                    } label: {
                        Label("导入", systemImage: "plus")
                    }
                }
            }
            .sheet(isPresented: $showImport) {
                ImportSheet()
            }
            .overlay {
                if store.words.isEmpty {
                    ContentUnavailableView("还没有单词", systemImage: "tray",
                                           description: Text("点右上角「+」导入你的词表"))
                }
            }
        }
    }
}

struct ImportSheet: View {
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) private var dismiss

    @State private var text = ""
    @State private var showPicker = false
    @State private var w = ""
    @State private var m = ""
    @State private var topic = ""
    @State private var genCount = 40
    @State private var generating = false
    @State private var genInfo = ""
    @State private var genError = ""

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("主题，比如：旅游出行 / 面试英语 / 服务器销售", text: $topic)
                        .autocorrectionDisabled()

                    Stepper("生成 \(genCount) 个", value: $genCount, in: 10...100, step: 10)

                    Button {
                        generate()
                    } label: {
                        HStack {
                            if generating {
                                ProgressView().padding(.trailing, 6)
                            }
                            Text(generating ? "正在生成…" : "让大模型生成")
                        }
                    }
                    .disabled(generating)

                    if !genInfo.isEmpty {
                        Text(genInfo).font(.caption).foregroundStyle(.green)
                    }
                    if !genError.isEmpty {
                        Text(genError).font(.caption).foregroundStyle(.red)
                    }
                } header: {
                    Text("AI 生成词表（需要联网）")
                } footer: {
                    Text("生成结果会自动填到下面的框里，检查一下再点「追加导入」。只有这一步联网，背单词全程离线。")
                }

                Section("粘贴导入") {
                    TextEditor(text: $text)
                        .frame(minHeight: 120)
                        .font(.system(.footnote, design: .monospaced))
                    Text("每行一个：单词,中文释义。Excel 里的内容直接复制粘贴也行。")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Section {
                    Button("追加导入") { doImport(text, replace: false) }
                    Button("清空后导入", role: .destructive) { doImport(text, replace: true) }
                    Button("从文件导入（CSV / TXT）") { showPicker = true }
                }

                Section("手动加一个") {
                    TextField("单词", text: $w).autocorrectionDisabled().textInputAutocapitalization(.never)
                    TextField("中文释义", text: $m)
                    Button("添加") {
                        if store.add(word: w, meaning: m) {
                            w = ""; m = ""
                        }
                    }
                }
            }
            .navigationTitle("导入词表")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("关闭") { dismiss() }
                }
            }
            .fileImporter(isPresented: $showPicker,
                          allowedContentTypes: [.plainText, .commaSeparatedText, .text],
                          allowsMultipleSelection: false) { result in
                if case .success(let urls) = result, let url = urls.first {
                    loadFile(url)
                }
            }
            .alert("导入结果", isPresented: Binding(
                get: { !store.banner.isEmpty },
                set: { if !$0 { store.banner = "" } })) {
                Button("好") { store.banner = ""; dismiss() }
            } message: {
                Text(store.banner)
            }
        }
    }

    private func generate() {
        let t = topic.trimmingCharacters(in: .whitespaces)
        genInfo = ""
        genError = ""
        guard !t.isEmpty else {
            genError = "先写个主题"
            return
        }
        generating = true

        Task {
            do {
                let pairs = try await LLMService.generate(topic: t, count: genCount, prefs: store.prefs)
                text = pairs.map { "\($0.word),\($0.meaning)" }.joined(separator: "\n")
                genInfo = "生成了 \(pairs.count) 个，检查后点「追加导入」"
            } catch {
                genError = error.localizedDescription
            }
            generating = false
        }
    }

    private func doImport(_ raw: String, replace: Bool) {
        guard !raw.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            store.banner = "内容是空的"
            return
        }
        store.importText(raw, replace: replace)
    }

    private func loadFile(_ url: URL) {
        guard url.startAccessingSecurityScopedResource() else { return }
        defer { url.stopAccessingSecurityScopedResource() }
        guard let data = try? Data(contentsOf: url) else {
            store.banner = "文件读取失败"
            return
        }
        let gb = CFStringConvertEncodingToNSStringEncoding(CFStringEncoding(CFStringEncodings.GB_18030_2000.rawValue))
        let content = String(data: data, encoding: .utf8)
            ?? String(data: data, encoding: String.Encoding(rawValue: gb))
        guard let s = content else {
            store.banner = "编码识别失败，请另存为 UTF-8 的 CSV"
            return
        }
        store.importText(s, replace: false)
    }
}

// MARK: - 进度

struct StatsView: View {
    @EnvironmentObject var store: Store

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    cell("\(store.total)", "词库总量")
                    cell("\(store.learned)", "已开课")
                    cell("\(store.dueCount)", "今天待巩固")
                    cell("\(store.streak)", "连续打卡（天）")
                    cell("\(store.todayCount)", "今日答题")
                    cell("\(store.accuracy)%", "总正确率")
                }
                .padding(18)
            }
            .navigationTitle("进度")
        }
    }

    private func cell(_ n: String, _ label: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(n).font(.system(size: 28, weight: .bold))
            Text(label).font(.caption).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(RoundedRectangle(cornerRadius: 16).fill(Color(uiColor: .secondarySystemBackground)))
    }
}

// MARK: - 设置

struct SettingsView: View {
    @EnvironmentObject var store: Store
    @StateObject private var speaker = Speaker()
    @State private var showWipe = false

    private var voices: [AVSpeechSynthesisVoice] { Speaker.englishVoices }

    private func voiceRowTitle(_ v: AVSpeechSynthesisVoice) -> String {
        let q = Speaker.qualityLabel(v.identifier)
        if q.isEmpty { return "\(v.name)  ·  \(v.language)" }
        return "\(v.name)  ·  \(v.language)  ·  \(q)"
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker("音色", selection: Binding(
                        get: { store.prefs.voiceID },
                        set: { store.prefs.voiceID = $0; store.save() })) {
                        Text("自动（挑最好的）").tag("")
                        ForEach(voices, id: \.identifier) { v in
                            Text(voiceRowTitle(v)).tag(v.identifier)
                        }
                    }

                    VStack(alignment: .leading) {
                        Text("语速").font(.subheadline)
                        Slider(value: Binding(
                            get: { Double(store.prefs.rate) },
                            set: { store.prefs.rate = Float($0); store.save() }),
                               in: 0.3...0.6)
                    }

                    Button("试听一下") {
                        speaker.speak("vocabulary", voiceID: store.prefs.voiceID, rate: store.prefs.rate)
                    }
                } header: {
                    Text("发音")
                } footer: {
                    VStack(alignment: .leading, spacing: 6) {
                        if Speaker.hasBundledAudio {
                            Text("已内置 271 个常用词的真人录音，这些词直接播录音；你自己新加的词会用下面的系统音色。")
                        }
                        if Speaker.hasHighQualityVoice {
                            Text("系统音色方面，当前已在用设备上音质最好的英文音色，想换口音可以在上面切换。")
                        } else {
                            Text("系统音色现在用的是手机自带的“紧凑版”，会比较机械。想更好：设置 → 辅助功能 → 朗读内容 → 声音 → 英语 → 下载 Ava 或 Samantha（带“优质/增强”字样的）。")
                        }
                    }
                }

                Section {
                    Stepper("每日目标：\(store.prefs.dailyGoal) 个",
                            value: Binding(
                                get: { store.prefs.dailyGoal },
                                set: { store.prefs.dailyGoal = $0; store.save() }),
                            in: 5...200, step: 5)
                } header: {
                    Text("目标")
                }

                Section {
                    SecureField("DeepSeek API Key（sk- 开头）", text: Binding(
                        get: { store.prefs.llmKey },
                        set: { store.prefs.llmKey = $0 }))
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()

                    TextField("接口地址", text: Binding(
                        get: { store.prefs.llmBase },
                        set: { store.prefs.llmBase = $0 }))
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()

                    TextField("模型名", text: Binding(
                        get: { store.prefs.llmModel },
                        set: { store.prefs.llmModel = $0 }))
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                } header: {
                    Text("大模型（只用于生成词表）")
                } footer: {
                    Text("只在「AI 生成词表」时联网，背单词全程离线。Key 存在手机本地，不会上传到别处。DeepSeek 的 Key 就够了，platform.deepseek.com 充 10 元能用很久。")
                }

                Section {
                    Text("想听更自然的发音，去系统设置 → 辅助功能 → 朗读内容 → 声音 → 英语，下载「增强」或「高级」音色，回来这里就能选到。全部离线，不联网也能读。")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                } header: {
                    Text("提示")
                }

                Section {
                    Button("清空全部单词和进度", role: .destructive) { showWipe = true }
                } footer: {
                    Text("数据只存在这台手机上，iCloud 不备份。总共 \(store.total) 个单词、\(store.logs.count) 条答题记录。")
                }
            }
            .navigationTitle("设置")
            .onDisappear { store.save() }
            .confirmationDialog("确定清空？无法恢复", isPresented: $showWipe) {
                Button("清空", role: .destructive) {
                    store.words = []
                    store.logs = []
                    store.save()
                }
                Button("取消", role: .cancel) {}
            }
        }
    }
}
