# RRFormFiller

A powerful iOS Swift Package that enables intelligent form filling using voice input and AI-powered text processing. RRFormFiller leverages iOS 26's built-in Language Model APIs to extract structured answers from natural speech, making form completion faster and more intuitive.

## Features

- 🎤 **Voice-to-Form**: Convert speech directly into form answers
- 🤖 **AI-Powered Extraction**: Uses iOS 26's Language Model APIs for intelligent answer extraction
- 📱 **SwiftUI Integration**: Built with SwiftUI in mind for seamless UI integration
- 🔄 **Real-time Processing**: Stream answers as you speak
- 📊 **Session Management**: Track form completion progress and state
- 🎯 **Flexible Question Types**: Support for various question formats and answer notes
- ⚡ **Performance Optimized**: Efficient processing with minimal battery impact

<img width="458" height="1001" alt="Screenshot 2025-09-29 at 11 04 44 AM" src="https://github.com/user-attachments/assets/adcdf0c8-4910-48a3-9f5a-5712bdbf9b18" /><img width="603" height="1311" alt="Screenshot 2025-09-29 at 11 03 32 AM" src="https://github.com/user-attachments/assets/9f808456-4f1b-4afe-a8c8-ecb101a5e7ee" /><img width="603" height="1311" alt="Screenshot 2025-09-29 at 11 03 49 AM" src="https://github.com/user-attachments/assets/57cc8ede-17ab-470c-9f0c-3fb06d4af828" />

## Requirements

- iOS 15.0+
- Xcode 15.0+
- Swift 5.9+
- **Note**: Full AI features require iOS 26.0+ for Language Model APIs

## Installation

### Swift Package Manager

Add RRFormFiller to your Xcode project using Swift Package Manager:

1. In Xcode, go to **File** → **Add Package Dependencies**
2. Enter the repository URL:
   ```
   https://github.com/rsekar1094/RRFormFiller
   ```
3. Select the version you want to use
4. Click **Add Package**

### Manual Installation

1. Clone the repository:
   ```bash
   git clone https://github.com/rsekar1094/RRFormFiller
   ```
2. Drag the `RRFormFiller` folder into your Xcode project
3. Make sure to add it to your target

## Quick Start

### Basic Usage

```swift
import SwiftUI
import RRFormFiller

struct ContentView: View {
    @StateObject private var formFiller = RRFormFiller.createManager()
    
    var body: some View {
        VStack {
            // Your form UI here
            Button("Start Listening") {
                formFiller.startListening()
            }
            .disabled(formFiller.isListening)
            
            Button("Stop Listening") {
                formFiller.stopListening()
            }
            .disabled(!formFiller.isListening)
        }
        .onAppear {
            // Start a form session with your questions
            let questions = RRFormFiller.createSampleQuestions()
            formFiller.startSession(with: questions)
        }
    }
}
```

### Creating Custom Questions

```swift
let customQuestions = [
    Question(
        questionText: "What is your full name?",
        keyword: "Name"
    ),
    Question(
        questionText: "What is your email address?",
        keyword: "Email",
        answerNote: "Extract only the email address, no additional text"
    ),
    Question(
        questionText: "What city do you live in?",
        keyword: "City",
        answerNote: "Take city as input and perform reverse geocoding to get latitude, longitude. Format: city, lat - lng"
    )
]

formFiller.startSession(with: customQuestions)
```

## Core Components

### FormFillerManager

The main coordinator class that manages form sessions and voice processing.

```swift
@MainActor
public class FormFillerManager: ObservableObject {
    @Published public private(set) var currentSession: FormSession?
    @Published public private(set) var recognizedText = ""
    @Published public private(set) var lastError: FormFillerError?
    @Published public private(set) var currentState: FormFillerState = .idle
    
    // Key methods
    func startSession(with questions: [Question])
    func startListening()
    func stopListening()
    func endSession()
    func reset()
}
```

### Question Model

Represents a single form question with metadata.

```swift
public struct Question: Identifiable, Codable, Equatable, Sendable {
    public let id: UUID
    public let questionText: String
    public let keyword: String
    public var answer: String?
    public let answerNote: String?
    
    public var isAnswered: Bool
}
```

