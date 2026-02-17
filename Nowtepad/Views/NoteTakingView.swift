import SwiftUI
import PencilKit

enum NoteTakingState {
    case camera
    case annotating(UIImage, CGPoint?)
}

struct NoteTakingView: View {
    @EnvironmentObject var store: NowtepadStore
    @Environment(\.dismiss) private var dismiss
    @StateObject private var cameraManager = CameraManager()
    @State private var state: NoteTakingState = .camera
    @State private var drawing = PKDrawing()
    var nowtepadID: UUID?

    var body: some View {
        ZStack {
            switch state {
            case .camera:
                cameraView
            case .annotating(let image, let touchPoint):
                annotationView(image: image, touchPoint: touchPoint)
            }
        }
        .task {
            await cameraManager.requestPermission()
            cameraManager.configureSession()
            cameraManager.startSession()
        }
        .onDisappear {
            cameraManager.stopSession()
        }
    }

    private var cameraView: some View {
        ZStack {
            if cameraManager.permissionGranted {
                CameraPreviewView(session: cameraManager.session)
                    .ignoresSafeArea()

                PencilTouchInterceptorView { touchPoint in
                    Task {
                        if let image = await cameraManager.capturePhoto() {
                            drawing = PKDrawing()
                            state = .annotating(image, touchPoint)
                        }
                    }
                }
                .ignoresSafeArea()
            } else if cameraManager.permissionDenied {
                VStack(spacing: 16) {
                    Image(systemName: "camera.fill")
                        .font(.system(size: 48))
                        .foregroundStyle(.secondary)
                    Text("Camera access is required")
                        .font(.headline)
                    Text("Enable camera access in Settings.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            } else {
                Color.black.ignoresSafeArea()
            }

            VStack {
                HStack {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title)
                            .foregroundStyle(.white)
                            .shadow(radius: 4)
                    }
                    .accessibilityIdentifier("dismiss-button")
                    Spacer()
                }
                .padding()
                Spacer()
            }
        }
    }

    private func annotationView(image: UIImage, touchPoint: CGPoint?) -> some View {
        ZStack {
            AnnotationView(image: image, initialTouchPoint: touchPoint, drawing: $drawing)

            VStack {
                Spacer()
                HStack(spacing: 40) {
                    Button {
                        state = .camera
                        cameraManager.startSession()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 44))
                            .foregroundStyle(.white, .red)
                    }
                    .accessibilityIdentifier("discard-button")

                    Button {
                        saveNowte(image: image)
                        state = .camera
                        cameraManager.startSession()
                    } label: {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 44))
                            .foregroundStyle(.white, .green)
                    }
                    .accessibilityIdentifier("confirm-button")
                }
                .padding(.bottom, 40)
            }
        }
    }

    private func saveNowte(image: UIImage) {
        guard let nowtepadID,
              let imageData = image.jpegData(compressionQuality: 0.85) else { return }
        let drawingData = drawing.dataRepresentation()
        store.addNowte(to: nowtepadID, imageData: imageData, drawingData: drawingData)
    }
}
