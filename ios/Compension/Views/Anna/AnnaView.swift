import SwiftUI
import Speech
import AVFoundation

// Anna – KI-Assistentin für bKV-Leistungen
struct AnnaView: View {
    @State private var messages: [AnnaMessage] = [
        AnnaMessage(
            content: "Hallo! Ich bin Anna, Ihre persönliche Assistentin für bKV-Leistungen. Wie kann ich Ihnen helfen?",
            isUser: false
        )
    ]
    @State private var inputText = ""
    @State private var isListening = false
    @State private var isThinking = false
    @State private var speechRecognizer = SFSpeechRecognizer(locale: Locale(identifier: "de-DE"))
    @State private var recognitionTask: SFSpeechRecognitionTask?
    @State private var audioEngine = AVAudioEngine()
    @FocusState private var inputFocused: Bool

    private let suggestions: [AnnaSuggestion] = [
        AnnaSuggestion(text: "Welche Leistungen sind erstattet?", icon: "list.bullet.rectangle"),
        AnnaSuggestion(text: "Wie reiche ich eine Rechnung ein?", icon: "doc.badge.plus"),
        AnnaSuggestion(text: "Zahnbehandlung abrechnen", icon: "mouth.fill"),
        AnnaSuggestion(text: "Brille / Sehhilfe erstatten", icon: "eyeglasses"),
    ]

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Messages
                ScrollViewReader { proxy in
                    ScrollView {
                        VStack(spacing: 12) {
                            if messages.count == 1 {
                                suggestionsGrid
                                    .padding(.top, 8)
                            }
                            ForEach(messages) { msg in
                                messageBubble(msg)
                                    .id(msg.id)
                            }
                        }
                        .padding(16)
                    }
                    .onChange(of: messages.count) { _, _ in
                        withAnimation { proxy.scrollTo(messages.last?.id) }
                    }
                }

                Divider()

