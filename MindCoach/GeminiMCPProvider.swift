//
//  GeminiMCPProvider.swift
//  MindCoach
//
//  Created by AI Assistant on 02/09/2025.
//

import Foundation

// MARK: - MCP (Model Context Protocol) Implementation for Gemini

protocol MCPProvider {
    func sendMessage(_ message: String, context: MCPContext, completion: @escaping (MCPResponse) -> Void)
    func configure(with config: MCPConfiguration)
}

struct MCPContext {
    let category: String
    let conversationHistory: [MCPMessage]
    let systemPrompt: String
}

struct MCPMessage {
    let role: MCPRole
    let content: String
    let timestamp: Date
}

enum MCPRole {
    case user
    case assistant
    case system
}

struct MCPResponse {
    let content: String
    let metadata: MCPMetadata
    let error: MCPError?
}

struct MCPMetadata {
    let model: String
    let tokensUsed: Int
    let processingTime: TimeInterval
}

struct MCPError: Error {
    let code: String
    let message: String
}

struct MCPConfiguration {
    let apiKey: String
    let model: String
    let baseURL: String
    let maxTokens: Int
    let temperature: Float
}

// MARK: - Gemini MCP Provider Implementation

class GeminiMCPProvider: MCPProvider {
    
    private var configuration: MCPConfiguration
    private let urlSession: URLSession
    
    init() {
        self.configuration = MCPConfiguration(
            apiKey: "AIzaSyBK6X_XX_REPLACE_WITH_YOUR_ACTUAL_GEMINI_API_KEY",
            model: "gemini-1.5-flash",
            baseURL: "https://generativelanguage.googleapis.com/v1beta/models",
            maxTokens: 250,
            temperature: 0.7
        )
        self.urlSession = URLSession.shared
    }
    
    func configure(with config: MCPConfiguration) {
        self.configuration = config
    }
    
    func sendMessage(_ message: String, context: MCPContext, completion: @escaping (MCPResponse) -> Void) {
        let startTime = Date()
        
        // Build the request
        guard let request = buildGeminiRequest(message: message, context: context) else {
            let error = MCPError(code: "INVALID_REQUEST", message: "Failed to build request")
            let response = MCPResponse(
                content: "",
                metadata: MCPMetadata(model: configuration.model, tokensUsed: 0, processingTime: 0),
                error: error
            )
            completion(response)
            return
        }
        
        // For development/demo - check if using placeholder API key
        if configuration.apiKey.contains("REPLACE") || configuration.apiKey.contains("YOUR_") {
            // Simulate MCP response for development
            simulateMCPResponse(message: message, context: context, startTime: startTime, completion: completion)
            return
        }
        
        // Make actual API call
        urlSession.dataTask(with: request) { [weak self] data, response, error in
            let processingTime = Date().timeIntervalSince(startTime)
            
            if let error = error {
                let mcpError = MCPError(code: "NETWORK_ERROR", message: error.localizedDescription)
                let mcpResponse = MCPResponse(
                    content: "",
                    metadata: MCPMetadata(model: self?.configuration.model ?? "", tokensUsed: 0, processingTime: processingTime),
                    error: mcpError
                )
                completion(mcpResponse)
                return
            }
            
            guard let data = data else {
                let mcpError = MCPError(code: "NO_DATA", message: "No data received")
                let mcpResponse = MCPResponse(
                    content: "",
                    metadata: MCPMetadata(model: self?.configuration.model ?? "", tokensUsed: 0, processingTime: processingTime),
                    error: mcpError
                )
                completion(mcpResponse)
                return
            }
            
            self?.parseGeminiResponse(data: data, processingTime: processingTime, completion: completion)
        }.resume()
    }
    
    private func buildGeminiRequest(message: String, context: MCPContext) -> URLRequest? {
        let urlString = "\(configuration.baseURL)/\(configuration.model):generateContent?key=\(configuration.apiKey)"
        guard let url = URL(string: urlString) else { return nil }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        // Build enhanced prompt with context
        let enhancedPrompt = buildEnhancedPrompt(message: message, context: context)
        
        let requestBody: [String: Any] = [
            "contents": [
                [
                    "parts": [
                        [
                            "text": enhancedPrompt
                        ]
                    ]
                ]
            ],
            "generationConfig": [
                "temperature": configuration.temperature,
                "topK": 40,
                "topP": 0.95,
                "maxOutputTokens": configuration.maxTokens
            ]
        ]
        
        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
        } catch {
            return nil
        }
        
