# RRFormFiller

A voice-driven form-filling iOS package that uses speech recognition and LLM processing to automatically map user responses to form questions.

## Features

- 🎤 **Voice Recognition**: Convert speech to text using iOS Speech Recognition
- 🤖 **Smart Mapping**: Use LLM to map responses to the correct questions
- 📱 **SwiftUI Ready**: Built with SwiftUI and Combine for modern iOS development
- 🔄 **State Management**: Comprehensive state management with error recovery
- 🎯 **Delegate Pattern**: Clean callback system for UI integration
- 📦 **Package Ready**: Easy to integrate into any iOS project

## Requirements

- iOS 18.0+
- Swift 6.0+
- Xcode 16.0+

## Installation

### Swift Package Manager

Add the following to your `Package.swift` file:

```swift
dependencies: [
    .package(url: "https://github.com/yourusername/RRFormFiller.git", from: "1.0.0")
]
```

Or add it through Xcode:
1. File → Add Package Dependencies
2. Enter the repository URL
3. Select the version and add to your target

## Quick Start

### 1. Basic Setup

```swift
import RRFormFiller

class MyViewController: UIViewController, FormFillerDelegate {
    private let formFiller = RRFormFiller.createManager()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        formFiller.delegate = self
        
        // Create questions
        let questions = [
            Question(questionText: "What is your name?", keyword: "Name"),
            Question(questionText: "How old are you?", keyword: "Age"),
            Question(questionText: "What city do you live in?", keyword: "City")
        ]
        
        // Start session
        formFiller.startSession(with: questions)
    }
}
```

### 2. SwiftUI Integration

```swift
import SwiftUI
import RRFormFiller

struct FormFillingView: View {
    @StateObject private var formFiller = RRFormFiller.createManager()
    
    var body: some View {
        VStack {
            // Display unanswered questions
            if let session = formFiller.currentSession {
                ForEach(session.unansweredQuestions) { question in
                    Text(question.keyword)
                        .padding()
                        .background(Color.blue.opacity(0.1))
                        .cornerRadius(8)
                }
            }
            
            // Voice control buttons
            Button(formFiller.isListening ? "Stop" : "Start") {
                if formFiller.isListening {
                    formFiller.stopListening()
                } else {
                    formFiller.startListening()
                }
            }
        }
        .onAppear {
            let questions = RRFormFiller.createSampleQuestions()
            formFiller.startSession(with: questions)
        }
    }
}
```

### 3. Delegate Implementation

```swift
extension MyViewController: FormFillerDelegate {
    func formFiller(_ formFiller: FormFillerManager, didAnswerQuestion question: Question) {
        print("✅ Answered: \(question.keyword) = \(question.answer ?? "")")
        // Update your UI here
    }
    
    func formFiller(_ formFiller: FormFillerManager, didCompleteSession session: FormSession) {
        print("🎉 Session completed!")
        // Show summary or navigate to next screen
    }
    
    func formFillerDidStartListening(_ formFiller: FormFillerManager) {
        print("🎤 Started listening...")
        // Update UI to show listening state
    }
    
    func formFillerDidStopListening(_ formFiller: FormFillerManager) {
        print("🔇 Stopped listening")
        // Update UI to show stopped state
    }
    
    func formFiller(_ formFiller: FormFillerManager, didEncounterError error: FormFillerError) {
        print("❌ Error: \(error.localizedDescription)")
        // Show error to user
    }
    
    func formFiller(_ formFiller: FormFillerManager, didRecognizeSpeech text: String) {
        print("🗣️ Recognized: \(text)")
        // Show recognized text to user
    }
}
```

## API Reference

### Core Types

#### `Question`
Represents a single form question.

```swift
public struct Question: Identifiable, Codable, Equatable {
    public let id: UUID
    public let questionText: String
    public let keyword: String
    public var answer: String?
    
    public var isAnswered: Bool
}
```

#### `FormSession`
Represents a complete form filling session.

```swift
public struct FormSession: Codable {
    public let id: UUID
    public let questions: [Question]
    public let createdAt: Date
    public var completedAt: Date?
    
    public var unansweredQuestions: [Question]
    public var answeredQuestions: [Question]
    public var completionPercentage: Double
    public var isComplete: Bool
}
```

