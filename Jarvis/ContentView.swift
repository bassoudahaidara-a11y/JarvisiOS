import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var model: JarvisModel
    @State private var draft = ""
    var body: some View {
        VStack(spacing: 18) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("J.A.R.V.I.S.").font(.system(size: 27, weight: .bold, design: .rounded))
                    Text(model.isOnline ? "EN LIGNE" : "MODE LOCAL").font(.caption2).foregroundStyle(model.isOnline ? .green : .orange)
                }
                Spacer()
                Button { model.showSettings.toggle() } label: { Image(systemName: "gearshape.fill").font(.title2) }
            }.padding(.horizontal)
            ZStack {
                Circle().fill(LinearGradient(colors: [.cyan.opacity(0.12), .blue.opacity(0.35), .purple.opacity(0.15)], startPoint: .topLeading, endPoint: .bottomTrailing)).frame(width: 150, height: 150)
                Circle().stroke(.cyan.opacity(0.7), lineWidth: 2).frame(width: 118, height: 118)
                Image(systemName: model.isListening ? "waveform" : "sparkles").font(.system(size: 42)).foregroundStyle(.cyan)
            }.padding(.vertical, 6)
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 12) {
                    ForEach(model.messages) { item in
                        VStack(alignment: .leading, spacing: 5) {
                            Text(item.role == .user ? "VOUS" : "JARVIS").font(.caption2.bold()).foregroundStyle(item.role == .user ? .cyan : .mint)
                            Text(item.text).textSelection(.enabled)
                        }.padding(12).frame(maxWidth: .infinity, alignment: .leading)
                            .background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 14))
                    }
                }.padding(.horizontal)
            }
            HStack(spacing: 10) {
                Button { model.toggleListening() } label: {
                    Image(systemName: model.isListening ? "stop.fill" : "mic.fill").frame(width: 44, height: 48)
                }.buttonStyle(.borderedProminent).tint(.cyan)
                TextField("Parlez ou écrivez à Jarvis…", text: $draft, axis: .vertical)
                    .textFieldStyle(.roundedBorder).lineLimit(1...4)
                Button {
                    let text = draft.trimmingCharacters(in: .whitespacesAndNewlines)
                    guard !text.isEmpty else { return }
                    draft = ""; Task { await model.send(text) }
                } label: { Image(systemName: "arrow.up.circle.fill").font(.system(size: 32)) }
                    .disabled(draft.trimmingCharacters(in: .whitespaces).isEmpty)
            }.padding(.horizontal).padding(.bottom, 8)
        }
        .background(Color(red: 0.025, green: 0.045, blue: 0.09).ignoresSafeArea())
        .foregroundStyle(.white)
        .sheet(isPresented: $model.showSettings) { SettingsView().environmentObject(model) }
    }
}

struct SettingsView: View {
    @EnvironmentObject private var model: JarvisModel
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        NavigationStack {
            Form {
                Section("Connexion IA") {
                    SecureField("Clé API Groq / compatible OpenAI", text: $model.apiKey)
                    TextField("URL API", text: $model.baseURL)
                    TextField("Modèle", text: $model.modelName)
                    Toggle("Lire les réponses à voix haute", isOn: $model.speakReplies)
                }
                Section("Langue") {
                    Picker("Voix", selection: $model.voiceLanguage) {
                        Text("Français").tag("fr-FR")
                        Text("Bambara (si voix installée)").tag("bm-ML")
                    }
                    Text("La disponibilité d'une voix bambara dépend d'iOS et des voix installées sur l'iPhone.")
                        .font(.footnote).foregroundStyle(.secondary)
                }
                Section {
                    Button("Effacer la conversation", role: .destructive) { model.messages.removeAll() }
                }
            }.navigationTitle("Réglages").toolbar { ToolbarItem(placement: .confirmationAction) { Button("Fermer") { dismiss() } } }
        }
    }
}