                // Input bar
                inputBar
            }
            .background(Color.lightGrey)
            .navigationTitle("Anna")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    HStack(spacing: 8) {
                        Circle()
                            .fill(Color.pistachio)
                            .frame(width: 28, height: 28)
                            .overlay(
                                Text("A")
                                    .font(.caption.bold())
                                    .foregroundStyle(Color.darkText)
                            )
                        VStack(alignment: .leading, spacing: 1) {
                            Text("Anna")
                                .font(.subheadline.bold())
                            Text("bKV-Assistentin")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        messages = [messages[0]]
                    } label: {
                        Image(systemName: "arrow.counterclockwise")
                    }
                }
            }
        }
    }

    // MARK: - Subviews

    private var suggestionsGrid: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Häufige Fragen")
                .font(.caption)
                .foregroundStyle(.secondary)
                .padding(.leading, 4)
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                ForEach(suggestions) { s in
                    Button {
                        send(text: s.text)
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: s.icon)
                                .font(.caption)
                                .foregroundStyle(Color.pistachio)
                            Text(s.text)
                                .font(.caption)
                                .multilineTextAlignment(.leading)
                                .foregroundStyle(Color.darkText)
                            Spacer()
                        }
                        .padding(10)
                        .background(Color.white)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                        .shadow(color: .cardShadow, radius: 4, y: 1)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func messageBubble(_ msg: AnnaMessage) -> some View {
        HStack(alignment: .bottom, spacing: 8) {
            if !msg.isUser {
                Circle()
                    .fill(Color.pistachio)
                    .frame(width: 28, height: 28)
                    .overlay(Text("A").font(.caption2.bold()).foregroundStyle(Color.darkText))
            }
            if msg.isUser { Spacer(minLength: 60) }

            Group {
                if msg.isLoading {
                    HStack(spacing: 4) {
                        ForEach(0..<3) { i in
                            Circle()
                                .fill(Color.secondary)
                                .frame(width: 7, height: 7)
                                .opacity(0.5)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                } else {
                    Text(msg.content)
                        .font(.subheadline)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                }
            }
            .background(msg.isUser ? Color.pistachio : Color.white)
            .foregroundStyle(msg.isUser ? Color.darkText : Color.primary)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .shadow(color: .cardShadow, radius: 4, y: 1)

            if !msg.isUser { Spacer(minLength: 60) }
            if msg.isUser {
                Circle()
                    .fill(Color.secondary.opacity(0.2))
                    .frame(width: 28, height: 28)
                    .overlay(Image(systemName: "person.fill").font(.caption2).foregroundStyle(.secondary))
            }
        }
    }

    private var inputBar: some View {
        HStack(spacing: 10) {
            TextField("Frage stellen …", text: $inputText, axis: .vertical)
                .lineLimit(1...4)
                .focused($inputFocused)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(Color.lightGrey)
                .clipShape(RoundedRectangle(cornerRadius: 20))

            // Voice button
            Button {
                toggleListening()
            } label: {
                Image(systemName: isListening ? "mic.fill" : "mic")
                    .foregroundStyle(isListening ? Color.red : Color.secondary)
                    .frame(width: 36, height: 36)
                    .background(isListening ? Color.red.opacity(0.1) : Color.lightGrey)
                    .clipShape(Circle())
            }

            // Send button
            Button {
                let text = inputText.trimmingCharacters(in: .whitespacesAndNewlines)
                guard !text.isEmpty else { return }
                inputText = ""
                send(text: text)
            } label: {
                Image(systemName: "arrow.up.circle.fill")
                    .font(.system(size: 32))
                    .foregroundStyle(inputText.isEmpty ? Color.secondary : Color.pistachio)
            }
            .disabled(inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Color.white)
    }

    // MARK: - Logic

    private func send(text: String) {
        messages.append(AnnaMessage(content: text, isUser: true))
        let placeholder = AnnaMessage(content: "", isUser: false, isLoading: true)
        messages.append(placeholder)
        isThinking = true

        Task {
            do {
                let reply = try await APIClient.shared.sendAnnaMessage(text)
                await MainActor.run {
                    if let idx = messages.firstIndex(where: { $0.id == placeholder.id }) {
                        messages[idx] = AnnaMessage(content: reply, isUser: false)
                    }
                    isThinking = false
                }
            } catch {
                // Fallback: lokale bKV-Antworten
                await MainActor.run {
                    if let idx = messages.firstIndex(where: { $0.id == placeholder.id }) {
                        messages[idx] = AnnaMessage(content: localAnswer(for: text), isUser: false)
                    }
                    isThinking = false
                }
            }
        }
    }

    private func localAnswer(for question: String) -> String {
        let q = question.lowercased()
        if q.contains("zahn") { return "Zahnbehandlungen sind je nach Tarif bis zu 100% erstattungsfähig. Reichen Sie die Original-Rechnung über \"Rechnung einreichen\" ein." }
        if q.contains("brille") || q.contains("seh") { return "Sehhilfen werden mit Vorlage einer Verordnung erstattet. Typisch: 150–300 € pro Jahr. Laden Sie Rezept und Rechnung hoch." }
        if q.contains("einreichen") || q.contains("abrechnen") { return "Tippen Sie unten auf \"Rechnung einreichen\". Wählen Sie Ihren bKV-Vertrag, die Kategorie, laden Sie ein Foto der Rechnung hoch und tippen Sie auf \"Einreichen\"." }
        if q.contains("leistung") || q.contains("erstattet") { return "Ihre bKV umfasst typischerweise: Zahnbehandlung, Sehhilfen, Medikamente, Vorsorgeuntersuchungen, Psychotherapie und stationäre Zusatzleistungen. Details stehen in Ihrem Versicherungsschein." }
        if q.contains("wartezeit") { return "Die meisten bKV-Tarife haben keine Wartezeit für ambulante Leistungen. Für Zahnersatz können 3–6 Monate Wartezeit bestehen." }
        return "Ich konnte Ihre Frage nicht eindeutig beantworten. Bitte kontaktieren Sie Ihren COMPENSION-Betreuer oder schauen Sie in Ihren Versicherungsunterlagen nach."
    }

    private func toggleListening() {
        if isListening {
            stopListening()
        } else {
            startListening()
        }
    }

    private func startListening() {
        SFSpeechRecognizer.requestAuthorization { status in
            guard status == .authorized else { return }
            DispatchQueue.main.async { self.isListening = true }

            let request = SFSpeechAudioBufferRecognitionRequest()
            let inputNode = audioEngine.inputNode
            request.shouldReportPartialResults = true

            recognitionTask = speechRecognizer?.recognitionTask(with: request) { result, error in
                if let r = result { self.inputText = r.bestTranscription.formattedString }
                if error != nil || result?.isFinal == true { self.stopListening() }
            }

            let format = inputNode.outputFormat(forBus: 0)
            inputNode.installTap(onBus: 0, bufferSize: 1024, format: format) { buf, _ in
                request.append(buf)
            }
            try? audioEngine.start()
        }
    }

    private func stopListening() {
        audioEngine.stop()
        audioEngine.inputNode.removeTap(onBus: 0)
        recognitionTask?.cancel()
        isListening = false
    }
}

#Preview {
    AnnaView()
}
