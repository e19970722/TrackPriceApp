import AVFoundation
import ComposableArchitecture
import Foundation
import UIKit

/// `UIApplication` (including `openSettingsURLString`) is main-actor isolated, so the
/// Settings hop lives on the main actor and is awaited from the nonisolated client closure.
@MainActor
private enum AppSettingsOpener {
    static func open() {
        guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
        UIApplication.shared.open(url, options: [:], completionHandler: nil)
    }
}

/// Wraps camera hardware availability and `.video` capture authorization so reducers
/// can check whether the label scanner may be opened without touching AVFoundation.
public struct CameraClient: Sendable {
    /// Domain mirror of `AVAuthorizationStatus` for `.video` capture.
    public enum AuthorizationStatus: Equatable, Sendable {
        case authorized
        case notDetermined
        case denied
        case restricted
    }

    /// `false` when the device has no usable back camera (e.g. the iOS Simulator).
    public var isCameraAvailable: @Sendable () -> Bool
    public var authorizationStatus: @Sendable () -> AuthorizationStatus
    /// Prompts the user for camera access; resolves to whether access was granted.
    public var requestAccess: @Sendable () async -> Bool
    /// Opens this app's page in the system Settings app so the user can turn camera access back on.
    public var openSettings: @Sendable () async -> Void
}

extension CameraClient: DependencyKey {
    public static var liveValue: CameraClient {
        CameraClient(
            isCameraAvailable: {
                AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back) != nil
            },
            authorizationStatus: {
                switch AVCaptureDevice.authorizationStatus(for: .video) {
                case .authorized:
                    return .authorized
                case .notDetermined:
                    return .notDetermined
                case .restricted:
                    return .restricted
                case .denied:
                    return .denied
                @unknown default:
                    return .denied
                }
            },
            requestAccess: {
                await AVCaptureDevice.requestAccess(for: .video)
            },
            openSettings: {
                await AppSettingsOpener.open()
            }
        )
    }

    public static var testValue: CameraClient {
        CameraClient(
            isCameraAvailable: { true },
            authorizationStatus: { .authorized },
            requestAccess: { true },
            openSettings: {}
        )
    }
}

public extension DependencyValues {
    var cameraClient: CameraClient {
        get { self[CameraClient.self] }
        set { self[CameraClient.self] = newValue }
    }
}
