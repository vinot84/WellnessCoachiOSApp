//
//  SettingsViewController.swift
//  MindCoach
//
//  Created by AI Assistant on 02/09/2025.
//

import UIKit
import AVFoundation

class SettingsViewController: UIViewController {
    
    // MARK: - IBOutlets
    @IBOutlet weak var voiceToneSegmentedControl: UISegmentedControl!
    @IBOutlet weak var voiceTypeSegmentedControl: UISegmentedControl!
    @IBOutlet weak var themeSegmentedControl: UISegmentedControl!
    @IBOutlet weak var voiceDemoButton: UIButton!
    @IBOutlet weak var saveButton: UIButton!
    
    // MARK: - Properties
    private let settingsManager = SettingsManager.shared
    private let speechSynthesizer = AVSpeechSynthesizer()
    
    // MARK: - Lifecycle Methods
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        loadCurrentSettings()
        setupAccessibility()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        applyCurrentTheme()
    }
    
    // MARK: - UI Setup
    
    private func setupUI() {
        title = "Settings"
        navigationController?.navigationBar.prefersLargeTitles = true
        
        // Configure voice tone options
        voiceToneSegmentedControl.removeAllSegments()
        let voiceTones = VoiceTone.allCases
        for (index, tone) in voiceTones.enumerated() {
            voiceToneSegmentedControl.insertSegment(withTitle: tone.displayName, at: index, animated: false)
        }
        
        // Configure voice type options
        voiceTypeSegmentedControl.removeAllSegments()
        let voiceTypes = VoiceType.allCases
        for (index, voiceType) in voiceTypes.enumerated() {
            voiceTypeSegmentedControl.insertSegment(withTitle: voiceType.displayName, at: index, animated: false)
        }
        
        // Configure theme options
        themeSegmentedControl.removeAllSegments()
        let themes = AppTheme.allCases
        for (index, theme) in themes.enumerated() {
            themeSegmentedControl.insertSegment(withTitle: theme.displayName, at: index, animated: false)
        }
        
        // Style buttons
        styleButtons()
        
        // Add target actions
        voiceToneSegmentedControl.addTarget(self, action: #selector(voiceToneChanged), for: .valueChanged)
        voiceTypeSegmentedControl.addTarget(self, action: #selector(voiceTypeChanged), for: .valueChanged)
        themeSegmentedControl.addTarget(self, action: #selector(themeChanged), for: .valueChanged)
    }
    
    private func styleButtons() {
        // Style voice demo button
        voiceDemoButton.setTitle("🔊 Test Voice", for: .normal)
        voiceDemoButton.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        voiceDemoButton.backgroundColor = UIColor.systemBlue
        voiceDemoButton.setTitleColor(.white, for: .normal)
        voiceDemoButton.layer.cornerRadius = 8
        voiceDemoButton.contentEdgeInsets = UIEdgeInsets(top: 12, left: 20, bottom: 12, right: 20)
        
        // Style save button
        saveButton.setTitle("✓ Save Settings", for: .normal)
        saveButton.titleLabel?.font = UIFont.systemFont(ofSize: 18, weight: .semibold)
        saveButton.backgroundColor = UIColor.systemGreen
        saveButton.setTitleColor(.white, for: .normal)
        saveButton.layer.cornerRadius = 12
        saveButton.contentEdgeInsets = UIEdgeInsets(top: 16, left: 24, bottom: 16, right: 24)
    }
    
    private func loadCurrentSettings() {
        // Load and apply current voice tone setting
        let currentVoiceTone = settingsManager.voiceTone
        if let index = VoiceTone.allCases.firstIndex(of: currentVoiceTone) {
            voiceToneSegmentedControl.selectedSegmentIndex = index
        }
        
        // Load and apply current voice type setting
        let currentVoiceType = settingsManager.selectedVoiceType
        if let index = VoiceType.allCases.firstIndex(of: currentVoiceType) {
            voiceTypeSegmentedControl.selectedSegmentIndex = index
        }
        
        // Load and apply current theme setting
        let currentTheme = settingsManager.theme
        if let index = AppTheme.allCases.firstIndex(of: currentTheme) {
            themeSegmentedControl.selectedSegmentIndex = index
        }
    }
    
    private func setupAccessibility() {
        voiceToneSegmentedControl.accessibilityLabel = "Voice tone selection"
        voiceToneSegmentedControl.accessibilityHint = "Choose the voice tone for speech synthesis"
        
        voiceTypeSegmentedControl.accessibilityLabel = "Voice type selection"
        voiceTypeSegmentedControl.accessibilityHint = "Choose the specific voice for speech synthesis"
        
        themeSegmentedControl.accessibilityLabel = "Theme selection"
        themeSegmentedControl.accessibilityHint = "Choose the app theme and background colors"
        
        voiceDemoButton.accessibilityLabel = "Test voice"
        voiceDemoButton.accessibilityHint = "Play a sample with the currently selected voice and tone"
        
        saveButton.accessibilityLabel = "Save settings"
        saveButton.accessibilityHint = "Apply and save the selected preferences"
    }
    
    // MARK: - Actions
    
    @objc private func voiceToneChanged() {
        let selectedIndex = voiceToneSegmentedControl.selectedSegmentIndex
        if selectedIndex >= 0 && selectedIndex < VoiceTone.allCases.count {
            let selectedTone = VoiceTone.allCases[selectedIndex]
            settingsManager.voiceTone = selectedTone
            
            // Provide haptic feedback
            let impactFeedback = UIImpactFeedbackGenerator(style: .light)
            impactFeedback.impactOccurred()
        }
    }
    
    @objc private func voiceTypeChanged() {
        let selectedIndex = voiceTypeSegmentedControl.selectedSegmentIndex
        if selectedIndex >= 0 && selectedIndex < VoiceType.allCases.count {
            let selectedVoiceType = VoiceType.allCases[selectedIndex]
            settingsManager.selectedVoiceType = selectedVoiceType
            
            // Provide haptic feedback
            let impactFeedback = UIImpactFeedbackGenerator(style: .light)
            impactFeedback.impactOccurred()
        }
    }
    
    @objc private func themeChanged() {
        let selectedIndex = themeSegmentedControl.selectedSegmentIndex
        if selectedIndex >= 0 && selectedIndex < AppTheme.allCases.count {
            let selectedTheme = AppTheme.allCases[selectedIndex]
            settingsManager.theme = selectedTheme
            
            // Apply theme immediately for preview
            applyCurrentTheme()
            
            // Provide haptic feedback
            let impactFeedback = UIImpactFeedbackGenerator(style: .light)
            impactFeedback.impactOccurred()
        }
    }
    
    @IBAction func voiceDemoButtonTapped(_ sender: UIButton) {
        playVoiceDemo()
    }
    
    @IBAction func saveButtonTapped(_ sender: UIButton) {
        saveSettings()
    }
    
    // MARK: - Voice Demo
    
    private func playVoiceDemo() {
        speechSynthesizer.stopSpeaking(at: .immediate)
        
        let selectedVoiceType = settingsManager.selectedVoiceType
        let demoText = "Hello! This is how I sound as \(selectedVoiceType.displayName) with the \(settingsManager.voiceTone.displayName.lowercased()) voice tone. I'm here to support your mental wellness journey with warmth and understanding."
        
        let utterance = AVSpeechUtterance(string: demoText)
        
        // Apply current voice settings
        utterance.voice = selectedVoiceType.getVoice()
        
        let voiceConfig = settingsManager.voiceTone.voiceConfiguration
        utterance.rate = voiceConfig.rate
        utterance.pitchMultiplier = voiceConfig.pitch
        utterance.volume = voiceConfig.volume
        
        speechSynthesizer.speak(utterance)
        
        // Visual feedback
        UIView.animate(withDuration: 0.1, animations: {
            self.voiceDemoButton.transform = CGAffineTransform(scaleX: 0.95, y: 0.95)
        }) { _ in
            UIView.animate(withDuration: 0.1) {
                self.voiceDemoButton.transform = .identity
            }
        }
    }
    
    // MARK: - Theme Management
    
    private func applyCurrentTheme() {
        let theme = settingsManager.theme
        
        // Apply theme colors
        view.backgroundColor = theme.backgroundColor
        navigationController?.navigationBar.backgroundColor = theme.primaryColor
        navigationController?.navigationBar.tintColor = theme.textColor
        
        // Update segmented control appearance
        voiceToneSegmentedControl.backgroundColor = theme.secondaryColor
        voiceToneSegmentedControl.selectedSegmentTintColor = theme.accentColor
        
        voiceTypeSegmentedControl.backgroundColor = theme.secondaryColor
        voiceTypeSegmentedControl.selectedSegmentTintColor = theme.accentColor
        
        themeSegmentedControl.backgroundColor = theme.secondaryColor
        themeSegmentedControl.selectedSegmentTintColor = theme.accentColor
        
        // Update button colors based on theme
        voiceDemoButton.backgroundColor = theme.accentColor
        saveButton.backgroundColor = theme.primaryColor
    }
    
    // MARK: - Settings Persistence
    
    private func saveSettings() {
        settingsManager.saveSettings()
        
        // Show success feedback
        showSaveSuccessAlert()
        
        // Apply theme globally
        applyThemeGlobally()
    }
    
    private func showSaveSuccessAlert() {
        let alert = UIAlertController(
            title: "Settings Saved",
            message: "Your preferences have been successfully saved and will be applied throughout the app.",
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: "OK", style: .default) { [weak self] _ in
            self?.navigationController?.popViewController(animated: true)
        })
        
        present(alert, animated: true)
    }
    
    private func applyThemeGlobally() {
        // Notify other view controllers to update their themes
        NotificationCenter.default.post(name: .themeDidChange, object: nil)
    }
}

// MARK: - Settings Manager

class SettingsManager {
    static let shared = SettingsManager()
    
    private init() {}
    
    // MARK: - Keys
    private enum Keys {
        static let voiceTone = "MindCoach.VoiceTone"
        static let voiceType = "MindCoach.VoiceType"
        static let theme = "MindCoach.Theme"
    }
    
    // MARK: - Properties
    
    var voiceTone: VoiceTone {
        get {
            if let rawValue = UserDefaults.standard.object(forKey: Keys.voiceTone) as? String,
               let tone = VoiceTone(rawValue: rawValue) {
                return tone
            }
            return .calm // Default
        }
        set {
            UserDefaults.standard.set(newValue.rawValue, forKey: Keys.voiceTone)
        }
    }
    
    var selectedVoiceType: VoiceType {
        get {
            if let rawValue = UserDefaults.standard.object(forKey: Keys.voiceType) as? String,
               let voiceType = VoiceType(rawValue: rawValue) {
                return voiceType
            }
            return .melody // Default to female melody voice
        }
        set {
            UserDefaults.standard.set(newValue.rawValue, forKey: Keys.voiceType)
        }
    }
    
    var theme: AppTheme {
        get {
            if let rawValue = UserDefaults.standard.object(forKey: Keys.theme) as? String,
               let appTheme = AppTheme(rawValue: rawValue) {
                return appTheme
            }
            return .light // Default
        }
        set {
            UserDefaults.standard.set(newValue.rawValue, forKey: Keys.theme)
        }
    }
    
    // MARK: - Methods
    
    func saveSettings() {
        UserDefaults.standard.synchronize()
    }
    
    func resetToDefaults() {
        voiceTone = .calm
        selectedVoiceType = .melody
        theme = .light
        saveSettings()
    }
}

// MARK: - Voice Tone Configuration

enum VoiceTone: String, CaseIterable {
    case calm = "calm"
    case warm = "warm"
    case energetic = "energetic"
    case gentle = "gentle"
    case professional = "professional"
    
    var displayName: String {
        switch self {
        case .calm: return "Calm"
        case .warm: return "Warm"
        case .energetic: return "Energetic"
        case .gentle: return "Gentle"
        case .professional: return "Professional"
        }
    }
    
    var voiceConfiguration: VoiceConfiguration {
        switch self {
        case .calm:
            return VoiceConfiguration(rate: 0.45, pitch: 0.8, volume: 0.9)
        case .warm:
            return VoiceConfiguration(rate: 0.5, pitch: 1.0, volume: 0.95)
        case .energetic:
            return VoiceConfiguration(rate: 0.6, pitch: 1.2, volume: 1.0)
        case .gentle:
            return VoiceConfiguration(rate: 0.4, pitch: 0.9, volume: 0.85)
        case .professional:
            return VoiceConfiguration(rate: 0.55, pitch: 1.0, volume: 0.9)
        }
    }
}

struct VoiceConfiguration {
    let rate: Float
    let pitch: Float
    let volume: Float
}

// MARK: - Voice Type Configuration

enum VoiceType: String, CaseIterable {
    case melody = "melody"
    case samantha = "samantha"
    case victoria = "victoria"
    case karen = "karen"
    case allison = "allison"
    
    var displayName: String {
        switch self {
        case .melody: return "Melody (Default)"
        case .samantha: return "Samantha"
        case .victoria: return "Victoria"
        case .karen: return "Karen"
        case .allison: return "Allison"
        }
    }
    
    func getVoice() -> AVSpeechSynthesisVoice? {
        let availableVoices = AVSpeechSynthesisVoice.speechVoices()
        
        switch self {
        case .melody:
            // Try to find the most pleasant female voice
            return availableVoices.first { voice in
                voice.language == "en-US" &&
                voice.gender == .female &&
                (voice.name.contains("Samantha") || voice.name.contains("Victoria") || voice.name.contains("Melody"))
            } ?? availableVoices.first { $0.gender == .female && $0.language == "en-US" }
            
        case .samantha:
            return availableVoices.first { voice in
                voice.language == "en-US" &&
                voice.name.contains("Samantha")
            }
            
        case .victoria:
            return availableVoices.first { voice in
                voice.language == "en-US" &&
                voice.name.contains("Victoria")
            }
            
        case .karen:
            return availableVoices.first { voice in
                voice.language == "en-US" &&
                voice.name.contains("Karen")
            }
            
        case .allison:
            return availableVoices.first { voice in
                voice.language == "en-US" &&
                voice.name.contains("Allison")
            }
        }
    }
}

// MARK: - App Theme Configuration

enum AppTheme: String, CaseIterable {
    case light = "light"
    case dark = "dark"
    case blue = "blue"
    case green = "green"
    case purple = "purple"
    
    var displayName: String {
        switch self {
        case .light: return "Light"
        case .dark: return "Dark"
        case .blue: return "Ocean Blue"
        case .green: return "Nature Green"
        case .purple: return "Lavender"
        }
    }
    
    var backgroundColor: UIColor {
        switch self {
        case .light: return UIColor.systemBackground
        case .dark: return UIColor.systemGray6
        case .blue: return UIColor(red: 0.9, green: 0.95, blue: 1.0, alpha: 1.0)
        case .green: return UIColor(red: 0.95, green: 1.0, blue: 0.9, alpha: 1.0)
        case .purple: return UIColor(red: 0.98, green: 0.95, blue: 1.0, alpha: 1.0)
        }
    }
    
    var primaryColor: UIColor {
        switch self {
        case .light: return UIColor.systemBlue
        case .dark: return UIColor.systemIndigo
        case .blue: return UIColor.systemBlue
        case .green: return UIColor.systemGreen
        case .purple: return UIColor.systemPurple
        }
    }
    
    var secondaryColor: UIColor {
        switch self {
        case .light: return UIColor.secondarySystemBackground
        case .dark: return UIColor.systemGray5
        case .blue: return UIColor(red: 0.85, green: 0.92, blue: 1.0, alpha: 1.0)
        case .green: return UIColor(red: 0.9, green: 0.98, blue: 0.85, alpha: 1.0)
        case .purple: return UIColor(red: 0.95, green: 0.9, blue: 1.0, alpha: 1.0)
        }
    }
    
    var accentColor: UIColor {
        switch self {
        case .light: return UIColor.systemBlue
        case .dark: return UIColor.systemTeal
        case .blue: return UIColor.systemCyan
        case .green: return UIColor.systemMint
        case .purple: return UIColor.systemPurple
        }
    }
    
    var textColor: UIColor {
        switch self {
        case .light: return UIColor.label
        case .dark: return UIColor.white
        case .blue: return UIColor.systemBlue
        case .green: return UIColor.systemGreen
        case .purple: return UIColor.systemPurple
        }
    }
}

// MARK: - Notification Extensions

extension Notification.Name {
    static let themeDidChange = Notification.Name("MindCoach.ThemeDidChange")
    static let voiceToneDidChange = Notification.Name("MindCoach.VoiceToneDidChange")
}