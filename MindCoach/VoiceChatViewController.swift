//
//  VoiceChatViewController.swift
//  MindCoach
//
//  Created by AI Assistant on 31/08/2025.
//

import UIKit
import AVFoundation
import Speech
import Foundation

class VoiceChatViewController: UIViewController {
    
    // MARK: - IBOutlets
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var microphoneButton: UIButton!
    @IBOutlet weak var instructionLabel: UILabel!
    @IBOutlet weak var endSessionButton: UIButton!
    
    // MARK: - Properties
    
    var selectedCategory: CoachingCategoriesViewController.CoachingCategory?
    
    private var aiCoachingEngine = AICoachingEngine()
    private var speechRecognizer: SFSpeechRecognizer?
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    private var audioEngine = AVAudioEngine()
    private var synthesizer = AVSpeechSynthesizer()
    
    // MCP Provider for Gemini integration
    private let mcpProvider = GeminiMCPProvider()
    private var conversationHistory: [MCPMessage] = []
    
    private var isListening = false
    private var isProcessing = false
    
    private enum VoiceState {
        case idle
        case listening
        case processing
        case speaking
    }
    
    private var currentState: VoiceState = .idle {
        didSet {
            updateUI(for: currentState)
        }
    }
    
    // MARK: - Lifecycle Methods
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupSpeechRecognition()
        setupAudioSession()
        requestPermissions()
        setupThemeNotification()
        startVoiceSession()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        applyCurrentTheme()
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        stopListening()
        synthesizer.stopSpeaking(at: .immediate)
    }
    
    // MARK: - UI Setup
    
    private func setupUI() {
        title = selectedCategory?.title ?? "Voice Coaching"
        view.backgroundColor = UIColor.systemBackground
        
        // Configure title label
        titleLabel.text = "Voice Coaching Session"
        titleLabel.font = UIFont.systemFont(ofSize: 24, weight: .bold)
        titleLabel.textColor = UIColor.label
        titleLabel.textAlignment = .center
        
        // Configure instruction label
        instructionLabel.text = "Tap to speak with your AI coach"
        instructionLabel.font = UIFont.systemFont(ofSize: 18, weight: .medium)
        instructionLabel.textColor = UIColor.secondaryLabel
        instructionLabel.textAlignment = .center
        instructionLabel.numberOfLines = 0
        
        // Configure microphone button
        setupMicrophoneButton()
        
        // Configure end session button
        endSessionButton.setTitle("End Session", for: .normal)
        endSessionButton.setTitleColor(UIColor.systemRed, for: .normal)
        endSessionButton.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        endSessionButton.addTarget(self, action: #selector(endSessionTapped), for: .touchUpInside)
        
        // Add navigation bar button for ending session
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            title: "End Session",
            style: .plain,
            target: self,
            action: #selector(endSessionTapped(_:))
        )
        navigationItem.rightBarButtonItem?.tintColor = UIColor.systemRed
        
        // Initial state
        currentState = .idle
    }
    
    private func setupMicrophoneButton() {
        microphoneButton.backgroundColor = UIColor.systemBlue
        microphoneButton.tintColor = UIColor.white
        microphoneButton.layer.cornerRadius = 25
        microphoneButton.layer.masksToBounds = true
        
        // Add button shadow
        microphoneButton.layer.shadowColor = UIColor.systemBlue.cgColor
        microphoneButton.layer.shadowOffset = CGSize(width: 0, height: 4)
        microphoneButton.layer.shadowRadius = 8
        microphoneButton.layer.shadowOpacity = 0.3
        microphoneButton.layer.masksToBounds = false
        
        // Microphone button action is connected via storyboard
    }
    
    private func updateUI(for state: VoiceState) {
        DispatchQueue.main.async {
            switch state {
            case .idle:
                self.microphoneButton.backgroundColor = UIColor.systemBlue
                self.microphoneButton.setImage(UIImage(systemName: "mic.fill"), for: .normal)
                self.instructionLabel.text = "Tap to speak with your AI coach"
                self.microphoneButton.isEnabled = true
                
            case .listening:
                self.microphoneButton.backgroundColor = UIColor.systemRed
                self.microphoneButton.setImage(UIImage(systemName: "stop.fill"), for: .normal)
                self.instructionLabel.text = "Listening... Tap to stop"
                self.microphoneButton.isEnabled = true
                self.animatePulse()
                
            case .processing:
                self.microphoneButton.backgroundColor = UIColor.systemOrange
                self.microphoneButton.setImage(UIImage(systemName: "brain.head.profile"), for: .normal)
                self.instructionLabel.text = "Processing your message..."
                self.microphoneButton.isEnabled = false
                
            case .speaking:
                self.microphoneButton.backgroundColor = UIColor.systemGreen
                self.microphoneButton.setImage(UIImage(systemName: "speaker.wave.2.fill"), for: .normal)
                self.instructionLabel.text = "AI Coach is speaking..."
                self.microphoneButton.isEnabled = false
            }
        }
    }
    
    // MARK: - Speech Recognition Setup
    
    private func setupSpeechRecognition() {
        speechRecognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))
        speechRecognizer?.delegate = self
        synthesizer.delegate = self
    }
    
    private func setupAudioSession() {
        let audioSession = AVAudioSession.sharedInstance()
        do {
            try audioSession.setCategory(.playAndRecord, mode: .measurement, options: .duckOthers)
            try audioSession.setActive(true, options: .notifyOthersOnDeactivation)
        } catch {
            print("Audio session setup error: \(error)")
        }
    }
    
    // MARK: - Permissions
    
    private func requestPermissions() {
        // Request microphone permission
        AVAudioSession.sharedInstance().requestRecordPermission { [weak self] granted in
            DispatchQueue.main.async {
                if !granted {
                    self?.showPermissionAlert(for: "Microphone")
                }
            }
        }
        
        // Request speech recognition permission
        SFSpeechRecognizer.requestAuthorization { [weak self] status in
            DispatchQueue.main.async {
                switch status {
                case .notDetermined, .denied, .restricted:
                    self?.showPermissionAlert(for: "Speech Recognition")
                case .authorized:
                    break
                @unknown default:
                    break
                }
            }
        }
    }
    
    private func showPermissionAlert(for feature: String) {
        let alert = UIAlertController(
            title: "\(feature) Permission Required",
            message: "Please enable \(feature.lowercased()) permission in Settings to use voice coaching.",
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Settings", style: .default) { _ in
            if let settingsUrl = URL(string: UIApplication.openSettingsURLString) {
                UIApplication.shared.open(settingsUrl)
            }
        })
        
        present(alert, animated: true)
    }
    
    // MARK: - Voice Session Management
    
    private func startVoiceSession() {
        // Welcome the user with speech
        let welcomeMessage = aiCoachingEngine.getWelcomeMessage(for: selectedCategory?.type ?? .general)
        speak(text: welcomeMessage)
    }
    
    private func startListening() {
        guard !audioEngine.isRunning else { return }
        
        // Cancel previous task
        recognitionTask?.cancel()
        recognitionTask = nil
        
        // Create recognition request
        recognitionRequest = SFSpeechAudioBufferRecognitionRequest()
        
        guard let recognitionRequest = recognitionRequest else {
            print("Unable to create recognition request")
            return
        }
        
        recognitionRequest.shouldReportPartialResults = true
        
        // Get audio input node
        let inputNode = audioEngine.inputNode
        
        // Create recognition task
        recognitionTask = speechRecognizer?.recognitionTask(with: recognitionRequest) { [weak self] result, error in
            var isFinal = false
            
            if let result = result {
                isFinal = result.isFinal
                
                if isFinal {
                    let spokenText = result.bestTranscription.formattedString
                    self?.handleSpokenInput(spokenText)
                }
            }
            
            if error != nil || isFinal {
                self?.audioEngine.stop()
                inputNode.removeTap(onBus: 0)
                self?.recognitionRequest = nil
                self?.recognitionTask = nil
                
                if self?.currentState == .listening {
                    self?.currentState = .idle
                }
            }
        }
        
        // Configure audio format and start recording
        let recordingFormat = inputNode.outputFormat(forBus: 0)
        inputNode.installTap(onBus: 0, bufferSize: 1024, format: recordingFormat) { buffer, _ in
            recognitionRequest.append(buffer)
        }
        
        audioEngine.prepare()
        
        do {
            try audioEngine.start()
            currentState = .listening
            isListening = true
        } catch {
            print("Audio engine start error: \(error)")
            currentState = .idle
        }
    }
    
    private func stopListening() {
        if audioEngine.isRunning {
            audioEngine.stop()
            recognitionRequest?.endAudio()
            isListening = false
        }
    }
    
    private func handleSpokenInput(_ text: String) {
        print("User said: \(text)")
        
        currentState = .processing
        
        // Add user message to conversation history
        let userMessage = MCPMessage(role: .user, content: text, timestamp: Date())
        conversationHistory.append(userMessage)
        
        // Create MCP context for voice chat
        let categoryContext = getCategoryContext()
        let systemPrompt = """
        You are a compassionate, experienced mental wellness coach providing voice-based support for \(categoryContext).
        
        Respond in a warm, empathetic, and supportive tone suitable for spoken conversation.
        Keep responses conversational and under 100 words for voice delivery.
        Focus on validation, gentle guidance, or helpful techniques.
        
        Respond as a caring female therapist would, with warmth and understanding.
        """
        
        let context = MCPContext(
            category: categoryContext,
            conversationHistory: conversationHistory,
            systemPrompt: systemPrompt
        )
        
        // Send to MCP Provider
        mcpProvider.sendMessage(text, context: context) { [weak self] response in
            DispatchQueue.main.async {
                if let error = response.error {
                    print("MCP Error: \(error.message)")
                    // Fallback to local AI coaching engine
                    self?.handleMCPFallback(text: text)
                } else {
                    // Add assistant response to conversation history
                    let assistantMessage = MCPMessage(role: .assistant, content: response.content, timestamp: Date())
                    self?.conversationHistory.append(assistantMessage)
                    
                    // Speak the response
                    self?.speak(text: response.content)
                }
            }
        }
    }
    
    private func handleMCPFallback(text: String) {
        aiCoachingEngine.getResponse(
            to: text,
            category: selectedCategory?.type ?? .general,
            conversationHistory: []
        ) { [weak self] response in
            DispatchQueue.main.async {
                self?.speak(text: response)
            }
        }
    }
    
    // MARK: - MCP Integration Helper
    
    private func getCategoryContext() -> String {
        switch selectedCategory?.type {
        case .anxiety:
            return "anxiety and worry management"
        case .depression:
            return "depression and mood support"
        case .stress:
            return "stress relief and coping strategies"
        case .trauma:
            return "trauma processing and healing"
        case .relationships:
            return "relationship guidance and communication"
        case .selfEsteem:
            return "self-esteem and confidence building"
        case .sleep:
            return "sleep improvement and rest"
        case .grief:
            return "grief processing and loss support"
        case .anger:
            return "anger management and emotional regulation"
        case .general, .none:
            return "general mental wellness and self-care"
        }
    }
    
    private func speak(text: String) {
        currentState = .speaking
        
        let utterance = AVSpeechUtterance(string: text)
        
        // Get selected voice from settings
        let selectedVoiceType = SettingsManager.shared.selectedVoiceType
        utterance.voice = selectedVoiceType.getVoice()
        
        // Use settings for voice configuration
        let voiceConfig = SettingsManager.shared.voiceTone.voiceConfiguration
        utterance.rate = voiceConfig.rate
        utterance.pitchMultiplier = voiceConfig.pitch
        utterance.volume = voiceConfig.volume
        
        synthesizer.speak(utterance)
    }
    
    // MARK: - Animation Methods
    
    private func animatePulse() {
        UIView.animate(withDuration: 0.6, delay: 0, options: [.repeat, .autoreverse, .allowUserInteraction]) {
            self.microphoneButton.transform = CGAffineTransform(scaleX: 1.1, y: 1.1)
        }
    }
    
    private func stopPulseAnimation() {
        microphoneButton.layer.removeAllAnimations()
        microphoneButton.transform = .identity
    }
    
    // MARK: - Actions
    
    @IBAction private func microphoneButtonTapped(_ sender: UIButton) {
        // Add haptic feedback
        let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
        impactFeedback.impactOccurred()
        
        switch currentState {
        case .idle:
            startListening()
        case .listening:
            stopListening()
            currentState = .idle
        case .processing, .speaking:
            // Do nothing when processing or speaking
            break
        }
    }
    
    @IBAction private func endSessionTapped(_ sender: Any) {
        let alertController = UIAlertController(
            title: "End Voice Session",
            message: "Are you sure you want to end this voice coaching session?",
            preferredStyle: .alert
        )
        
        alertController.addAction(UIAlertAction(title: "Continue Session", style: .cancel))
        alertController.addAction(UIAlertAction(title: "End Session", style: .destructive) { [weak self] _ in
            self?.stopListening()
            self?.synthesizer.stopSpeaking(at: .immediate)
            self?.navigationController?.popToRootViewController(animated: true)
        })
        
        present(alertController, animated: true)
    }
}

