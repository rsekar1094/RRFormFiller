//
//  CameraFormView.swift
//  RRFormFillerDemo
//
//  Created by Rajasekhar on 26/09/25.
//

import SwiftUI
import RRFormFiller
import AVFoundation
internal import Combine

// MARK: - Camera Form View (Camera-based Interface)

struct CameraFormView: View {
    let form: CustomForm
    @ObservedObject var formFiller: FormFillerManager
    @State private var cameraPermissionGranted = false
    @State private var showingPermissionAlert = false
    @State private var currentHintIndex = 0
    @StateObject private var cameraManager = CameraManager()
    @State private var processingDotScale: [CGFloat] = [1.0, 1.0, 1.0]
    
    private let hints = [
        "Speak naturally to fill out the form",
        "The AI will understand your responses",
        "Just talk as you would normally",
        "Your voice is being processed in real-time",
        "Speak clearly for best results"
    ]
    
    var body: some View {
        NavigationView {
            ZStack(alignment: .top) {
                // Camera Feed Background
                if cameraManager.permissionGranted && cameraManager.isSessionRunning {
                    CameraPreviewView(cameraManager: cameraManager)
                        .ignoresSafeArea()
                } else {
                    cameraFallBackView
                }
                
                VStack(spacing: 0) {
                    // Top Section - Hints and Recognized Text
                    VStack(spacing: 12) {
                        // Hint Text
                        if formFiller.currentSession != nil {
                            Text(hints[currentHintIndex])
                                .font(.subheadline)
                                .foregroundColor(.white)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 20)
                                .padding(.vertical, 8)
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(Color.black.opacity(0.6))
                                )
                        }
                        
                        // Recognized Text
                        if !formFiller.recognizedText.isEmpty {
                            Text("\"\(formFiller.recognizedText)\"")
                                .font(.body)
                                .foregroundColor(.white)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 8)
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(Color.blue.opacity(0.8))
                                )
                        }
                    }
                    .padding(.horizontal)
                    .padding(.top, 80)
                   
                    Spacer()
                    
