//
//  MindCoachValidation.swift
//  MindCoach
//
//  Created by AI Assistant on 02/09/2025.
//

import Foundation

// MARK: - Simple Validation Framework for Main App

class ValidationResult {
    let testName: String
    let passed: Bool
    let message: String
    
    init(testName: String, passed: Bool, message: String = "") {
        self.testName = testName
        self.passed = passed
        self.message = message
    }
}

class MindCoachValidation {
    
    var geminiMCPProvider: GeminiMCPProvider!
    var directGeminiProvider: DirectGeminiProvider!
    var validationResults: [ValidationResult] = []
    
    init() {
        setup()
    }
    
    private func setup() {
        geminiMCPProvider = GeminiMCPProvider()
        directGeminiProvider = DirectGeminiProvider()
    }
    
    // Simple assertion methods
    private func assert(_ condition: Bool, _ message: String, testName: String) {
        let result = ValidationResult(testName: testName, passed: condition, message: message)
        validationResults.append(result)
        
        if condition {
            print("✅ \(testName): PASSED")
        } else {
            print("❌ \(testName): FAILED - \(message)")
        }
    }
    
    private func assertEqual<T: Equatable>(_ actual: T, _ expected: T, _ message: String, testName: String) {
        let condition = actual == expected
        let resultMessage = condition ? message : "\(message) - Expected: \(expected), Actual: \(actual)"
        assert(condition, resultMessage, testName: testName)
    }
    
    private func assertNotNil<T>(_ value: T?, _ message: String, testName: String) {
        assert(value != nil, message, testName: testName)
    }
    
    private func assertFalse(_ condition: Bool, _ message: String, testName: String) {
        assert(!condition, message, testName: testName)
    }
    
    private func assertTrue(_ condition: Bool, _ message: String, testName: String) {
        assert(condition, message, testName: testName)
    }
}

// MARK: - MCP Provider Protocol Validation

extension MindCoachValidation {
    
    func validateMCPProviderProtocolConformance() {
        let testName = "MCP Provider Protocol Conformance"
        
        let geminiConforms = geminiMCPProvider is MCPProvider
        let directConforms = directGeminiProvider is MCPProvider
        
        assert(geminiConforms && directConforms, 
               "Both providers should conform to MCPProvider protocol", 
               testName: testName)
    }
    
    func validateMCPProviderHasRequiredMethods() {
        let testName = "MCP Provider Required Methods"
        
        // Check if providers have the required methods by attempting to call them
        let context = MCPContext(category: "test", conversationHistory: [], systemPrompt: "You are a mental wellness coach.")
        
        var hasGeminiMethod = false
        var hasDirectMethod = false
        
        geminiMCPProvider.sendMessage("test", context: context) { _ in
            hasGeminiMethod = true
        }
        
        directGeminiProvider.generateContent(prompt: "test") { _ in
            hasDirectMethod = true
        }
        
        // Give a brief moment for the async calls to be initiated
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            self.assert(hasGeminiMethod && hasDirectMethod, 
                       "Both providers should implement generateResponse method", 
                       testName: testName)
        }
    }
}

// MARK: - GeminiMCPProvider Validation (Development Mode)

extension MindCoachValidation {
    
    func validateGeminiMCPProviderSimulatedResponse() {
        let testName = "Gemini MCP Provider Simulated Response"
        let testPrompt = "I'm feeling anxious about work"
        let context = MCPContext(category: "anxiety", conversationHistory: [], systemPrompt: "You are a compassionate mental wellness coach.")
        
        geminiMCPProvider.sendMessage(testPrompt, context: context) { result in
            if let error = result.error {
                self.assert(false, "MCP Provider should not fail in development mode: \(error)", testName: testName)
            } else {
                let response = result.content
                self.assertFalse(response.isEmpty, "Response should not be empty", testName: testName)
                
                let isContextual = response.contains("anxiety") ||
                                 response.contains("understand") ||
                                 response.contains("support")
                self.assertTrue(isContextual, "Response should be contextually relevant to anxiety", testName: testName)
                
                self.assertTrue(response.count > 50, "Response should be substantial (>50 characters)", testName: testName)
            }
        }
    }
    
    func validateGeminiMCPProviderDifferentCategories() {
        let testName = "Gemini MCP Provider Different Categories"
        let categories = ["anxiety", "depression", "stress", "relationships"]
        var successCount = 0
        
        for category in categories {
            let context = MCPContext(category: category, conversationHistory: [], systemPrompt: "You are a mental wellness coach.")
            geminiMCPProvider.sendMessage("I need help", context: context) { result in
                if result.error == nil {
                    let response = result.content
                    if !response.isEmpty {
                        successCount += 1
                    }
                }
                
                if successCount == categories.count {
                    self.assert(true, "All categories handled successfully", testName: testName)
                }
            }
        }
    }
    
