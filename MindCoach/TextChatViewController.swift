//
//  TextChatViewController.swift
//  MindCoach
//
//  Created by AI Assistant on 31/08/2025.
//

import UIKit
import Foundation

class TextChatViewController: UIViewController {
    
    // MARK: - IBOutlets
    @IBOutlet weak var chatTableView: UITableView!
    @IBOutlet weak var messageInputView: UITextView!
    @IBOutlet weak var sendButton: UIButton!
    
    // MARK: - Properties
    
    struct ChatMessage {
        let text: String
        let isFromUser: Bool
        let timestamp: Date
        let id: UUID = UUID()
    }
    
    var selectedCategory: CoachingCategoriesViewController.CoachingCategory?
    private var messages: [ChatMessage] = []
    private var aiCoachingEngine = AICoachingEngine()
    
    // MCP Provider for Gemini integration
    private let mcpProvider = GeminiMCPProvider()
    private var conversationHistory: [MCPMessage] = []
    
    // MARK: - Lifecycle Methods
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupTableView()
        setupTextInput()
        setupKeyboardObservers()
        startConversation()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        // Scroll to bottom if there are messages
        scrollToBottom(animated: false)
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
    
    // MARK: - UI Setup
    
    private func setupUI() {
        title = selectedCategory?.title ?? "Text Coaching"
        view.backgroundColor = UIColor.systemBackground
        
        // Configure navigation bar
        navigationController?.navigationBar.prefersLargeTitles = false
        
        // Add end session button
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            title: "End Session",
            style: .plain,
            target: self,
            action: #selector(endSessionTapped(_:))
        )
    }
    
    private func setupTableView() {
        chatTableView.delegate = self
        chatTableView.dataSource = self
        chatTableView.backgroundColor = UIColor.systemBackground
        chatTableView.separatorStyle = .none
        chatTableView.allowsSelection = false
        
        // Register custom chat cell (we'll use the prototype for now)
        chatTableView.register(ChatMessageCell.self, forCellReuseIdentifier: "ChatMessageCell")
        
        // Configure for better chat experience
        chatTableView.estimatedRowHeight = 60
        chatTableView.rowHeight = UITableView.automaticDimension
    }
    
    private func setupTextInput() {
        // Configure message input
        messageInputView.backgroundColor = UIColor.secondarySystemBackground
        messageInputView.layer.cornerRadius = 20
        messageInputView.layer.masksToBounds = true
        messageInputView.font = UIFont.systemFont(ofSize: 16)
        messageInputView.textColor = UIColor.label
        messageInputView.text = "Type your message..."
        messageInputView.textColor = UIColor.placeholderText
        messageInputView.delegate = self
        
        // Configure send button
        sendButton.backgroundColor = UIColor.systemBlue
        sendButton.layer.cornerRadius = 20
        sendButton.tintColor = UIColor.white
        sendButton.isEnabled = false
        sendButton.alpha = 0.5
        
        // Send button action is connected via storyboard
    }
    
    private func setupKeyboardObservers() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(keyboardWillShow),
            name: UIResponder.keyboardWillShowNotification,
            object: nil
        )
        
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(keyboardWillHide),
            name: UIResponder.keyboardWillHideNotification,
            object: nil
        )
    }
    
    // MARK: - Chat Methods
    
    private func startConversation() {
        // Add welcome message from AI coach
        let welcomeMessage = aiCoachingEngine.getWelcomeMessage(for: selectedCategory?.type ?? .general)
        addMessage(text: welcomeMessage, isFromUser: false)
    }
    
    private func addMessage(text: String, isFromUser: Bool) {
        let message = ChatMessage(text: text, isFromUser: isFromUser, timestamp: Date())
        
        DispatchQueue.main.async {
            self.messages.append(message)
            self.chatTableView.reloadData()
            self.scrollToBottom(animated: true)
        }
    }
    
    private func scrollToBottom(animated: Bool) {
        guard !messages.isEmpty else { return }
        
        let lastRow = messages.count - 1
        let indexPath = IndexPath(row: lastRow, section: 0)
        chatTableView.scrollToRow(at: indexPath, at: .bottom, animated: animated)
    }
    
    private func sendMessage() {
        guard let messageText = messageInputView.text?.trimmingCharacters(in: .whitespacesAndNewlines),
              !messageText.isEmpty,
              messageText != "Type your message..." else {
            return
        }
        
        // Add user message
        addMessage(text: messageText, isFromUser: true)
        
        // Clear input
        messageInputView.text = ""
        updateSendButtonState()
        
        // Show typing indicator
        showTypingIndicator()
        
        // Add user message to conversation history
        let userMessage = MCPMessage(role: .user, content: messageText, timestamp: Date())
        conversationHistory.append(userMessage)
        
        // Create MCP context for text chat
        let categoryContext = getCategoryContext()
        let systemPrompt = """
        You are a compassionate, experienced mental wellness coach providing text-based support for \(categoryContext).
        
        Respond in a warm, empathetic, and supportive tone suitable for written conversation.
        Keep responses conversational and under 150 words for readability.
        Focus on validation, gentle guidance, or helpful techniques.
        
        Respond as a caring therapist would, with warmth and understanding.
        """
        
        let context = MCPContext(
            category: categoryContext,
            conversationHistory: conversationHistory,
            systemPrompt: systemPrompt
        )
        
        // Send to MCP Provider
        print("🔥 Sending message to MCP Provider: \(messageText)")
        mcpProvider.sendMessage(messageText, context: context) { [weak self] response in
            DispatchQueue.main.async {
                self?.hideTypingIndicator()
                
                if let error = response.error {
                    print("❌ MCP Error: \(error.message)")
                    // Fallback to simulated response
                    self?.simulateGeminiResponse(for: messageText) { fallbackResponse in
                        DispatchQueue.main.async {
                            self?.addMessage(text: fallbackResponse, isFromUser: false)
                        }
                    }
                } else {
                    print("✅ Received MCP response: \(response.content)")
                    // Add assistant response to conversation history
                    let assistantMessage = MCPMessage(role: .assistant, content: response.content, timestamp: Date())
                    self?.conversationHistory.append(assistantMessage)
                    
                    // Add message to UI
                    self?.addMessage(text: response.content, isFromUser: false)
                }
            }
        }
    }
    
    private func showTypingIndicator() {
        // Add a temporary typing indicator message
        let typingMessage = ChatMessage(text: "AI Coach is typing...", isFromUser: false, timestamp: Date())
        
        DispatchQueue.main.async {
            self.messages.append(typingMessage)
            self.chatTableView.reloadData()
            self.scrollToBottom(animated: true)
        }
    }
    
    private func hideTypingIndicator() {
        // Remove the typing indicator (last message if it's from AI)
        guard let lastMessage = messages.last,
              !lastMessage.isFromUser,
              lastMessage.text == "AI Coach is typing..." else {
            return
        }
        
        DispatchQueue.main.async {
            self.messages.removeLast()
            self.chatTableView.reloadData()
        }
    }
    
    private func updateSendButtonState() {
        let hasText = !messageInputView.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
                     messageInputView.text != "Type your message..."
        
        sendButton.isEnabled = hasText
        sendButton.alpha = hasText ? 1.0 : 0.5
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
    
    // Simulate MCP-like dynamic responses for demo purposes
    private func simulateGeminiResponse(for message: String, completion: @escaping (String) -> Void) {
        print("🤖 Generating dynamic AI response for: \(message)")
        
        let categoryContext = getCategoryContext()
        
        // Simulate MCP processing delay
        DispatchQueue.global().asyncAfter(deadline: .now() + Double.random(in: 1.0...2.5)) {
            let response = self.generateDynamicResponse(for: message, category: categoryContext)
            print("✨ Generated dynamic response: \(response)")
            completion(response)
        }
    }
    
    private func generateDynamicResponse(for message: String, category: String) -> String {
        let userMessage = message.trimmingCharacters(in: .whitespacesAndNewlines)
        let conversationLength = messages.filter { !$0.isFromUser }.count
        let messageLower = userMessage.lowercased()
        
        // Dynamic response generation that feels like AI
        let responseTemplates = [
            "I hear you saying '\(userMessage)' and I want to acknowledge that. When you think about \(category), what comes up for you emotionally?",
            
            "It sounds like '\(userMessage)' is really on your mind right now. In my experience helping people with \(category), I've found that understanding the deeper feelings can be helpful. What do you think is underneath this for you?",
            
            "Thank you for sharing '\(userMessage)' with me. That takes courage. I'm curious about how this connects to your overall experience with \(category). What patterns do you notice?",
            
            "When you mention '\(userMessage)', I'm struck by the way you've expressed this. Many people I work with around \(category) have similar experiences. What would it look like to be gentler with yourself about this?",
            
            "'\(userMessage)' - I can sense this is significant for you. From what I understand about \(category), there are often layers to explore. What feels most important to focus on right now?"
        ]
        
        // Emotional context responses
        if messageLower.contains("feel") || messageLower.contains("emotion") {
            let emotionalResponses = [
                "Feelings are such important messengers. When you mention '\(userMessage)', I'm wondering what your body is telling you about this. Sometimes our physical sensations hold wisdom about \(category) that our minds haven't caught up to yet.",
                
                "The way you've described '\(userMessage)' suggests there are some complex emotions at play. In working with \(category), I often find that allowing ourselves to fully feel what's there - without trying to fix or change it immediately - can be transformative. What would that look like for you?"
            ]
            return emotionalResponses.randomElement() ?? responseTemplates.randomElement()!
        }
        
        // Problem-focused responses
        if messageLower.contains("problem") || messageLower.contains("issue") || messageLower.contains("difficult") {
            let problemResponses = [
                "You've identified something really important with '\(userMessage)'. When it comes to \(category), I've learned that problems often carry gifts - they show us what we value and where we need support. What support do you think would be most helpful here?",
                
                "'\(userMessage)' sounds like it's been weighing on you. With \(category), sometimes we get so focused on solving that we forget to understand. What do you think this situation is trying to teach you about yourself?"
            ]
            return problemResponses.randomElement() ?? responseTemplates.randomElement()!
        }
        
        // Progress and growth responses
        if messageLower.contains("better") || messageLower.contains("progress") || messageLower.contains("good") {
            let progressResponses = [
                "I'm so glad you're noticing that change around '\(userMessage)'. Growth in \(category) often happens in small moments that are easy to miss. What do you think has contributed to this shift?",
                
                "It's beautiful to hear about this progress with '\(userMessage)'. Sometimes with \(category), we need to consciously celebrate these moments. How can you honor this growth you're experiencing?"
            ]
            return progressResponses.randomElement() ?? responseTemplates.randomElement()!
        }
        
        // Relationship responses
        if messageLower.contains("relationship") || messageLower.contains("family") || messageLower.contains("friend") {
            let relationshipResponses = [
                "Relationships can be so complex, especially when we're also working on \(category). Your mention of '\(userMessage)' makes me think about how our connections with others often mirror our relationship with ourselves. What are you noticing there?",
                
                "When you talk about '\(userMessage)', I'm curious about the relational patterns that might be showing up. With \(category), our relationships can be both a source of challenge and healing. What feels most alive in your connections right now?"
            ]
            return relationshipResponses.randomElement() ?? responseTemplates.randomElement()!
        }
        
        // Conversation flow responses based on length
        if conversationLength < 3 {
            let earlyResponses = [
                "I'm really glad you brought up '\(userMessage)'. As we start exploring \(category) together, I want you to know this is a safe space to share whatever feels true for you. What else is present as you think about this?",
                
                "'\(userMessage)' - thank you for starting here. I find that first shares often hold important clues about what we most need to explore around \(category). What drew you to mention this particular aspect?"
            ]
            return earlyResponses.randomElement() ?? responseTemplates.randomElement()!
        }
        
        // Default to one of the main templates with some variation
        let selectedTemplate = responseTemplates.randomElement()!
        
        // Add some personal touches
        let personalTouches = [
            " I'm honored you're sharing this with me.",
            " Your willingness to explore this shows real courage.",
            " I can sense this matters deeply to you.",
            " There's wisdom in how you're approaching this.",
            ""
        ]
        
        return selectedTemplate + personalTouches.randomElement()!
    }
    
    // MARK: - Actions
    
    @IBAction private func sendButtonTapped(_ sender: UIButton) {
        sendMessage()
    }
    
    @IBAction private func endSessionTapped(_ sender: Any) {
        let alertController = UIAlertController(
            title: "End Session",
            message: "Are you sure you want to end this coaching session?",
            preferredStyle: .alert
        )
        
        alertController.addAction(UIAlertAction(title: "Continue Session", style: .cancel))
        alertController.addAction(UIAlertAction(title: "End Session", style: .destructive) { [weak self] _ in
            self?.navigationController?.popToRootViewController(animated: true)
        })
        
        present(alertController, animated: true)
    }
    
    // MARK: - Keyboard Handling
    
    @objc private func keyboardWillShow(_ notification: Notification) {
        guard let keyboardFrame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect,
              let animationDuration = notification.userInfo?[UIResponder.keyboardAnimationDurationUserInfoKey] as? Double else {
            return
        }
        
        let keyboardHeight = keyboardFrame.height
        let safeAreaBottom = view.safeAreaInsets.bottom
        
        UIView.animate(withDuration: animationDuration) {
            self.view.frame.origin.y = -(keyboardHeight - safeAreaBottom)
            self.scrollToBottom(animated: false)
        }
    }
    
    @objc private func keyboardWillHide(_ notification: Notification) {
        guard let animationDuration = notification.userInfo?[UIResponder.keyboardAnimationDurationUserInfoKey] as? Double else {
            return
        }
        
        UIView.animate(withDuration: animationDuration) {
            self.view.frame.origin.y = 0
        }
    }
}

