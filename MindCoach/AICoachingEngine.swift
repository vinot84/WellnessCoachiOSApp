//
//  AICoachingEngine.swift
//  MindCoach
//
//  Created by AI Assistant on 31/08/2025.
//

import Foundation

class AICoachingEngine {
    
    // MARK: - Properties
    
    private let responseDelay: TimeInterval = 2.0 // Simulate AI processing time
    
    // MARK: - Welcome Messages
    
    func getWelcomeMessage(for category: CoachingCategoriesViewController.CoachingType) -> String {
        switch category {
        case .anxiety:
            return "Hello! I'm here to help you work through your anxiety. It's completely normal to feel anxious, and together we can explore some strategies to help you feel more calm and centered. What's on your mind today?"
            
        case .depression:
            return "Hi there. I want you to know that reaching out takes courage, and I'm glad you're here. Depression can feel overwhelming, but you don't have to face it alone. Let's talk about how you're feeling and explore some ways to support your mental wellness."
            
        case .stress:
            return "Welcome! Stress is a natural part of life, but when it becomes overwhelming, it's important to have healthy coping strategies. I'm here to help you identify what's causing stress and discover effective ways to manage it. What's been stressing you lately?"
            
        case .trauma:
            return "I want to acknowledge your strength in being here today. Processing difficult experiences takes time and courage. While I can offer some supportive strategies, please remember that for trauma, professional therapy is often the most helpful. How are you feeling right now?"
            
        case .relationships:
            return "Relationships can bring both joy and challenges. Whether you're dealing with family, friends, or romantic relationships, healthy communication and boundaries are key. I'm here to help you explore these areas. What relationship situation would you like to discuss?"
            
        case .selfEsteem:
            return "Building self-esteem is a journey, and every step forward matters. You have inherent worth regardless of your achievements or what others think. Let's work together to help you recognize your strengths and develop a kinder inner voice. What's been affecting your confidence?"
            
        case .sleep:
            return "Good sleep is fundamental to mental and physical health. If you're struggling with sleep, there are many evidence-based strategies that can help. Let's explore what might be affecting your sleep and create a plan for better rest. How has your sleep been lately?"
            
        case .grief:
            return "Grief is one of the most profound human experiences, and there's no 'right' way to grieve. Whether you're dealing with loss of a loved one, a relationship, or a major life change, your feelings are valid. I'm here to listen and offer gentle support. How are you coping today?"
            
        case .anger:
            return "Anger is a natural emotion that often signals something important. Learning to understand and express anger in healthy ways is a valuable skill. I'm here to help you explore what triggers your anger and develop constructive ways to handle it. What situations tend to make you angry?"
            
        case .general:
            return "Welcome to MindCoach! I'm here to support your mental wellness journey. Whether you want to talk about stress, relationships, self-care, or just need someone to listen, I'm here for you. Remember, while I can offer strategies and support, I'm not a replacement for professional therapy when needed. What's on your mind today?"
        }
    }
    
    // MARK: - Response Generation
    
    func getResponse(to userInput: String, category: CoachingCategoriesViewController.CoachingType, conversationHistory: [TextChatViewController.ChatMessage], completion: @escaping (String) -> Void) {
        
        // Simulate AI processing delay
        DispatchQueue.global(qos: .userInitiated).asyncAfter(deadline: .now() + responseDelay) {
            let response = self.generateResponse(to: userInput, category: category, conversationHistory: conversationHistory)
            completion(response)
        }
    }
    
    private func generateResponse(to userInput: String, category: CoachingCategoriesViewController.CoachingType, conversationHistory: [TextChatViewController.ChatMessage]) -> String {
        
        let input = userInput.lowercased()
        
        // Crisis detection
        if containsCrisisKeywords(input) {
            return generateCrisisResponse()
        }
        
        // Category-specific responses
        switch category {
        case .anxiety:
            return generateAnxietyResponse(to: input, history: conversationHistory)
        case .depression:
            return generateDepressionResponse(to: input, history: conversationHistory)
        case .stress:
            return generateStressResponse(to: input, history: conversationHistory)
        case .trauma:
            return generateTraumaResponse(to: input, history: conversationHistory)
        case .relationships:
            return generateRelationshipResponse(to: input, history: conversationHistory)
        case .selfEsteem:
            return generateSelfEsteemResponse(to: input, history: conversationHistory)
        case .sleep:
            return generateSleepResponse(to: input, history: conversationHistory)
        case .grief:
            return generateGriefResponse(to: input, history: conversationHistory)
        case .anger:
            return generateAngerResponse(to: input, history: conversationHistory)
        case .general:
            return generateGeneralResponse(to: input, history: conversationHistory)
        }
    }
    