        return request
    }
    
    private func buildEnhancedPrompt(message: String, context: MCPContext) -> String {
        var prompt = context.systemPrompt
        
        // Add conversation history context
        if !context.conversationHistory.isEmpty {
            prompt += "\n\nConversation History:\n"
            for historyMessage in context.conversationHistory.suffix(5) { // Last 5 messages for context
                let role = historyMessage.role == .user ? "User" : "Assistant"
                prompt += "\(role): \(historyMessage.content)\n"
            }
        }
        
        prompt += "\n\nCurrent User Message: \(message)\n\n"
        prompt += "Please respond as a compassionate, experienced mental wellness coach specializing in \(context.category). "
        prompt += "Keep your response conversational, under 150 words, and focus on validation, gentle guidance, or helpful techniques. "
        prompt += "Respond with warmth and understanding as a caring therapist would."
        
        return prompt
    }
    
    private func parseGeminiResponse(data: Data, processingTime: TimeInterval, completion: @escaping (MCPResponse) -> Void) {
        do {
            if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
               let candidates = json["candidates"] as? [[String: Any]],
               let firstCandidate = candidates.first,
               let content = firstCandidate["content"] as? [String: Any],
               let parts = content["parts"] as? [[String: Any]],
               let firstPart = parts.first,
               let text = firstPart["text"] as? String {
                
                // Extract usage metadata if available
                let tokensUsed = (json["usageMetadata"] as? [String: Any])?["totalTokenCount"] as? Int ?? 0
                
                let metadata = MCPMetadata(
                    model: configuration.model,
                    tokensUsed: tokensUsed,
                    processingTime: processingTime
                )
                
                let response = MCPResponse(
                    content: text.trimmingCharacters(in: .whitespacesAndNewlines),
                    metadata: metadata,
                    error: nil
                )
                
                completion(response)
            } else {
                let error = MCPError(code: "PARSE_ERROR", message: "Failed to parse API response")
                let response = MCPResponse(
                    content: "",
                    metadata: MCPMetadata(model: configuration.model, tokensUsed: 0, processingTime: processingTime),
                    error: error
                )
                completion(response)
            }
        } catch {
            let mcpError = MCPError(code: "JSON_ERROR", message: error.localizedDescription)
            let response = MCPResponse(
                content: "",
                metadata: MCPMetadata(model: configuration.model, tokensUsed: 0, processingTime: processingTime),
                error: mcpError
            )
            completion(response)
        }
    }
    
    private func simulateMCPResponse(message: String, context: MCPContext, startTime: Date, completion: @escaping (MCPResponse) -> Void) {
        // Simulate processing delay
        DispatchQueue.global().asyncAfter(deadline: .now() + Double.random(in: 1.0...2.5)) {
            let processingTime = Date().timeIntervalSince(startTime)
            
            // Generate contextual response
            let responseContent = self.generateContextualResponse(for: message, context: context)
            
            let metadata = MCPMetadata(
                model: "\(self.configuration.model)-simulated",
                tokensUsed: Int.random(in: 50...150),
                processingTime: processingTime
            )
            
            let response = MCPResponse(
                content: responseContent,
                metadata: metadata,
                error: nil
            )
            
            completion(response)
        }
    }
    
    private func generateContextualResponse(for message: String, context: MCPContext) -> String {
        let messageLower = message.lowercased()
        let categoryContext = context.category
        
        // Therapeutic response templates with MCP-style context awareness
        if messageLower.contains("anxious") || messageLower.contains("worried") {
            return "I can hear the anxiety in what you're sharing about '\(message)'. When we're working with \(categoryContext), it's important to remember that anxiety is your mind's way of trying to protect you. What would it feel like to take three slow breaths right now and notice what's here with you in this moment?"
        }
        
        if messageLower.contains("sad") || messageLower.contains("depressed") {
            return "Thank you for trusting me with these feelings about '\(message)'. Sadness can feel so heavy, and I want you to know that what you're experiencing matters. In our work with \(categoryContext), I've learned that sometimes the most healing thing we can do is simply acknowledge what's true for us. What would it look like to be very gentle with yourself right now?"
        }
        
        if messageLower.contains("angry") || messageLower.contains("frustrated") {
            return "I can sense the intensity of what you're feeling around '\(message)'. Anger often carries important information about our values and boundaries. As we explore \(categoryContext) together, I'm curious about what this anger might be trying to protect or communicate. What feels most important for you to understand about this feeling?"
        }
        
        // Default contextual response
        return "I'm really present with what you've shared about '\(message)'. In our work together around \(categoryContext), I want you to know that your experience is valid and important. What feels most alive or significant for you as you reflect on this? I'm here to walk alongside you in whatever way feels most supportive."
    }
}

