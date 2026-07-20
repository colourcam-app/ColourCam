//
//  CameraController.swift
//  ColourCam
//
//  Created by Jarrod Norwell on 26/5/2026.
//

import AVKit
import ConstraintKit
import SwiftUI
import UIKit

class CameraController : UIViewController {
    override var prefersStatusBarHidden: Bool { true }
    
    var tappableVisualEffectView: TappableVisualEffectView? = nil
    
    var session: AVCaptureSession = AVCaptureSession()
    var device: AVCaptureDevice? = .default(for: .video)
    var input: AVCaptureDeviceInput? = nil
    var output: AVCaptureVideoDataOutput? = nil

    var bufferQueue: DispatchQueue = DispatchQueue(label: "com.antique.ColourCam.buffer")
    var sessionQueue: DispatchQueue = DispatchQueue(label: "com.antique.ColourCam.session")
    
    var colour: UIColor? = nil
    
    override func loadView() {
        view = CameraPreviewView()
        if let view = view as? CameraPreviewView, let videoPreviewLayer = view.videoPreviewLayer {
            videoPreviewLayer.session = session
            videoPreviewLayer.videoGravity = .resizeAspectFill
        }
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        
        let glassEffect: UIGlassEffect = UIGlassEffect(style: .regular)
        glassEffect.isInteractive = true
        
        tappableVisualEffectView = TappableVisualEffectView(effect: glassEffect)
        guard let tappableVisualEffectView else {
            return
        }
        tappableVisualEffectView.translatesAutoresizingMaskIntoConstraints = false
        tappableVisualEffectView.cornerConfiguration = .capsule()
        tappableVisualEffectView.didTap = {
            if let colour: UIColor = self.colour, let tabBarController: TabController = self.tabBarController as? TabController {
                if tabBarController.meshGradientColors.colours.count <= 9 {
                    withAnimation {
                        tabBarController.meshGradientColors.colours.append(Color(uiColor: colour))
                    }
                    
                    let enough: Bool = tabBarController.meshGradientColors.colours.count == 9 || (tabBarController.meshGradientColors.colours.count.isMultiple(of: 3) && tabBarController.meshGradientColors.colours.count > 9)
                    
                    if let tab: UITab = tabBarController.tabs.last {
                        tab.badgeValue = if enough {
                            "1"
                        } else {
                            nil
                        }
                    }
                } else {
                    UINotificationFeedbackGenerator(view: tappableVisualEffectView).notificationOccurred(.error)
                }
            }
            
            UINotificationFeedbackGenerator(view: tappableVisualEffectView).notificationOccurred(.success)
        }
        view.addSubview(tappableVisualEffectView)
        
        tappableVisualEffectView.bottom.constraint(equalTo: view.salg.bottom, constant: -20.0).isActive = true
        tappableVisualEffectView.centerX.constraint(equalTo: view.salg.centerX).isActive = true
        tappableVisualEffectView.width.constraint(equalToConstant: 90.0).isActive = true
        tappableVisualEffectView.height.constraint(equalTo: tappableVisualEffectView.salg.width).isActive = true
        
        guard let device else {
            return
        }
        
        sessionQueue.async {
            self.session.beginConfiguration()
            self.session.sessionPreset = .high

            do {
                try self.setupCaptureSessionInput(with: device)
            } catch {
                print(error.localizedDescription)
            }

            self.setupCaptureSessionOutput()

            self.session.commitConfiguration()
            self.session.startRunning()
        }

        NotificationCenter.default.addObserver(forName: UIDevice.orientationDidChangeNotification,
                                               object: nil, queue: .main) { notification in
            guard let orientation: UIDeviceOrientation = notification.object as? UIDeviceOrientation,
                  let view = self.view as? CameraPreviewView,
                  let videoPreviewLayer = view.videoPreviewLayer,
                  let connection = videoPreviewLayer.connection else {
                return
            }
            
            if #available(iOS 17, *) {
                let videoRotationAngle: AVCaptureDevice.RotationCoordinator = .init(device: device,
                                                                                    previewLayer: videoPreviewLayer)
                connection.videoRotationAngle = videoRotationAngle.videoRotationAngleForHorizonLevelCapture
            } else {
                connection.videoOrientation = AVCaptureVideoOrientation(rawValue: orientation.rawValue) ?? .portrait
            }
        }
    }
    
    func setupCaptureSessionInput(with device: AVCaptureDevice) throws {
        input = try AVCaptureDeviceInput(device: device)
        guard let input, session.canAddInput(input) else {
            return
        }
        
        session.addInput(input)
    }

    func setupCaptureSessionOutput() {
        output = AVCaptureVideoDataOutput()
        guard let output else {
            return
        }
        
        output.setSampleBufferDelegate(self, queue: self.bufferQueue)
        output.videoSettings = [
            kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA
        ]
        
        guard session.canAddOutput(output) else {
            return
        }
        
        session.addOutput(output)
    }
}

extension CameraController : AVCaptureVideoDataOutputSampleBufferDelegate {
    func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer,
                       from connection: AVCaptureConnection) {
        autoreleasepool {
            guard let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer), let colour = pixelBuffer.colour else {
                return
            }
            
            self.colour = colour
        }
    }
}