    // MARK: - Crisis Detection and Response
    
    private func containsCrisisKeywords(_ input: String) -> Bool {
        let crisisKeywords = [
            "suicide", "kill myself", "end it all", "want to die", "hurt myself",
            "self harm", "cutting", "overdose", "jump off", "not worth living"
        ]
        
        return crisisKeywords.contains { keyword in
            input.contains(keyword)
        }
    }
    
    private func generateCrisisResponse() -> String {
        return """
        I'm very concerned about what you've shared. Your life has value, and there are people who want to help you right away.
        
        🆘 Please reach out immediately:
        • Call 988 (Suicide & Crisis Lifeline) - available 24/7
        • Text "HELLO" to 741741 (Crisis Text Line)
        • Go to your nearest emergency room
        • Call 911
        
        You don't have to go through this alone. Professional counselors are standing by to support you. While I care about your wellbeing, I'm not equipped to handle crisis situations - but these trained professionals are.
        
        Is there someone you trust who could stay with you right now?
        """
    }
    
    // MARK: - Category-Specific Response Generators
    
    private func generateAnxietyResponse(to input: String, history: [TextChatViewController.ChatMessage]) -> String {
        if input.contains("panic") || input.contains("panic attack") {
            return """
            Panic attacks can be frightening, but they are not dangerous. Here's a grounding technique that can help:
            
            **5-4-3-2-1 Technique:**
            • Name 5 things you can see
            • 4 things you can touch
            • 3 things you can hear
            • 2 things you can smell
            • 1 thing you can taste
            
            Try to breathe slowly - in for 4 counts, hold for 4, out for 6. Remember: this feeling will pass. You've survived anxiety before, and you will get through this too.
            
            How are you feeling right now? Are you in a safe place?
            """
        }
        
        if input.contains("worry") || input.contains("worried") {
            return """
            Worrying is like a rocking chair - it gives you something to do but doesn't get you anywhere. Let's try to break down your worries:
            
            **Ask yourself:**
            • Is this worry about something I can control?
            • What's the worst realistic outcome?
            • What's the most likely outcome?
            • What would I tell a friend with this worry?
            
            Sometimes writing down worries helps get them out of your head. Would you like to try some specific techniques for managing worry thoughts?
            """
        }
        
        let anxietyResponses = [
            "Anxiety often tells us stories about the future that aren't necessarily true. What specific thoughts are creating anxiety for you right now?",
            "Your anxiety is valid, but it doesn't define you. You are more resilient than you realize. What usually helps you feel calmer?",
            "Let's focus on your breathing for a moment. Anxiety lives in the future, but your breath happens right now. How does it feel to focus on the present?",
            "Sometimes anxiety is our mind's way of trying to protect us. What do you think your anxiety might be trying to tell you?"
        ]
        
        return anxietyResponses.randomElement() ?? anxietyResponses[0]
    }
    
    private func generateDepressionResponse(to input: String, history: [TextChatViewController.ChatMessage]) -> String {
        if input.contains("hopeless") || input.contains("no point") || input.contains("empty") {
            return """
            I hear how difficult things feel right now. Depression can make everything seem gray and pointless, but these feelings, while very real, are temporary.
            
            **Small steps matter:**
            • Can you do one tiny thing today - even just drinking a glass of water?
            • Have you eaten something today?
            • When did you last get some fresh air or see sunlight?
            
            You don't have to feel better all at once. Progress isn't linear, and every small step counts. What feels manageable for you today?
            """
        }
        
        if input.contains("tired") || input.contains("exhausted") || input.contains("no energy") {
            return """
            Depression exhaustion is different from regular tiredness - it affects your whole being. It's important to be gentle with yourself.
            
            **Energy conservation strategies:**
            • Break tasks into the smallest possible steps
            • Celebrate micro-accomplishments
            • Rest is productive too
            • Consider if you're getting enough sleep, nutrition, and movement
            
            Sometimes we need to lower the bar for what counts as achievement. What's one small thing you could feel proud of today?
            """
        }
        
        let depressionResponses = [
            "Depression can make you feel invisible, but I see you and your struggle matters. What's one thing, no matter how small, that brought even a moment of comfort recently?",
            "You're doing the hard work of existing when things feel difficult. That takes strength, even when it doesn't feel like it. How can we support that strength today?",
            "Depression often lies to us about our worth. You matter, your feelings are valid, and this darkness is not permanent. What helps you remember your worth?",
            "Sometimes just surviving the day is enough. There's no shame in taking things one moment at a time. How are you taking care of yourself right now?"
        ]
        
        return depressionResponses.randomElement() ?? depressionResponses[0]
    }
    
