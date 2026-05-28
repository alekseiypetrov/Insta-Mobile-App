import Foundation
import AVFoundation
import Vision
import CoreML
import UIKit

final class GestureRecognitionService: NSObject, ObservableObject {
    
    static let shared = GestureRecognitionService()
    
    @Published var detectedGesture: GestureType = .none
    @Published var confidence: Float = 0
    @Published var debugImage: UIImage?
    
    let session = AVCaptureSession()
    
    private let videoOutput = AVCaptureVideoDataOutput()
    private var visionModel: VNCoreMLModel?
    private let processingQueue = DispatchQueue(label: "gesture.processing.queue")
    private let handPoseRequest = VNDetectHumanHandPoseRequest()
    private var recentGestures: [GestureType] = []
    private let stabilizationCount = 3
    private var lastInferenceDate = Date()
    private var lastPublishedGesture: GestureType = .none
    private var lastPublishedDate = Date.distantPast
    private let cooldown: TimeInterval = 1.5
    private var isConfigured = false
    private var isLocked = false
    
    private override init() {
        super.init()
        
        setupModel()
        setupCamera()
    }
    
    // MARK: - Public methods
    
    func startSession() {
        guard !session.isRunning else {
            return
        }
        
        processingQueue.async {
            self.session.startRunning()
        }
    }
    
    func stopSession() {
        guard session.isRunning else {
            return
        }
        
        processingQueue.async {
            self.session.stopRunning()
        }
    }
    
    // MARK: - Private methods
    
    private func setupModel() {
        do {
            let model = try GestureClassifier(configuration: MLModelConfiguration())
            visionModel = try VNCoreMLModel(for: model.model)
        } catch {
            print("Failed to load model:", error)
        }
    }
    
    private func setupCamera() {
        session.sessionPreset = .medium
        guard let camera = AVCaptureDevice.default(
            .builtInWideAngleCamera,
            for: .video,
            position: .front
        ) else {
            return
        }
        
        do {
            let input = try AVCaptureDeviceInput(device: camera)
            if session.canAddInput(input) {
                session.addInput(input)
            }
            videoOutput.setSampleBufferDelegate(
                self,
                queue: processingQueue
            )
            videoOutput.alwaysDiscardsLateVideoFrames = true
            if session.canAddOutput(videoOutput) {
                session.addOutput(videoOutput)
            }
        } catch {
            print("Camera setup failed:", error)
        }
    }
    
    private func processFrame(_ sampleBuffer: CMSampleBuffer) {
        guard let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer)
        else { return }
        
        // MARK: - Throttling
        
        guard Date().timeIntervalSince(lastInferenceDate) > 0.2 
        else { return }
        lastInferenceDate = Date()
        
        // MARK: - Hand Detection
        
        let handRequestHandler = VNImageRequestHandler(
            cvPixelBuffer: pixelBuffer,
            orientation: .leftMirrored
        )
        