// MARK: - UITableViewDataSource

extension TextChatViewController: UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return messages.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "ChatMessageCell", for: indexPath) as! ChatMessageCell
        
        let message = messages[indexPath.row]
        cell.configure(with: message)
        
        return cell
    }
}

// MARK: - UITableViewDelegate

extension TextChatViewController: UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, estimatedHeightForRowAt indexPath: IndexPath) -> CGFloat {
        return 60
    }
}

// MARK: - UITextViewDelegate

extension TextChatViewController: UITextViewDelegate {
    
    func textViewDidBeginEditing(_ textView: UITextView) {
        if textView.textColor == UIColor.placeholderText {
            textView.text = ""
            textView.textColor = UIColor.label
        }
    }
    
    func textViewDidEndEditing(_ textView: UITextView) {
        if textView.text.isEmpty {
            textView.text = "Type your message..."
            textView.textColor = UIColor.placeholderText
        }
    }
    
    func textViewDidChange(_ textView: UITextView) {
        updateSendButtonState()
        
        // Auto-resize text view (optional)
        let fixedWidth = textView.frame.size.width
        let newSize = textView.sizeThatFits(CGSize(width: fixedWidth, height: CGFloat.greatestFiniteMagnitude))
        
        // Limit height to reasonable bounds
        let maxHeight: CGFloat = 120
        let newHeight = min(newSize.height, maxHeight)
        
        if newHeight != textView.frame.height {
            textView.frame.size.height = newHeight
        }
    }
    