### FormSession

Tracks the state of a form filling session.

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

## Advanced Usage

### State Management

Monitor form filling state and respond to changes:

```swift
struct FormView: View {
    @StateObject private var formFiller = RRFormFiller.createManager()
    
    var body: some View {
        VStack {
            // Form UI
            
            // State indicator
            Text(formFiller.currentState.description)
                .foregroundColor(stateColor)
        }
        .onReceive(formFiller.$currentState) { state in
            switch state {
            case .completed:
                // Handle form completion
                showSummary()
            case .error(let error):
                // Handle errors
                showError(error)
            default:
                break
            }
        }
    }
    
    private var stateColor: Color {
        switch formFiller.currentState {
        case .idle: return .gray
        case .listening: return .green
        case .processing: return .blue
        case .error: return .red
        case .completed: return .green
        }
    }
}
```

### Manual Answer Mapping

For testing or manual input scenarios:

```swift
let answerData: [String: String?] = [
    question1.id.uuidString: "John Doe",
    question2.id.uuidString: "john@example.com"
]

formFiller.mapAnswers(answerData: answerData)
```

### Session Progress Tracking

```swift
struct ProgressView: View {
    @ObservedObject var formFiller: FormFillerManager
    
    var body: some View {
        VStack {
            ProgressView(
                value: formFiller.currentSession?.completionPercentage ?? 0.0
            )
            
            Text("\(formFiller.currentSession?.answeredQuestions.count ?? 0) of \(formFiller.currentSession?.questions.count ?? 0) questions answered")
        }
    }
}
```

## Form States

The `FormFillerState` enum represents different states of the form filler:

- `.idle`: Ready to start
- `.listening`: Actively listening for voice input
- `.processing`: Processing recognized text with AI
- `.error(FormFillerError)`: An error occurred
- `.completed`: Form session completed

## Error Handling

RRFormFiller provides comprehensive error handling through the `FormFillerError` enum:

```swift
public enum FormFillerError: Error, LocalizedError {
    case sessionNotFound
    case speechRecognitionFailed(String)
    case llmProcessingError(String)
    case permissionDenied
}
```

Handle errors in your UI:

```swift
.onReceive(formFiller.$lastError) { error in
    if let error = error {
        // Show error to user
        showAlert(error.localizedDescription)
    }
}
```

## Permissions

RRFormFiller requires microphone permission for voice recognition. Add this to your `Info.plist`:

```xml
<key>NSMicrophoneUsageDescription</key>
<string>This app needs microphone access to fill forms using voice input.</string>
```

## Best Practices

### 1. Question Design

- Use clear, specific question text
- Provide helpful `answerNote` for complex extractions
- Use meaningful `keyword` values for better AI matching

### 2. User Experience

- Show clear visual feedback for listening state
- Provide manual input fallback for accessibility
- Handle errors gracefully with user-friendly messages

### 3. Performance

- End sessions when forms are complete
- Reset the manager between different forms
- Monitor memory usage for long sessions

## Example Forms

The package includes several example form types in the demo app:

- **Job Application**: Standard employment form
- **Medical Intake**: Healthcare information form
- **Event Registration**: Event signup form
- **Camera Form**: Photo-based form experience

## Contributing

We welcome contributions! Please see our [Contributing Guidelines](CONTRIBUTING.md) for details.

### Development Setup

1. Clone the repository
2. Open `RRFormFillerDemo.xcodeproj`
3. Build and run the demo app
4. Make your changes
5. Test thoroughly
6. Submit a pull request

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Support

- 📧 Email: support@example.com
- 🐛 Issues: [GitHub Issues](https://github.com/yourusername/RRFormFiller/issues)
- 💬 Discussions: [GitHub Discussions](https://github.com/yourusername/RRFormFiller/discussions)

## Changelog

### Version 1.0.0
- Initial release
- Voice-to-form functionality
- iOS 26 Language Model integration
- SwiftUI support
- Comprehensive error handling

---

**Made with ❤️ for the iOS community**
