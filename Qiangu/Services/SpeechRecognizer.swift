import Foundation
import Speech

class SpeechRecognizer: NSObject {
    private var recognizer: SFSpeechRecognizer?
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    private let audioEngine = AVAudioEngine()
    private var onResult: ((String) -> Void)?

    private let locale = Locale(identifier: "zh-CN")

    override init() {
        super.init()
        recognizer = SFSpeechRecognizer(locale: locale)
    }

    func requestAuthorization(completion: @escaping (Bool) -> Void) {
        SFSpeechRecognizer.requestAuthorization { status in
            DispatchQueue.main.async {
                completion(status == .authorized)
            }
        }

        AVAudioSession.sharedInstance().requestRecordPermission { granted in
            DispatchQueue.main.async {
                completion(granted && SFSpeechRecognizer.authorizationStatus() == .authorized)
            }
        }
    }

    func startRecording(onResult: @escaping (String) -> Void) {
        self.onResult = onResult

        guard let recognizer = recognizer, recognizer.isAvailable else {
            print("Speech recognizer is not available")
            return
        }

        try? AVAudioSession.sharedInstance().setCategory(
            .record,
            mode: .measurement,
            options: .duckOthers
        )
        try? AVAudioSession.sharedInstance().setActive(true, options: .notifyOthersOnDeactivation)

        recognitionRequest = SFSpeechAudioBufferRecognitionRequest()

        guard let recognitionRequest = recognitionRequest else {
            print("Unable to create request")
            return
        }

        recognitionRequest.shouldReportPartialResults = true

        recognitionTask = recognizer.recognitionTask(with: recognitionRequest) { [weak self] result, error in
            guard let self = self else { return }

            if let result = result {
                self.onResult?(result.bestTranscription.formattedString)
            }

            if let error = error {
                print("Speech recognition error: \(error)")
                self.stopRecording()
            }
        }

        let inputNode = audioEngine.inputNode
        let recordingFormat = inputNode.outputFormat(forBus: 0)

        inputNode.installTap(onBus: 0, bufferSize: 1024, format: recordingFormat) { [weak self] buffer, _ in
            self?.recognitionRequest?.append(buffer)
        }

        audioEngine.prepare()
        try? audioEngine.start()
    }

    func stopRecording() {
        audioEngine.stop()
        audioEngine.inputNode.removeTap(onBus: 0)

        recognitionRequest?.endAudio()
        recognitionRequest = nil
        recognitionTask?.cancel()
        recognitionTask = nil

        try? AVAudioSession.sharedInstance().setActive(false)
    }
}
