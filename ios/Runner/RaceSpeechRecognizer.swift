import AVFoundation
import Flutter
import Speech

final class RaceSpeechRecognizer {
  private var reply: FlutterResult?
  private var attempt = 0
  private var recognizer: SFSpeechRecognizer?
  private var task: SFSpeechRecognitionTask?
  private var request: SFSpeechAudioBufferRecognitionRequest?
  private var engine: AVAudioEngine?
  private var previousAudioSettings: (
    AVAudioSession.Category, AVAudioSession.Mode, AVAudioSession.CategoryOptions
  )?
  private var deadline: DispatchWorkItem?
  private var endpoint: DispatchWorkItem?
  private var finishing = false

  func listen(_ result: @escaping FlutterResult) {
    guard reply == nil else {
      result(FlutterError(code: "busy", message: nil, details: nil))
      return
    }
    guard let local = SFSpeechRecognizer(locale: Locale(identifier: "en-US")),
      local.supportsOnDeviceRecognition
    else {
      result(FlutterError(code: "unavailable", message: nil, details: nil))
      return
    }

    attempt += 1
    let current = attempt
    reply = result
    recognizer = local
    SFSpeechRecognizer.requestAuthorization { [weak self] status in
      DispatchQueue.main.async {
        guard let self, self.isActive(current) else { return }
        guard status == .authorized else {
          self.complete(error: "permission")
          return
        }
        self.requestMicrophone(for: current)
      }
    }
  }

  private func requestMicrophone(for current: Int) {
    let response: (Bool) -> Void = { [weak self] allowed in
      DispatchQueue.main.async {
        guard let self, self.isActive(current) else { return }
        if allowed {
          self.start(for: current)
        } else {
          self.complete(error: "permission")
        }
      }
    }
    if #available(iOS 17, *) {
      AVAudioApplication.requestRecordPermission(completionHandler: response)
    } else {
      AVAudioSession.sharedInstance().requestRecordPermission(response)
    }
  }

  private func start(for current: Int) {
    guard let recognizer, recognizer.isAvailable, recognizer.supportsOnDeviceRecognition else {
      complete(error: "unavailable")
      return
    }
    let audio = AVAudioSession.sharedInstance()
    previousAudioSettings = (audio.category, audio.mode, audio.categoryOptions)

    do {
      try audio.setCategory(.record, mode: .measurement)
      try audio.setActive(true)
      let audioEngine = AVAudioEngine()
      let input = audioEngine.inputNode
      let format = input.outputFormat(forBus: 0)
      guard format.sampleRate > 0, format.channelCount > 0 else {
        complete(error: "audio")
        return
      }

      let audioRequest = SFSpeechAudioBufferRecognitionRequest()
      audioRequest.requiresOnDeviceRecognition = true
      audioRequest.shouldReportPartialResults = true
      audioRequest.contextualStrings = ["zero", "enter", "tap"]
      request = audioRequest
      engine = audioEngine
      input.installTap(onBus: 0, bufferSize: 1024, format: format) { buffer, _ in
        audioRequest.append(buffer)
      }

      audioEngine.prepare()
      try audioEngine.start()
      task = recognizer.recognitionTask(with: audioRequest) { [weak self] result, error in
        DispatchQueue.main.async {
          guard let self, self.isActive(current) else { return }
          if let result, result.isFinal {
            self.complete(transcripts: result.transcriptions.prefix(3).map(\.formattedString))
          } else if error != nil {
            self.complete(error: "no_match")
          } else if let result, !self.finishing {
            self.scheduleEndpoint(for: current, text: result.bestTranscription.formattedString)
          }
        }
      }

      let timeout = DispatchWorkItem { [weak self] in self?.finishAudio(for: current) }
      deadline = timeout
      DispatchQueue.main.asyncAfter(deadline: .now() + .seconds(6), execute: timeout)
    } catch {
      complete(error: "audio")
    }
  }

  private func scheduleEndpoint(for current: Int, text: String) {
    endpoint?.cancel()
    let tail = text.lowercased().split(separator: " ").last?
      .trimmingCharacters(in: .punctuationCharacters)
    guard tail == "tap" || tail == "enter" else { return }

    // Partial speech only helps find the endpoint. Dart receives the final transcript.
    let stop = DispatchWorkItem { [weak self] in self?.finishAudio(for: current) }
    endpoint = stop
    DispatchQueue.main.asyncAfter(deadline: .now() + .milliseconds(550), execute: stop)
  }

  private func finishAudio(for current: Int) {
    guard isActive(current), !finishing else { return }
    finishing = true
    deadline?.cancel()
    endpoint?.cancel()
    stopMicrophone()
    request?.endAudio()
    let timeout = DispatchWorkItem { [weak self] in
      guard let self, self.isActive(current) else { return }
      self.complete(error: "no_match")
    }
    deadline = timeout
    DispatchQueue.main.asyncAfter(deadline: .now() + .seconds(2), execute: timeout)
  }

  private func isActive(_ current: Int) -> Bool {
    reply != nil && attempt == current
  }

  private func stopMicrophone() {
    if let engine {
      engine.stop()
      engine.inputNode.removeTap(onBus: 0)
      self.engine = nil
    }
  }

  func cancel() { complete() }

  private func complete(transcripts: [String] = [], error: String? = nil) {
    let pending = reply
    reply = nil
    deadline?.cancel()
    endpoint?.cancel()
    deadline = nil
    endpoint = nil
    stopMicrophone()
    task?.cancel()
    request = nil
    task = nil
    recognizer = nil
    finishing = false
    if let (category, mode, options) = previousAudioSettings {
      let audio = AVAudioSession.sharedInstance()
      try? audio.setActive(false, options: .notifyOthersOnDeactivation)
      try? audio.setCategory(category, mode: mode, options: options)
      previousAudioSettings = nil
    }
    if let error {
      pending?(FlutterError(code: error, message: nil, details: nil))
    } else {
      pending?(transcripts)
    }
  }
}
