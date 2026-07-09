import AVFoundation
import SwiftUI
import UIKit

@MainActor
final class CameraCaptureModel: NSObject, ObservableObject {
    enum CaptureState: Equatable {
        case idle
        case configuring
        case ready
        case unavailable(String)
        case failed(String)
    }

    @Published private(set) var state: CaptureState = .idle

    let session = AVCaptureSession()

    private let sessionQueue = DispatchQueue(label: "renderroll.camera.session")
    private let photoOutput = AVCapturePhotoOutput()
    private var captureProcessor: PhotoCaptureProcessor?
    private var isConfigured = false

    var canUseCamera: Bool {
        if case .ready = state {
            return true
        }
        return false
    }

    func start() {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            configureAndStart()
        case .notDetermined:
            state = .configuring
            AVCaptureDevice.requestAccess(for: .video) { [weak self] granted in
                Task { @MainActor in
                    if granted {
                        self?.configureAndStart()
                    } else {
                        self?.state = .unavailable("카메라 권한이 필요해요.")
                    }
                }
            }
        case .denied, .restricted:
            state = .unavailable("카메라 권한이 필요해요.")
        @unknown default:
            state = .unavailable("카메라를 사용할 수 없어요.")
        }
    }

    func stop() {
        sessionQueue.async { [session] in
            if session.isRunning {
                session.stopRunning()
            }
        }
    }

    func capturePhoto(completion: @escaping (Result<UIImage, Error>) -> Void) {
        guard canUseCamera else {
            completion(.failure(CameraCaptureError.notReady))
            return
        }

        let settings = AVCapturePhotoSettings()
        settings.flashMode = .off
        settings.photoQualityPrioritization = .quality

        let processor = PhotoCaptureProcessor { [weak self] result in
            Task { @MainActor in
                self?.captureProcessor = nil
                completion(result)
            }
        }
        captureProcessor = processor

        sessionQueue.async { [photoOutput] in
            photoOutput.capturePhoto(with: settings, delegate: processor)
        }
    }

    private func configureAndStart() {
        state = .configuring

        sessionQueue.async { [weak self] in
            guard let self else { return }

            do {
                if !self.isConfigured {
                    try self.configureSession()
                    self.isConfigured = true
                }

                if !self.session.isRunning {
                    self.session.startRunning()
                }

                Task { @MainActor in
                    self.state = .ready
                }
            } catch {
                Task { @MainActor in
                    self.state = .failed(error.localizedDescription)
                }
            }
        }
    }

    private func configureSession() throws {
        session.beginConfiguration()
        session.sessionPreset = .photo

        defer {
            session.commitConfiguration()
        }

        guard let camera = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back) else {
            throw CameraCaptureError.noCamera
        }

        let input = try AVCaptureDeviceInput(device: camera)

        guard session.canAddInput(input) else {
            throw CameraCaptureError.inputUnavailable
        }
        session.addInput(input)

        guard session.canAddOutput(photoOutput) else {
            throw CameraCaptureError.outputUnavailable
        }
        session.addOutput(photoOutput)
        photoOutput.maxPhotoQualityPrioritization = .quality
    }
}

private enum CameraCaptureError: LocalizedError {
    case noCamera
    case inputUnavailable
    case outputUnavailable
    case notReady
    case invalidPhotoData

    var errorDescription: String? {
        switch self {
        case .noCamera:
            "사용 가능한 카메라를 찾을 수 없어요."
        case .inputUnavailable:
            "카메라 입력을 연결할 수 없어요."
        case .outputUnavailable:
            "사진 출력을 연결할 수 없어요."
        case .notReady:
            "카메라가 아직 준비되지 않았어요."
        case .invalidPhotoData:
            "촬영한 사진 데이터를 읽을 수 없어요."
        }
    }
}

private final class PhotoCaptureProcessor: NSObject, AVCapturePhotoCaptureDelegate {
    private let completion: (Result<UIImage, Error>) -> Void

    init(completion: @escaping (Result<UIImage, Error>) -> Void) {
        self.completion = completion
    }

    func photoOutput(
        _ output: AVCapturePhotoOutput,
        didFinishProcessingPhoto photo: AVCapturePhoto,
        error: Error?
    ) {
        if let error {
            completion(.failure(error))
            return
        }

        guard
            let data = photo.fileDataRepresentation(),
            let image = UIImage(data: data)
        else {
            completion(.failure(CameraCaptureError.invalidPhotoData))
            return
        }

        completion(.success(image))
    }
}

struct CameraPreview: UIViewRepresentable {
    let session: AVCaptureSession

    func makeUIView(context: Context) -> PreviewView {
        let view = PreviewView()
        view.previewLayer.session = session
        view.previewLayer.videoGravity = .resizeAspectFill
        return view
    }

    func updateUIView(_ uiView: PreviewView, context: Context) {
        uiView.previewLayer.session = session
    }
}

final class PreviewView: UIView {
    override class var layerClass: AnyClass {
        AVCaptureVideoPreviewLayer.self
    }

    var previewLayer: AVCaptureVideoPreviewLayer {
        layer as! AVCaptureVideoPreviewLayer
    }
}