#### `FormFillerManager`
Main coordinator class for form filling operations.

```swift
@MainActor
public class FormFillerManager: ObservableObject {
    @Published public private(set) var currentSession: FormSession?
    @Published public private(set) var isListening: Bool
    @Published public private(set) var recognizedText: String
    @Published public private(set) var lastError: FormFillerError?
    @Published public private(set) var stateManager: FormFillerStateManager
    
    public weak var delegate: FormFillerDelegate?
    
    // Methods
    public func startSession(with questions: [Question])
    public func endSession()
    public func startListening()
    public func stopListening()
    public func answerQuestion(_ questionId: UUID, with answer: String)
    public func retry()
    public func reset()
}
```

### Error Handling

#### `FormFillerError`
Comprehensive error types with recovery suggestions.

```swift
public enum FormFillerError: Error, LocalizedError {
    case speechRecognitionNotAvailable
    case speechRecognitionDenied
    case audioSessionError
    case llmProcessingError(String)
    case questionMappingFailed
    case sessionNotFound
    
    public var userFriendlyMessage: String
    public var isRecoverable: Bool
    public var recoveryActions: [String]
}
```

### State Management

#### `FormFillerState`
Represents the current state of the form filler.

```swift
public enum FormFillerState: Equatable {
    case idle
    case listening
    case processing
    case error(FormFillerError)
    case completed
}
```

## Advanced Usage

### Custom Question Creation

```swift
let customQuestions = [
    Question(
        questionText: "What is your full name?",
        keyword: "Name"
    ),
    Question(
        questionText: "What is your date of birth?",
        keyword: "DOB"
    ),
    Question(
        questionText: "What is your phone number?",
        keyword: "Phone"
    )
]

formFiller.startSession(with: customQuestions)
```

### Error Recovery

```swift
// Check if error is recoverable
if let error = formFiller.lastError, error.isRecoverable {
    // Show recovery options to user
    for action in error.recoveryActions {
        print("Suggested action: \(action)")
    }
    
    // Attempt retry
    formFiller.retry()
}
```

### State Monitoring

```swift
// Monitor state changes
formFiller.stateManager.$currentState
    .sink { state in
        switch state {
        case .listening:
            // Update UI for listening state
        case .processing:
            // Show processing indicator
        case .error(let error):
            // Handle error state
        case .completed:
            // Handle completion
        case .idle:
            // Handle idle state
        }
    }
    .store(in: &cancellables)
```

## Permissions

The package requires the following permissions:

### Speech Recognition
Add to your `Info.plist`:

```xml
<key>NSSpeechRecognitionUsageDescription</key>
<string>This app uses speech recognition to fill forms automatically.</string>
```

### Microphone Access
Add to your `Info.plist`:

```xml
<key>NSMicrophoneUsageDescription</key>
<string>This app needs microphone access to listen to your voice for form filling.</string>
```

## Best Practices

### 1. Question Design
- Use clear, descriptive keywords
- Keep question text concise but complete
- Use keywords that are likely to appear in user responses

### 2. Error Handling
- Always implement the delegate methods
- Provide user-friendly error messages
- Offer recovery options for recoverable errors

### 3. UI/UX
- Show clear visual feedback for listening state
- Display recognized text to users
- Provide manual input options as fallback

### 4. Performance
- Limit the number of questions per session
- Use appropriate keywords for better LLM matching
- Handle network connectivity for LLM processing

## Troubleshooting

### Common Issues

1. **Speech Recognition Not Available**
   - Check device compatibility
   - Verify permissions are granted
   - Ensure internet connectivity

2. **Question Mapping Fails**
   - Use more specific keywords
   - Include keywords in user responses
   - Check LLM service availability

3. **Audio Session Errors**
   - Check microphone permissions
   - Ensure no other app is using the microphone
   - Restart the app if needed

### Debug Mode

Enable debug logging by setting the delegate and monitoring console output:

```swift
formFiller.delegate = self // Implement FormFillerDelegate
```

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests if applicable
5. Submit a pull request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For support and questions:
- Create an issue on GitHub
- Check the documentation
- Review the example app

## Changelog

### Version 1.0.0
- Initial release
- Core form filling functionality
- Speech recognition integration
- LLM-based question mapping
- Comprehensive error handling
- State management system
- SwiftUI demo app
