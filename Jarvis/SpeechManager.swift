import Foundation
import AVFoundation
import Speech

final class SpeechManager: NSObject {
    private let synthesizer = AVSpeechSynthesizer()
    private var recognizer: SFSpeechRecognizer?
    private var request: SFSpeechAudioBufferRecognitionRequest?
    private var task: SFSpeechRecognitionTask?
    private let engine = AVAudioEngine()

    func speak(_ text: String, language: String) {
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: language) ?? AVSpeechSynthesisVoice(language: "fr-FR")
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate * 0.88
        utterance.preUtteranceDelay = 0.15
        utterance.postUtteranceDelay = 0.25
        synthesizer.speak(utterance)
    }

    func listen(language: String, completion: @escaping (String?) -> Void) {
        SFSpeechRecognizer.requestAuthorization { [weak self] auth in
            guard auth == .authorized, let self else { completion(nil); return }
            AVAudioApplication.requestRecordPermission { granted in
                guard granted else { completion(nil); return }
                DispatchQueue.main.async {
                    self.recognizer = SFSpeechRecognizer(locale: Locale(identifier: language)) ?? SFSpeechRecognizer(locale: Locale(identifier: "fr-FR"))
                    self.startRecognition(completion: completion)
                }
            }
        }
    }

    private func startRecognition(completion: @escaping (String?) -> Void) {
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.record, mode: .measurement, options: .duckOthers)
            try session.setActive(true, options: .notifyOthersOnDeactivation)
            request = SFSpeechAudioBufferRecognitionRequest()
            guard let request else { completion(nil); return }
            request.shouldReportPartialResults = false
            let input = engine.inputNode
            let format = input.outputFormat(forBus: 0)
            input.installTap(onBus: 0, bufferSize: 1024, format: format) { buffer, _ in request.append(buffer) }
            engine.prepare()
            try engine.start()
            task = recognizer?.recognitionTask(with: request) { [weak self] result, error in
                if let result, result.isFinal {
                    let text = result.bestTranscription.formattedString
                    self?.stopListening()
                    completion(text)
                } else if error != nil {
                    self?.stopListening()
                    completion(nil)
                }
            }
        } catch { stopListening(); completion(nil) }
    }

    func stopListening() {
        if engine.isRunning { engine.stop() }
        engine.inputNode.removeTap(onBus: 0)
        request?.endAudio()
        task?.cancel()
        task = nil
        request = nil
        try? AVAudioSession.sharedInstance().setActive(false)
    }
}
