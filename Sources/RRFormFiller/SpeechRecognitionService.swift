//
//  SpeechRecognitionService.swift
//  RRFormFiller
//
//  Created by Rajasekhar on 26/09/25.
//

import Foundation
import Speech
import AVFoundation

// MARK: - Speech Recognition Service

/// Service for handling speech recognition functionality
@available(iOS 15.0, *)
public final class SpeechRecognitionService: ObservableObject {
    
    // MARK: - Published Properties
    @Published public private(set) var isListening = false
    @Published public private(set) var recognizedText = ""
    @Published public private(set) var lastError: FormFillerError?
    
    // MARK: - Private Properties
    private let speechRecognizer: SFSpeechRecognizer?
    private let audioEngine = AVAudioEngine()
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    
    // MARK: - Callbacks
    public var onTextRecognized: ((String) -> Void)?
    public var onError: ((FormFillerError) -> Void)?
    public var onListeningStateChanged: ((Bool) -> Void)?
    
    // MARK: - Initialization
    public init() {
        self.speechRecognizer = SFSpeechRecognizer()
        requestSpeechRecognitionAuthorization()
    }
    
    // MARK: - Public Methods
    
    /// Starts listening for voice input
    public func startListening() {
        guard let speechRecognizer = speechRecognizer, speechRecognizer.isAvailable else {
            lastError = .speechRecognitionNotAvailable
            onError?(.speechRecognitionNotAvailable)
            return
        }
        
        startSpeechRecognition()
    }
    
    /// Stops listening for voice input
    public func stopListening() {
        stopSpeechRecognition()
    }
    
    // MARK: - Private Methods
    
    private func requestSpeechRecognitionAuthorization() {
        SFSpeechRecognizer.requestAuthorization { [weak self] authStatus in
            DispatchQueue.main.async {
                switch authStatus {
                case .authorized:
                    break
                case .denied, .restricted, .notDetermined:
                    self?.lastError = .speechRecognitionDenied
                    self?.onError?(.speechRecognitionDenied)
                @unknown default:
                    break
                }
            }
        }
    }
    
    private func startSpeechRecognition() {
        // Cancel any existing recognition task
        recognitionTask?.cancel()
        recognitionTask = nil
        
        // Configure audio session
        do {
            let audioSession = AVAudioSession.sharedInstance()
            try audioSession.setCategory(.record, mode: .measurement, options: .duckOthers)
            try audioSession.setActive(true, options: .notifyOthersOnDeactivation)
        } catch {
            lastError = .audioSessionError
            onError?(.audioSessionError)
            return
        }
        
        // Create recognition request
        recognitionRequest = SFSpeechAudioBufferRecognitionRequest()
        guard let recognitionRequest = recognitionRequest else {
            lastError = .speechRecognitionNotAvailable
            onError?(.speechRecognitionNotAvailable)
            return
        }
        
        recognitionRequest.shouldReportPartialResults = true
        
        // Start recognition task
        recognitionTask = speechRecognizer?.recognitionTask(with: recognitionRequest) { [weak self] result, error in
            DispatchQueue.main.async {
                if let result = result {
                    self?.recognizedText = result.bestTranscription.formattedString
                    self?.onTextRecognized?(result.bestTranscription.formattedString)
                    
                    if result.isFinal {
                        self?.stopListening()
                    }
                }
                
                if let error = error {
                    self?.lastError = .speechRecognitionNotAvailable
                    self?.onError?(.speechRecognitionNotAvailable)
                }
            }
        }
        
        // Configure audio engine
        let inputNode = audioEngine.inputNode
        let recordingFormat = inputNode.outputFormat(forBus: 0)
        
        inputNode.installTap(onBus: 0, bufferSize: 1024, format: recordingFormat) { buffer, _ in
            recognitionRequest.append(buffer)
        }
        
        audioEngine.prepare()
        
        do {
            try audioEngine.start()
            isListening = true
            onListeningStateChanged?(true)
        } catch {
            lastError = .audioSessionError
            onError?(.audioSessionError)
        }
    }
    
    private func stopSpeechRecognition() {
        audioEngine.stop()
        audioEngine.inputNode.removeTap(onBus: 0)
        
        recognitionRequest?.endAudio()
        recognitionRequest = nil
        
        recognitionTask?.cancel()
        recognitionTask = nil
        
        isListening = false
        onListeningStateChanged?(false)
    }
}