                    // Bottom Section - Question Chips and Controls
                    VStack(spacing: 16) {
                        // Question Chips
                        if let session = formFiller.currentSession {
                            QuestionChipLayout(questions: session.questions)
                                .frame(maxHeight: 120)
                                .padding(.horizontal)
                        }
                        
                        // Control Button
                        Button(action: toggleSession) {
                            switch formFiller.currentState {
                            case .idle, .listening, .error, .completed:
                                HStack(spacing: 12) {
                                    Image(systemName: !formFiller.isListening ? "mic.fill" : "stop.fill")
                                        .font(.title2)
                                    Text(!formFiller.isListening ? "Start Session" : "End Session")
                                        .font(.headline)
                                        .fontWeight(.semibold)
                                }
                                .foregroundColor(.white)
                                .padding(.horizontal, 32)
                                .padding(.vertical, 16)
                                .background(
                                    LinearGradient(
                                        gradient: Gradient(colors: formFiller.currentSession == nil ? [Color.blue, Color.cyan] : [Color.red, Color.pink]),
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .cornerRadius(25)
                                .shadow(color: .black.opacity(0.3), radius: 8, x: 0, y: 4)
                                .transition(.asymmetric(
                                    insertion: .scale.combined(with: .opacity),
                                    removal: .scale.combined(with: .opacity)
                                ))
                                
                            case .processing:
                                HStack(spacing: 12) {
                                    // Animated loading dots
                                    HStack(spacing: 4) {
                                        ForEach(0..<3) { index in
                                            Circle()
                                                .fill(Color.white)
                                                .frame(width: 8, height: 8)
                                                .scaleEffect(processingDotScale[index])
                                                .animation(
                                                    .easeInOut(duration: 0.6)
                                                    .repeatForever()
                                                    .delay(Double(index) * 0.2),
                                                    value: processingDotScale[index]
                                                )
                                        }
                                    }
                                    
                                    Text("Processing...")
                                        .font(.headline)
                                        .fontWeight(.semibold)
                                }
                                .foregroundColor(.white)
                                .padding(.horizontal, 32)
                                .padding(.vertical, 16)
                                .background(
                                    LinearGradient(
                                        gradient: Gradient(colors: [Color.orange, Color.yellow]),
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .cornerRadius(25)
                                .shadow(color: .black.opacity(0.3), radius: 8, x: 0, y: 4)
                                .transition(.asymmetric(
                                    insertion: .scale.combined(with: .opacity),
                                    removal: .scale.combined(with: .opacity)
                                ))
                            }
                        }
                        .disabled(formFiller.currentState == .processing)
                        .animation(.easeInOut(duration: 0.3), value: formFiller.currentState)
                    }
                    .padding(.bottom, 20)
                }
                .ignoresSafeArea(.container, edges: .top)
                .frame(maxHeight: .infinity, alignment: .top)
            }
            .navigationTitle("Camera Form")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    // Progress Bar
                    if let session = formFiller.currentSession {
                        HStack(spacing: 8) {
                            Text("\(Int(session.completionPercentage * 100))%")
                                .font(.caption)
                                .foregroundColor(.primary)
                            
                            ProgressView(value: session.completionPercentage)
                                .progressViewStyle(LinearProgressViewStyle(tint: .blue))
                                .frame(width: 60)
                        }
                    }
                }
            }
        }
        .onAppear {
            startHintRotation()
            setupCamera()
        }
        .onChange(of: formFiller.currentState) { newState in
            if newState == .processing {
                startProcessingAnimation()
            } else {
                stopProcessingAnimation()
            }
        }
        .onDisappear {
            cameraManager.stopSession()
        }
        .alert("Camera Permission", isPresented: $showingPermissionAlert) {
            Button("Settings") {
                if let settingsUrl = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(settingsUrl)
                }
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("Camera access is required for the AR form experience. Please enable it in Settings.")
        }
    }
    
    private func toggleSession() {
        if formFiller.isListening {
            formFiller.endSession()
        } else {
            // End current session
            formFiller.startListening()
        }
    }
    
    private func setupCamera() {
        cameraManager.checkPermission { granted in
            DispatchQueue.main.async {
                if granted {
                    cameraManager.startSession()
                } else {
                    showingPermissionAlert = true
                }
            }
        }
    }
    
    private func startHintRotation() {
        Timer.scheduledTimer(withTimeInterval: 3.0, repeats: true) { _ in
            Task { @MainActor in
                withAnimation(.easeInOut(duration: 0.5)) {
                    currentHintIndex = (currentHintIndex + 1) % hints.count
                }
            }
        }
    }
    
    private func startProcessingAnimation() {
        withAnimation(.easeInOut(duration: 0.6).repeatForever()) {
            processingDotScale = [1.5, 1.0, 1.0]
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            withAnimation(.easeInOut(duration: 0.6).repeatForever()) {
                processingDotScale = [1.0, 1.5, 1.0]
            }
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            withAnimation(.easeInOut(duration: 0.6).repeatForever()) {
                processingDotScale = [1.0, 1.0, 1.5]
            }
        }
    }
    
    private func stopProcessingAnimation() {
        withAnimation(.easeInOut(duration: 0.3)) {
            processingDotScale = [1.0, 1.0, 1.0]
        }
    }
    
    var cameraFallBackView: some View {
        // Fallback gradient background if camera not available
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: [
                    Color.purple.opacity(0.1),
                    Color.pink.opacity(0.1),
                    Color.blue.opacity(0.1)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            // Camera placeholder
            VStack(spacing: 16) {
                Image(systemName: "camera.fill")
                    .font(.system(size: 60))
                    .foregroundColor(.gray.opacity(0.5))
                
                Text("Camera Preview")
                    .font(.headline)
                    .foregroundColor(.gray.opacity(0.7))
                
                if !cameraManager.permissionGranted {
                    Text("Camera permission required")
                        .font(.caption)
                        .foregroundColor(.red.opacity(0.7))
                    
                    Button("Request Permission") {
                        cameraManager.checkPermission { granted in
                            DispatchQueue.main.async {
                                if granted {
                                    cameraManager.startSession()
                                } else {
                                    showingPermissionAlert = true
                                }
                            }
                        }
                    }
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(8)
                } else if !cameraManager.isSessionRunning {
                    Text("Starting camera...")
                        .font(.caption)
                        .foregroundColor(.orange.opacity(0.7))
                    
                    Button("Start Camera") {
                        cameraManager.startSession()
                    }
                    .padding()
                    .background(Color.green)
                    .foregroundColor(.white)
                    .cornerRadius(8)
                }
            }
        }
    }
}

// MARK: - Camera Manager

@MainActor
class CameraManager: ObservableObject {
    @Published var isSessionRunning = false
    @Published var permissionGranted = false
    
    private let captureSession = AVCaptureSession()
    private var videoPreviewLayer: AVCaptureVideoPreviewLayer?
    private var frontCamera: AVCaptureDevice?
    
    init() {
        setupCamera()
    }
    
    private func setupCamera() {
        guard let frontCamera = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .front) else {
            print("❌ Front camera not available")
            return
        }
        
        self.frontCamera = frontCamera
        