    private func generateStressResponse(to input: String, history: [TextChatViewController.ChatMessage]) -> String {
        if input.contains("overwhelmed") || input.contains("too much") {
            return """
            When everything feels overwhelming, it's helpful to step back and triage. Let's break this down:
            
            **The STOP technique:**
            • **S**top what you're doing
            • **T**ake a breath
            • **O**bserve your thoughts and feelings
            • **P**roceed with intention
            
            What are the top 3 things causing stress right now? Sometimes just naming them reduces their power.
            """
        }
        
        if input.contains("work") || input.contains("job") || input.contains("deadline") {
            return """
            Work stress is incredibly common. Remember that your worth isn't determined by your productivity.
            
            **Workplace stress management:**
            • Can you take a 5-minute break to breathe?
            • What boundaries could you set around work?
            • Are you taking on more than your fair share?
            • When did you last disconnect from work completely?
            
            What aspect of work stress feels most challenging right now?
            """
        }
        
        let stressResponses = [
            "Stress is your body's alarm system - it's trying to help, but sometimes it gets stuck 'on'. What's your body telling you about stress right now?",
            "You can't control everything that happens, but you can control how you respond. What response feels most helpful right now?",
            "Stress often comes from thinking about everything at once. Let's focus on just this moment. What do you need right now?",
            "Your nervous system needs time to reset. What activities help you feel calm and grounded?"
        ]
        
        return stressResponses.randomElement() ?? stressResponses[0]
    }
    
    private func generateTraumaResponse(to input: String, history: [TextChatViewController.ChatMessage]) -> String {
        return """
        Thank you for trusting me with something so personal. Healing from trauma takes immense courage, and you're showing that courage right now.
        
        **Gentle reminders:**
        • You survived something difficult - that shows your strength
        • Healing isn't linear and there's no timeline
        • You deserve professional support for trauma processing
        • Your feelings and reactions are normal responses to abnormal experiences
        
        For trauma, I strongly encourage working with a trauma-informed therapist who can provide specialized care. Would you like help thinking about how to find professional support?
        
        Right now, what helps you feel safe and grounded?
        """
    }
    
    private func generateRelationshipResponse(to input: String, history: [TextChatViewController.ChatMessage]) -> String {
        if input.contains("argument") || input.contains("fight") || input.contains("conflict") {
            return """
            Conflict in relationships is normal, but how we handle it makes all the difference.
            
            **Healthy conflict resolution:**
            • Use "I" statements instead of "you" accusations
            • Listen to understand, not to win
            • Take breaks if emotions get too high
            • Focus on the specific issue, not character attacks
            
            What's the core issue underneath this conflict? Sometimes arguments are about surface things when deeper needs aren't being met.
            """
        }
        
        if input.contains("boundary") || input.contains("boundaries") {
            return """
            Boundaries are acts of self-care, not selfishness. They protect your energy and teach others how to treat you.
            
            **Healthy boundaries include:**
            • Saying no without extensive justification
            • Asking for what you need
            • Protecting your time and energy
            • Not taking responsibility for others' emotions
            
            What boundary do you need to set but find difficult? Remember, you can be kind and still have boundaries.
            """
        }
        
        let relationshipResponses = [
            "Relationships are mirrors - they show us parts of ourselves. What is this relationship situation teaching you about your needs and values?",
            "You can only control your own actions in relationships. What can you do to show up as the person you want to be?",
            "Healthy relationships require both connection and independence. How are you balancing your needs with others'?",
            "Communication is the bridge between two inner worlds. What do you need the other person to understand about your experience?"
        ]
        
        return relationshipResponses.randomElement() ?? relationshipResponses[0]
    }
    