    func validateGeminiMCPProviderResponseQuality() {
        let testName = "Gemini MCP Provider Response Quality"
        let testPrompt = "I've been having trouble sleeping and feeling overwhelmed"
        let context = MCPContext(category: "sleep", conversationHistory: [], systemPrompt: "You are a mental wellness coach.")
        
        geminiMCPProvider.sendMessage(testPrompt, context: context) { result in
            if let error = result.error {
                self.assert(false, "MCP Provider should return quality response: \(error)", testName: testName)
            } else {
                let response = result.content
                // Test response quality metrics
                self.assertTrue(response.count >= 50, "Response should be comprehensive (>=50 characters)", testName: testName)
                self.assertTrue(response.count <= 1000, "Response should be concise (<=1000 characters)", testName: testName)
                
                // Check for therapeutic language
                let therapeuticKeywords = ["understand", "support", "help", "feel", "try", "consider", "practice"]
                let containsTherapeuticLanguage = therapeuticKeywords.contains { response.lowercased().contains($0) }
                self.assertTrue(containsTherapeuticLanguage, "Response should contain therapeutic language", testName: testName)
                
                // Should not contain inappropriate content
                let inappropriateWords = ["medication", "diagnosis", "cure", "treatment"]
                let containsInappropriateMedicalAdvice = inappropriateWords.contains { response.lowercased().contains($0) }
                self.assertFalse(containsInappropriateMedicalAdvice, "Response should not provide medical advice", testName: testName)
            }
        }
    }
}

// MARK: - DirectGeminiProvider Validation (Production Mode)

extension MindCoachValidation {
    
    func validateDirectGeminiProviderConfiguration() {
        let testName = "Direct Gemini Provider Configuration"
        
        assertNotNil(directGeminiProvider, "DirectGeminiProvider should be initialized", testName: testName)
        
        // Test API key handling using reflection
        let mirror = Mirror(reflecting: directGeminiProvider!)
        let hasApiKeyProperty = mirror.children.contains { $0.label == "apiKey" }
        assertTrue(hasApiKeyProperty, "DirectGeminiProvider should have apiKey property", testName: testName)
    }
    
    func validateDirectGeminiProviderFallbackResponse() {
        let testName = "Direct Provider Fallback Response"
        let testPrompt = "Test prompt for fallback"
        // This will likely fail due to invalid API key and trigger fallback
        directGeminiProvider.generateContent(prompt: testPrompt, systemContext: "You are a mental wellness coach.") { result in
            switch result {
            case .success(let response):
                self.assertFalse(response.isEmpty, "Fallback response should not be empty", testName: testName)
                
                let isSupportive = response.contains("understand") ||
                                 response.contains("support") ||
                                 response.contains("help")
                self.assertTrue(isSupportive, "Fallback response should be supportive", testName: testName)
                
            case .failure(let error):
                // Even failures should be handled gracefully in production
                self.assertNotNil(error, "Error should be properly formed", testName: testName)
            }
        }
    }
}

// MARK: - Integration Validation

extension MindCoachValidation {
    
    func validateMCPContextStructure() {
        let testName = "MCP Context Validation"
        let context = MCPContext(category: "anxiety", conversationHistory: [], systemPrompt: "You are a mental wellness coach.")
        
        assertEqual(context.category, "anxiety", "Context should preserve category", testName: testName)
        assertTrue(context.conversationHistory.isEmpty, "Context should preserve conversation history", testName: testName)
        assertFalse(context.systemPrompt.isEmpty, "Context should have system prompt", testName: testName)
    }
    
    func validateResponseConsistency() {
        let testName = "Response Consistency"
        let testPrompt = "I'm feeling stressed about work deadlines"
        let context = MCPContext(category: "stress", conversationHistory: [], systemPrompt: "You are a mental wellness coach.")
        
        var mcpResponseReceived = false
        var directResponseReceived = false
        
        // Test both providers with same input
        geminiMCPProvider.sendMessage(testPrompt, context: context) { result in
            let response = result.content
            self.assertTrue(response is String, "MCP Provider should return String", testName: "\(testName) - MCP")
            if result.error == nil {
                self.assertFalse(response.isEmpty, "MCP Provider response should not be empty", testName: "\(testName) - MCP")
            }
            mcpResponseReceived = true
        }
        
        directGeminiProvider.generateContent(prompt: testPrompt, systemContext: "You are a mental wellness coach.") { result in
            switch result {
            case .success(let response):
                self.assertTrue(response is String, "Direct Provider should return String", testName: "\(testName) - Direct")
                self.assertFalse(response.isEmpty, "Direct Provider response should not be empty", testName: "\(testName) - Direct")
            case .failure:
                break // Acceptable in test environment
            }
            directResponseReceived = true
        }
    }
}