        do {
            let input = try AVCaptureDeviceInput(device: frontCamera)
            
            if captureSession.canAddInput(input) {
                captureSession.addInput(input)
            }
            
            // Configure session for high quality
            if captureSession.canSetSessionPreset(.high) {
                captureSession.sessionPreset = .high
            }
            
            // Configure camera settings
            try frontCamera.lockForConfiguration()
            if frontCamera.isFocusModeSupported(.continuousAutoFocus) {
                frontCamera.focusMode = .continuousAutoFocus
            }
            if frontCamera.isExposureModeSupported(.continuousAutoExposure) {
                frontCamera.exposureMode = .continuousAutoExposure
            }
            frontCamera.unlockForConfiguration()
            
        } catch {
            print("❌ Error setting up camera input: \(error)")
        }
    }
    
    func checkPermission(completion: @escaping (Bool) -> Void) {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            permissionGranted = true
            completion(true)
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { granted in
                Task { @MainActor in
                    self.permissionGranted = granted
                    completion(granted)
                }
            }
        case .denied, .restricted:
            permissionGranted = false
            completion(false)
        @unknown default:
            permissionGranted = false
            completion(false)
        }
    }
    
    func startSession() {
        guard permissionGranted else { 
            print("❌ Camera permission not granted")
            return 
        }
        
        Task {
            if !captureSession.isRunning {
                print("📹 Starting camera session...")
                self.captureSession.startRunning()
                isSessionRunning = true
                print("✅ Camera session started successfully")
            } else {
                print("📹 Camera session already running")
            }
        }
    }
    
    func stopSession() {
        Task {
            if captureSession.isRunning {
                captureSession.stopRunning()
                isSessionRunning = false
            }
        }
    }
    
    func getPreviewLayer() -> AVCaptureVideoPreviewLayer {
        if videoPreviewLayer == nil {
            videoPreviewLayer = AVCaptureVideoPreviewLayer(session: captureSession)
            videoPreviewLayer?.videoGravity = .resizeAspectFill
            videoPreviewLayer?.connection?.videoOrientation = .portrait
        }
        return videoPreviewLayer!
    }
}

// MARK: - Camera Preview View

struct CameraPreviewView: UIViewRepresentable {
    let cameraManager: CameraManager
    
    func makeUIView(context: Context) -> CameraPreviewUIView {
        let view = CameraPreviewUIView()
        view.cameraManager = cameraManager
        return view
    }
    
    func updateUIView(_ uiView: CameraPreviewUIView, context: Context) {
        // Update preview layer frame when view bounds change
        uiView.updatePreviewLayerFrame()
    }
}

class CameraPreviewUIView: UIView {
    var cameraManager: CameraManager?
    private var previewLayer: AVCaptureVideoPreviewLayer?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupView()
    }
    
    private func setupView() {
        backgroundColor = UIColor.black
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        updatePreviewLayerFrame()
    }
    
    func updatePreviewLayerFrame() {
        guard let cameraManager = cameraManager else { 
            print("❌ Camera manager not available")
            return 
        }
        
        if previewLayer == nil {
            print("📹 Creating preview layer...")
            previewLayer = cameraManager.getPreviewLayer()
            previewLayer?.videoGravity = .resizeAspectFill
            if let previewLayer = previewLayer {
                layer.addSublayer(previewLayer)
                print("✅ Preview layer added to view")
            }
        }
        
        previewLayer?.frame = bounds
        print("📐 Preview layer frame updated: \(bounds)")
    }
}

// MARK: - Question Chip Layout

struct QuestionChipLayout: View {
    let questions: [Question]
    @State private var availableWidth: CGFloat = 0
    
    var body: some View {
        let sortedQuestions = questions.sorted { first, second in
            // Unanswered questions first, then answered questions
            if first.isAnswered != second.isAnswered {
                return !first.isAnswered && second.isAnswered
            }
            return false
        }
        
        GeometryReader { geometry in
            AdaptiveChipFlowLayout(
                items: sortedQuestions,
                availableWidth: geometry.size.width,
                horizontalSpacing: 8,
                verticalSpacing: 8
            ) { question in
                QuestionChip(
                    keyword: question.keyword,
                    isAnswered: question.isAnswered
                )
            }
        }
        .frame(height: calculateOptimalHeight(for: sortedQuestions, availableWidth: availableWidth))
        .onAppear {
            availableWidth = UIScreen.main.bounds.width - 32 // Account for padding
        }
    }
    
    private func calculateOptimalHeight(for questions: [Question], availableWidth: CGFloat) -> CGFloat {
        let chipHeight: CGFloat = 32 // Approximate chip height
        let verticalSpacing: CGFloat = 8
        let rows = calculateOptimalRows(for: questions, availableWidth: availableWidth)
        return CGFloat(rows) * chipHeight + CGFloat(max(0, rows - 1)) * verticalSpacing
    }
    