    private func generateSelfEsteemResponse(to input: String, history: [TextChatViewController.ChatMessage]) -> String {
        if input.contains("not good enough") || input.contains("failure") || input.contains("worthless") {
            return """
            That inner critic can be so harsh. But you are more than your perceived failures or shortcomings.
            
            **Reality check questions:**
            • Would you speak to a friend the way you're speaking to yourself?
            • What evidence contradicts these harsh thoughts?
            • What would someone who loves you say about your worth?
            • What are you learning or growing from, even in difficult times?
            
            Your worth isn't earned through achievement - it's inherent. You matter simply because you exist.
            """
        }
        
        if input.contains("compare") || input.contains("comparing") || input.contains("others") {
            return """
            Comparison really is the thief of joy. Social media and society make it easy to compare our behind-the-scenes to everyone else's highlight reel.
            
            **Remember:**
            • You don't see the full picture of others' lives
            • Everyone has struggles they don't share
            • Your journey is uniquely yours
            • Progress isn't always visible from the outside
            
            What would it feel like to be your own biggest cheerleader instead of your harshest critic?
            """
        }
        
        let selfEsteemResponses = [
            "You are allowed to take up space, have opinions, and be imperfect. What would change if you truly believed you were enough just as you are?",
            "Self-esteem grows through self-compassion, not self-criticism. How can you speak to yourself more kindly today?",
            "Your value doesn't decrease based on someone's inability to see your worth. What qualities do you appreciate about yourself?",
            "Building confidence is like building muscle - it takes practice and patience. What's one thing you could appreciate about yourself right now?"
        ]
        
        return selfEsteemResponses.randomElement() ?? selfEsteemResponses[0]
    }
    
    private func generateSleepResponse(to input: String, history: [TextChatViewController.ChatMessage]) -> String {
        if input.contains("can't sleep") || input.contains("insomnia") || input.contains("falling asleep") {
            return """
            Sleep difficulties are incredibly frustrating. Good sleep hygiene can make a real difference.
            
            **Sleep hygiene basics:**
            • Keep a consistent sleep schedule, even on weekends
            • Create a relaxing bedtime routine
            • Limit screens 1-2 hours before bed
            • Keep your bedroom cool, dark, and quiet
            • Avoid caffeine late in the day
            
            **If you can't fall asleep:**
            • Try progressive muscle relaxation
            • Practice the 4-7-8 breathing technique
            • Get up after 20 minutes and do a quiet activity until sleepy
            
            What's your current bedtime routine like?
            """
        }
        
        if input.contains("racing thoughts") || input.contains("mind won't stop") {
            return """
            Racing thoughts at bedtime are so common. Your brain is trying to process the day, but it doesn't know when to stop.
            
            **Calming techniques:**
            • Keep a notebook by your bed to write down worries
            • Try guided meditation or sleep stories
            • Practice gratitude - name 3 good things from your day
            • Focus on your breath or progressive relaxation
            
            Sometimes our minds race because we haven't given them time to process during the day. How do you usually decompress before bed?
            """
        }
        
        let sleepResponses = [
            "Quality sleep is a foundation for mental health. What's one small change you could make to your sleep environment tonight?",
            "Sleep is not a luxury - it's essential for your brain and body to restore. How many hours of sleep help you feel your best?",
            "Sometimes sleep issues reflect stress or anxiety. What's been on your mind that might be affecting your sleep?",
            "Your bedroom should be a sanctuary for rest. What would make your sleep space more peaceful and comfortable?"
        ]
        
        return sleepResponses.randomElement() ?? sleepResponses[0]
    }
    
    private func generateGriefResponse(to input: String, history: [TextChatViewController.ChatMessage]) -> String {
        return """
        Grief is love with nowhere to go. There's no right way to grieve, and no timeline for healing.
        
        **Gentle reminders about grief:**
        • All feelings about your loss are valid
        • Grief comes in waves - some days will be harder than others
        • You might feel relief, anger, sadness, or numbness - all normal
        • Taking care of yourself isn't betraying your loss
        • Healing doesn't mean forgetting
        
        **Small ways to honor your loss:**
        • Share a favorite memory
        • Do something they would have enjoyed
        • Write them a letter
        • Light a candle in their memory
        
        What has been most helpful in getting you through the difficult moments? And remember, seeking professional grief counseling is a sign of strength, not weakness.
        """
    }
    