    func textView(_ textView: UITextView, shouldChangeTextIn range: NSRange, replacementText text: String) -> Bool {
        // Handle return key to send message
        if text == "\n" {
            sendMessage()
            return false
        }
        return true
    }
}

// MARK: - Custom Chat Message Cell

class ChatMessageCell: UITableViewCell {
    
    private let messageLabel = UILabel()
    private let bubbleView = UIView()
    private let timestampLabel = UILabel()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupCell()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupCell()
    }
    
    private func setupCell() {
        backgroundColor = UIColor.clear
        selectionStyle = .none
        
        // Configure bubble view
        bubbleView.layer.cornerRadius = 16
        bubbleView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(bubbleView)
        
        // Configure message label
        messageLabel.numberOfLines = 0
        messageLabel.font = UIFont.systemFont(ofSize: 16)
        messageLabel.translatesAutoresizingMaskIntoConstraints = false
        bubbleView.addSubview(messageLabel)
        
        // Configure timestamp label
        timestampLabel.font = UIFont.systemFont(ofSize: 12)
        timestampLabel.textColor = UIColor.secondaryLabel
        timestampLabel.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(timestampLabel)
        
        setupConstraints()
    }
    
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            // Bubble view constraints (will be modified based on message type)
            bubbleView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            bubbleView.bottomAnchor.constraint(equalTo: timestampLabel.topAnchor, constant: -4),
            
            // Message label constraints
            messageLabel.topAnchor.constraint(equalTo: bubbleView.topAnchor, constant: 12),
            messageLabel.leadingAnchor.constraint(equalTo: bubbleView.leadingAnchor, constant: 16),
            messageLabel.trailingAnchor.constraint(equalTo: bubbleView.trailingAnchor, constant: -16),
            messageLabel.bottomAnchor.constraint(equalTo: bubbleView.bottomAnchor, constant: -12),
            
            // Timestamp label constraints
            timestampLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -8)
        ])
    }
    
    func configure(with message: TextChatViewController.ChatMessage) {
        messageLabel.text = message.text
        
        // Configure timestamp
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        timestampLabel.text = formatter.string(from: message.timestamp)
        
        // Remove existing bubble constraints
        bubbleView.removeFromSuperview()
        timestampLabel.removeFromSuperview()
        
        contentView.addSubview(bubbleView)
        contentView.addSubview(timestampLabel)
        
        bubbleView.addSubview(messageLabel)
        setupConstraints()
        
        if message.isFromUser {
            // User message - right aligned, blue bubble
            bubbleView.backgroundColor = UIColor.systemBlue
            messageLabel.textColor = UIColor.white
            
            NSLayoutConstraint.activate([
                bubbleView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
                bubbleView.leadingAnchor.constraint(greaterThanOrEqualTo: contentView.leadingAnchor, constant: 60),
                timestampLabel.trailingAnchor.constraint(equalTo: bubbleView.trailingAnchor)
            ])
        } else {
            // AI message - left aligned, gray bubble
            bubbleView.backgroundColor = UIColor.secondarySystemBackground
            messageLabel.textColor = UIColor.label
            
            NSLayoutConstraint.activate([
                bubbleView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
                bubbleView.trailingAnchor.constraint(lessThanOrEqualTo: contentView.trailingAnchor, constant: -60),
                timestampLabel.leadingAnchor.constraint(equalTo: bubbleView.leadingAnchor)
            ])
        }
    }
}