// MARK: - SFSpeechRecognizerDelegate

extension VoiceChatViewController: SFSpeechRecognizerDelegate {
    
    func speechRecognizer(_ speechRecognizer: SFSpeechRecognizer, availabilityDidChange available: Bool) {
        DispatchQueue.main.async {
            self.microphoneButton.isEnabled = available && self.currentState != .processing && self.currentState != .speaking
        }
    }
}

// MARK: - AVSpeechSynthesizerDelegate

extension VoiceChatViewController: AVSpeechSynthesizerDelegate {
    
    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didStart utterance: AVSpeechUtterance) {
        currentState = .speaking
    }
    
    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        currentState = .idle
        stopPulseAnimation()
    }
    
    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        currentState = .idle
        stopPulseAnimation()
    }
}

// MARK: - Theme Management

extension VoiceChatViewController {
    
    private func setupThemeNotification() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(themeDidChange),
            name: .themeDidChange,
            object: nil
        )
    }
    
    @objc private func themeDidChange() {
        applyCurrentTheme()
    }
    
    private func applyCurrentTheme() {
        let theme = SettingsManager.shared.theme
        
        view.backgroundColor = theme.backgroundColor
        
        // Update button colors based on current state
        updateButtonTheme(theme: theme)
        
        // Update labels
        titleLabel.textColor = theme.textColor
        instructionLabel.textColor = theme.textColor
        
        // Update navigation bar
        navigationController?.navigationBar.backgroundColor = theme.primaryColor
        navigationController?.navigationBar.tintColor = theme.textColor
    }
    
    private func updateButtonTheme(theme: AppTheme) {
        let baseColor = theme.accentColor
        
        switch currentState {
        case .idle:
            microphoneButton.backgroundColor = baseColor
        case .listening:
            microphoneButton.backgroundColor = UIColor.systemRed
        case .processing:
            microphoneButton.backgroundColor = UIColor.systemOrange
        case .speaking:
            microphoneButton.backgroundColor = UIColor.systemGreen
        }
        
        endSessionButton.setTitleColor(theme.primaryColor, for: .normal)
    }
}