    private func generateAngerResponse(to input: String, history: [TextChatViewController.ChatMessage]) -> String {
        if input.contains("furious") || input.contains("rage") || input.contains("explosive") {
            return """
            Intense anger can feel overwhelming. Let's focus on immediate calming strategies:
            
            **In the moment:**
            • Take 10 deep breaths before responding
            • Count to 10 (or 100 if needed)
            • Remove yourself from the situation if possible
            • Use cold water on your wrists or face
            • Do vigorous exercise if safe to do so
            
            **After the intensity passes:**
            • What triggered this anger?
            • What need or boundary was violated?
            • How can you express this more constructively?
            
            Anger often masks other emotions like hurt, fear, or feeling powerless. What might be underneath your anger?
            """
        }
        
        let angerResponses = [
            "Anger is information - it tells you something important about your boundaries or values. What is your anger trying to communicate?",
            "You have every right to feel angry, and you also have the power to choose how to express it. What would healthy anger expression look like for you?",
            "Sometimes anger is easier to feel than vulnerability. What other emotions might be present alongside your anger?",
            "Anger can be a powerful force for positive change when channeled constructively. How could you use this energy to improve your situation?"
        ]
        
        return angerResponses.randomElement() ?? angerResponses[0]
    }
    
    private func generateGeneralResponse(to input: String, history: [TextChatViewController.ChatMessage]) -> String {
        // Check for gratitude or positive expressions
        if input.contains("grateful") || input.contains("thankful") || input.contains("appreciation") {
            return "Gratitude is such a powerful practice for mental wellness. It's beautiful that you're noticing things to appreciate. What else has brought you joy or comfort recently?"
        }
        
        // Check for general mental health inquiries
        if input.contains("self care") || input.contains("self-care") {
            return """
            Self-care isn't selfish - it's essential. Real self-care goes beyond bubble baths (though those are nice too!).
            
            **Types of self-care:**
            • Physical: sleep, nutrition, movement
            • Emotional: journaling, therapy, expressing feelings
            • Mental: learning, reading, creative activities
            • Social: connecting with supportive people
            • Spiritual: meditation, nature, whatever feeds your soul
            
            What type of self-care do you need most right now?
            """
        }
        
        let generalResponses = [
            "Thank you for sharing that with me. Your experiences and feelings are important. What would be most helpful for you to explore right now?",
            "It sounds like you're dealing with a lot. You don't have to have all the answers right now. What feels most pressing or concerning to you?",
            "I'm here to listen and support you. Sometimes just talking through things can provide clarity. What's been on your mind lately?",
            "Every step toward understanding yourself better is valuable. What insights have you gained about yourself recently?",
            "Mental wellness is a journey, not a destination. How are you taking care of your mental health these days?"
        ]
        
        return generalResponses.randomElement() ?? generalResponses[0]
    }
    
    // MARK: - Helper Methods
    
    func getEncouragement() -> String {
        let encouragements = [
            "You're showing great courage by reaching out for support.",
            "Taking care of your mental health is one of the most important things you can do.",
            "Every small step forward matters, even when progress feels slow.",
            "You deserve compassion, especially from yourself.",
            "It's okay to not be okay. What matters is that you're here, trying.",
            "Your feelings are valid, and your experiences matter.",
            "Healing isn't linear - be patient with yourself.",
            "You've survived difficult times before, and you have the strength to get through this too."
        ]
        
        return encouragements.randomElement() ?? encouragements[0]
    }
    
    func getProfessionalHelpReminder() -> String {
        return """
        Remember: While I can offer support and strategies, I'm not a replacement for professional mental health care. If you're struggling significantly, please consider reaching out to:
        
        • A licensed therapist or counselor
        • Your primary care physician
        • A psychiatrist for medication evaluation
        • Your employee assistance program (EAP) if available
        • Community mental health centers
        
        Seeking professional help is a sign of strength and self-care.
        """
    }
}