        do {
            try handRequestHandler.perform([handPoseRequest])
            guard let observation = handPoseRequest.results?.first
            else {
                DispatchQueue.main.async {
                    self.detectedGesture = .none
                    self.confidence = 0
                }
                return
            }
            guard let boundingBox = calculateBoundingBox(observation) else { return }
            
            // MARK: - Crop Hand
            
            let ciImage = CIImage(cvPixelBuffer: pixelBuffer).oriented(.right)
            let imageWidth = ciImage.extent.width
            let imageHeight = ciImage.extent.height
            
            let rect = VNImageRectForNormalizedRect(
                boundingBox,
                Int(imageWidth),
                Int(imageHeight)
            )
            
            let croppedImage = ciImage.cropped(to: rect)
            let context = CIContext()
            
            guard let cgImage = context.createCGImage(croppedImage, from: croppedImage.extent)
            else { return }
            classifyHand(cgImage)
        } catch {
            print("Hand detection failed:", error)
        }
    }
    
    private func calculateBoundingBox(
        _ observation: VNHumanHandPoseObservation
    ) -> CGRect? {

        guard let points = try? observation.recognizedPoints(.all)
        else { return nil }

        let requiredPoints: [VNHumanHandPoseObservation.JointName] = [
            .wrist,

            .thumbCMC,
            .thumbTip,

            .indexMCP,
            .indexTip,

            .middleMCP,
            .middleTip,

            .ringMCP,
            .ringTip,

            .littleMCP,
            .littleTip
        ]

        let validPoints = requiredPoints.compactMap {
            points[$0]
        }
        .filter {
            $0.confidence > 0.2
        }

        guard validPoints.count >= 6 else {
            return nil
        }

        let xValues = validPoints.map(\.location.x)
        let yValues = validPoints.map(\.location.y)

        guard let minX = xValues.min(),
              let maxX = xValues.max(),
              let minY = yValues.min(),
              let maxY = yValues.max()
        else { return nil }

        var rect = CGRect(
            x: minX,
            y: minY,
            width: maxX - minX,
            height: maxY - minY
        )

        // MARK: - Bigger padding

        let padding: CGFloat = 0.15

        rect = rect.insetBy(
            dx: -rect.width * padding,
            dy: -rect.height * padding
        )

        // MARK: - Make square crop

        let size = max(rect.width, rect.height)

        rect = CGRect(
            x: rect.midX - size / 2,
            y: rect.midY - size / 2,
            width: size,
            height: size
        )

        // MARK: - Clamp

        rect.origin.x = max(0, rect.origin.x)
        rect.origin.y = max(0, rect.origin.y)

        if rect.maxX > 1 {
            rect.origin.x = 1 - rect.width
        }

        if rect.maxY > 1 {
            rect.origin.y = 1 - rect.height
        }

        return rect
    }
    
    private func classifyHand(_ cgImage: CGImage) {
        guard let visionModel else { return }
        let request = VNCoreMLRequest(model: visionModel) { [weak self] request, error in
            guard let results = request.results as? [VNClassificationObservation],
                  let bestResult = results.first
            else { return }
            
            let threshold: Float = 0.35 //0.65
            let gesture: GestureType
            
            print("\(bestResult.confidence) - \(bestResult.identifier)", terminator: "  ")
            if bestResult.confidence >= threshold {
                gesture = self?.mapIdentifier(bestResult.identifier) ?? .none
            } else {
                gesture = .none
            }
            print("\(bestResult.confidence) - \(bestResult.identifier)")
            self?.stabilizeGesture(gesture, confidence: bestResult.confidence)
        }
        
        request.imageCropAndScaleOption = .scaleFit //.centerCrop //.scaleFill
        
        let uiImage = UIImage(cgImage: cgImage)
        DispatchQueue.main.async {
            self.debugImage = uiImage
        }
        
        let handler = VNImageRequestHandler(cgImage: cgImage)
        
        do {
            try handler.perform([request])
        } catch {
            print("Classification failed:", error)
        }
    }
    
    private func stabilizeGesture(_ gesture: GestureType, confidence: Float) {
        guard !isLocked else {
            return
        }
        guard gesture != .none else {
            recentGestures.removeAll()
            isLocked = true
            DispatchQueue.main.async {
                self.detectedGesture = .none
                self.confidence = 0
            }
            DispatchQueue.main.asyncAfter(
                deadline: .now() + 3.0
            ) {
                self.isLocked = false
            }
            return
        }
        recentGestures.append(gesture)
        if recentGestures.count > stabilizationCount {
            recentGestures.removeFirst()
        }
        
        let isStable = recentGestures.allSatisfy { $0 == gesture }
        guard isStable else { return }
        
        guard gesture != lastPublishedGesture || Date().timeIntervalSince(lastPublishedDate) > cooldown
        else { return }

        lastPublishedGesture = gesture
        lastPublishedDate = Date()
        
        DispatchQueue.main.async {
            self.detectedGesture = gesture
            self.confidence = confidence
        }
    }
    
    private func mapIdentifier(_ identifier: String) -> GestureType {
        switch identifier {
        
//        case "peace_inverted":
//            return .peaceInverted
        case "fist":
            return .fist
        case "thumb_index":
            return .thumbIndex
        case "palm":
            return .palm
        case "like":
            return .like
//        case "call":
//            return .call
        case "ok":
            return .ok
        default:
            return .none
        }
    }
}

extension GestureRecognitionService: AVCaptureVideoDataOutputSampleBufferDelegate {
    func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        processFrame(sampleBuffer)
    }
}