// MARK: - Direct iOS Gemini Provider

class DirectGeminiProvider {
    
    private let apiKey: String
    private let baseURL: String
    private let urlSession: URLSession
    
    init(apiKey: String = "AIzaSyBK6X_XX_REPLACE_WITH_YOUR_ACTUAL_GEMINI_API_KEY") {
        self.apiKey = apiKey
        self.baseURL = "https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent"
        
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 30
        config.timeoutIntervalForResource = 60
        self.urlSession = URLSession(configuration: config)
    }
    
    func generateContent(
        prompt: String,
        systemContext: String? = nil,
        maxTokens: Int = 250,
        temperature: Float = 0.7,
        completion: @escaping (Result<String, Error>) -> Void
    ) {
        
        // For demo purposes when no real API key
        if apiKey.contains("REPLACE") || apiKey.contains("YOUR_") {
            simulateDirectResponse(prompt: prompt, systemContext: systemContext, completion: completion)
            return
        }
        
        guard let url = URL(string: "\(baseURL)?key=\(apiKey)") else {
            completion(.failure(GeminiError.invalidURL))
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        // Build full prompt with system context
        var fullPrompt = ""
        if let systemContext = systemContext {
            fullPrompt = systemContext + "\n\nUser: " + prompt + "\n\nAssistant:"
        } else {
            fullPrompt = prompt
        }
        
        let requestBody: [String: Any] = [
            "contents": [
                [
                    "parts": [
                        [
                            "text": fullPrompt
                        ]
                    ]
                ]
            ],
            "generationConfig": [
                "temperature": temperature,
                "topK": 40,
                "topP": 0.95,
                "maxOutputTokens": maxTokens,
                "stopSequences": []
            ],
            "safetySettings": [
                [
                    "category": "HARM_CATEGORY_HARASSMENT",
                    "threshold": "BLOCK_MEDIUM_AND_ABOVE"
                ],
                [
                    "category": "HARM_CATEGORY_HATE_SPEECH", 
                    "threshold": "BLOCK_MEDIUM_AND_ABOVE"
                ]
            ]
        ]
        
        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
        } catch {
            completion(.failure(error))
            return
        }
        
        urlSession.dataTask(with: request) { data, response, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            
            guard let data = data else {
                completion(.failure(GeminiError.noData))
                return
            }
            
            do {
                if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any] {
                    if let errorInfo = json["error"] as? [String: Any],
                       let message = errorInfo["message"] as? String {
                        completion(.failure(GeminiError.apiError(message)))
                        return
                    }
                    
                    if let candidates = json["candidates"] as? [[String: Any]],
                       let firstCandidate = candidates.first,
                       let content = firstCandidate["content"] as? [String: Any],
                       let parts = content["parts"] as? [[String: Any]],
                       let firstPart = parts.first,
                       let text = firstPart["text"] as? String {
                        completion(.success(text.trimmingCharacters(in: .whitespacesAndNewlines)))
                    } else {
                        completion(.failure(GeminiError.parseError))
                    }
                }
            } catch {
                completion(.failure(error))
            }
        }.resume()
    }
    
    private func simulateDirectResponse(prompt: String, systemContext: String?, completion: @escaping (Result<String, Error>) -> Void) {
        DispatchQueue.global().asyncAfter(deadline: .now() + Double.random(in: 1.0...2.0)) {
            let response = "I understand you're asking about '\(prompt)'. As an AI mental wellness coach, I'm here to provide supportive, evidence-based guidance. Your wellbeing matters, and I'm committed to helping you explore this topic with compassion and care. What specific aspect would you like to focus on together?"
            completion(.success(response))
        }
    }
}

enum GeminiError: Error, LocalizedError {
    case invalidURL
    case noData
    case parseError
    case apiError(String)
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid API URL"
        case .noData:
            return "No data received from API"
        case .parseError:
            return "Failed to parse API response"
        case .apiError(let message):
            return "API Error: \(message)"
        }
    }
}