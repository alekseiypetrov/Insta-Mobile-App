import SwiftUI

struct GestureDebugView: View {
    
    @StateObject
    private var gestureService = GestureRecognitionService.shared
    
    var body: some View {
        ZStack {
            CameraPreview(
                session: gestureService.session
            )
            .ignoresSafeArea()
            
            VStack {
                Spacer()
                VStack(spacing: 12) {
                    if let image = gestureService.debugImage {
                        
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFit()
                            .frame(height: 250)
                    }
                    Text(
                        gestureService
                            .detectedGesture
                            .rawValue
                    )
                    .font(.largeTitle)
                    .bold()
                    
//                    Text(
//                        String(
//                            format: "%.2f",
//                            gestureService.confidence
//                        )
//                    )
//                    .font(.headline)
                }
                .padding()
                .background(.ultraThinMaterial)
                .cornerRadius(20)
                .padding(.bottom, 40)
            }
        }
    }
}

#Preview {
    GestureDebugView()
}