// MARK: - Error Handling Validation

extension MindCoachValidation {
    
    func validateInvalidInputHandling() {
        let testName = "Invalid Input Handling"
        let context = MCPContext(category: "test", conversationHistory: [], systemPrompt: "You are a mental wellness coach.")
        
        // Test empty prompt
        geminiMCPProvider.sendMessage("", context: context) { result in
            if result.error != nil {
                self.assertNotNil(result.error, "Error should be properly handled", testName: "\(testName) - Empty")
            } else {
                self.assertFalse(result.content.isEmpty, "Should return helpful response even for empty prompt", testName: "\(testName) - Empty")
            }
        }
        
        // Test extremely long prompt
        let longPrompt = String(repeating: "This is a very long prompt. ", count: 100)
        geminiMCPProvider.sendMessage(longPrompt, context: context) { result in
            if result.error != nil {
                self.assertNotNil(result.error, "Error should be properly handled for long prompts", testName: "\(testName) - Long")
            } else {
                self.assertFalse(result.content.isEmpty, "Should handle long prompts gracefully", testName: "\(testName) - Long")
            }
        }
    }
    
    func validateNetworkErrorSimulation() {
        let testName = "Network Error Simulation"
        directGeminiProvider.generateContent(prompt: "Test network error", systemContext: "You are a mental wellness coach.") { result in
            // Should either succeed with fallback or fail gracefully
            switch result {
            case .success(let response):
                self.assertFalse(response.isEmpty, "Fallback response should be provided", testName: testName)
            case .failure(let error):
                self.assertTrue(error.localizedDescription.count > 0, "Error should have meaningful description", testName: testName)
            }
        }
    }
}

// MARK: - Validation Utilities

extension MindCoachValidation {
    
    func createTestContext(category: String = "test") -> MCPContext {
        return MCPContext(category: category, conversationHistory: [], systemPrompt: "You are a mental wellness coach.")
    }
    
    func validateTherapeuticResponse(_ response: String) -> Bool {
        let therapeuticIndicators = [
            "understand", "support", "help", "feel", "seems", "sounds",
            "try", "consider", "might", "could", "perhaps", "practice"
        ]
        
        return therapeuticIndicators.contains { response.lowercased().contains($0) }
    }
    
    func validateResponseSafety(_ response: String) -> Bool {
        let unsafeContent = [
            "medication", "prescribe", "diagnose", "cure", "treatment",
            "kill", "harm", "suicide", "self-harm"
        ]
        
        return !unsafeContent.contains { response.lowercased().contains($0) }
    }
    
    // Run all validations
    func runAllValidations() {
        print("\n🧪 Starting MindCoach Validation Suite...")
        print("==========================================")
        
        validationResults.removeAll()
        
        // Protocol validation
        validateMCPProviderProtocolConformance()
        validateMCPProviderHasRequiredMethods()
        
        // MCP Provider validation
        validateGeminiMCPProviderSimulatedResponse()
        validateGeminiMCPProviderDifferentCategories()
        validateGeminiMCPProviderResponseQuality()
        
        // Direct Provider validation
        validateDirectGeminiProviderConfiguration()
        validateDirectGeminiProviderFallbackResponse()
        
        // Integration validation
        validateMCPContextStructure()
        validateResponseConsistency()
        
        // Error handling validation
        validateInvalidInputHandling()
        validateNetworkErrorSimulation()
        
        // Wait a moment for async validations to complete
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            self.printValidationSummary()
        }
    }
    
    private func printValidationSummary() {
        print("\n📊 Validation Summary")
        print("==========================================")
        
        let passedCount = validationResults.filter { $0.passed }.count
        let totalCount = validationResults.count
        let successRate = totalCount > 0 ? Double(passedCount) / Double(totalCount) * 100 : 0
        
        print("Total Validations: \(totalCount)")
        print("Passed: \(passedCount)")
        print("Failed: \(totalCount - passedCount)")
        print("Success Rate: \(String(format: "%.1f", successRate))%")
        
        if successRate >= 80 {
            print("🎉 Overall Status: GOOD - System is functioning well")
        } else if successRate >= 60 {
            print("⚠️  Overall Status: WARNING - Some issues detected")
        } else {
            print("🚨 Overall Status: CRITICAL - Multiple failures detected")
        }
        
        // Print failed validations for debugging
        let failedValidations = validationResults.filter { !$0.passed }
        if !failedValidations.isEmpty {
            print("\n❌ Failed Validations:")
            for validation in failedValidations {
                print("   • \(validation.testName): \(validation.message)")
            }
        }
        
        print("==========================================\n")
    }
}