    private func calculateOptimalRows(for questions: [Question], availableWidth: CGFloat) -> Int {
        let horizontalSpacing: CGFloat = 8
        var currentRowWidth: CGFloat = 0
        var rows = 1
        
        for question in questions {
            let chipWidth = calculateChipWidth(for: question.keyword)
            let totalWidth = chipWidth + horizontalSpacing
            
            if currentRowWidth + totalWidth > availableWidth && currentRowWidth > 0 {
                rows += 1
                currentRowWidth = chipWidth
            } else {
                currentRowWidth += totalWidth
            }
        }
        
        return rows
    }
    
    private func calculateChipWidth(for text: String) -> CGFloat {
        let font = UIFont.systemFont(ofSize: 14, weight: .medium)
        let attributes = [NSAttributedString.Key.font: font]
        let size = text.size(withAttributes: attributes)
        return size.width + 20 // Add padding (10 on each side)
    }
}

// MARK: - Adaptive Chip Flow Layout

struct AdaptiveChipFlowLayout<Item: Identifiable, Content: View>: View {
    let items: [Item]
    let availableWidth: CGFloat
    let horizontalSpacing: CGFloat
    let verticalSpacing: CGFloat
    let content: (Item) -> Content
    
    @State private var chipWidths: [Item.ID: CGFloat] = [:]
    
    var body: some View {
        VStack(alignment: .leading, spacing: verticalSpacing) {
            ForEach(Array(createRows().enumerated()), id: \.offset) { index, row in
                HStack(spacing: horizontalSpacing) {
                    ForEach(row) { item in
                        content(item)
                            .background(
                                GeometryReader { geometry in
                                    Color.clear
                                        .onAppear {
                                            chipWidths[item.id] = geometry.size.width
                                        }
                                }
                            )
                    }
                    Spacer()
                }
            }
        }
    }
    
    private func createRows() -> [[Item]] {
        var rows: [[Item]] = []
        var currentRow: [Item] = []
        var currentRowWidth: CGFloat = 0
        
        for item in items {
            let chipWidth = chipWidths[item.id] ?? estimateChipWidth(for: item)
            let totalWidth = chipWidth + (currentRow.isEmpty ? 0 : horizontalSpacing)
            
            if currentRowWidth + totalWidth > availableWidth && !currentRow.isEmpty {
                rows.append(currentRow)
                currentRow = [item]
                currentRowWidth = chipWidth
            } else {
                currentRow.append(item)
                currentRowWidth += totalWidth
            }
        }
        
        if !currentRow.isEmpty {
            rows.append(currentRow)
        }
        
        return rows
    }
    
    private func estimateChipWidth(for item: Item) -> CGFloat {
        // This is a fallback estimation - the actual width will be measured
        // For now, we'll use a reasonable default based on typical text length
        if let question = item as? Question {
            let textLength = question.keyword.count
            return CGFloat(max(60, textLength * 8 + 20)) // Rough estimation
        }
        return 80 // Default fallback
    }
}

// MARK: - Question Chip

struct QuestionChip: View {
    let keyword: String
    let isAnswered: Bool
    
    var body: some View {
        Text(keyword)
            .font(.caption)
            .fontWeight(.medium)
            .foregroundColor(isAnswered ? .white : .primary)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isAnswered ? Color.green : Color(.systemBackground))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(isAnswered ? Color.green : Color.gray.opacity(0.3), lineWidth: 1)
                    )
            )
            .shadow(color: .black.opacity(0.1), radius: 1, x: 0, y: 1)
    }
}


#Preview {
    let sampleForm = CustomForm(
        name: "Camera Form Experience",
        questions: [
            Question(questionText: "What is your full name?", keyword: "Name"),
            Question(questionText: "What is your email address?", keyword: "Email"),
            Question(questionText: "What is your phone number?", keyword: "Phone"),
            Question(questionText: "What is your date of birth?", keyword: "Date of Birth"),
            Question(questionText: "What is your occupation?", keyword: "Occupation"),
            Question(questionText: "What is your emergency contact?", keyword: "Emergency Contact"),
            Question(questionText: "What is your medical history?", keyword: "Medical History"),
            Question(questionText: "What is your address?", keyword: "Address"),
            Question(questionText: "What is your nationality?", keyword: "Nationality"),
            Question(questionText: "What is your gender?", keyword: "Gender")
        ],
        gradient: [Color.purple, Color.pink]
    )
    
    CameraFormView(
        form: sampleForm,
        formFiller: RRFormFiller.createManager()
    )
}
