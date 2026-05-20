//
//  ViewController.swift
//  ColourCam
//
//  Created by Jarrod Norwell on 16/12/2025.
//

import AVFoundation
import ColourKit
import CoreMotion
import UIKit

class ViewController : UIViewController {
    var session: AVCaptureSession = AVCaptureSession()
    var device: AVCaptureDevice? = .default(for: .video)
    var input: AVCaptureDeviceInput? = nil
    var output: AVCaptureVideoDataOutput? = nil

    var bufferQueue: DispatchQueue = DispatchQueue(label: "com.antique.ColourCam.buffer")
    var sessionQueue: DispatchQueue = DispatchQueue(label: "com.antique.ColourCam.session")
    
    var capture: Bool = false
    var colour: UIColour = .label
    var colours: [UIColour] = []
    
    var button: UIButton? = nil
    var secondaryButton: UIButton? = nil
    
    var motionManager: CMMotionManager = CMMotionManager()

    var secondaryCenterXConstraint: NSLayoutConstraint!
    var secondaryCenterYConstraint: NSLayoutConstraint!

    var orbitRadius: CGFloat = 50
    var topStartAngle: Double = -.pi / 2
    
    var previousYaw: Double = 0
    var filteredRadius: CGFloat = 80
    
    let baseRadius: CGFloat = 80
    let maxRadiusBoost: CGFloat = 30
    let radiusSmoothing: CGFloat = 0.15
    
    override func loadView() {
        view = CameraPreviewView()
        if let view = view as? CameraPreviewView, let videoPreviewLayer = view.videoPreviewLayer {
            videoPreviewLayer.session = session
            videoPreviewLayer.videoGravity = .resizeAspectFill
        }
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        guard let device else {
            return
        }
        
        let effect: UIGlassContainerEffect = UIGlassContainerEffect()
        effect.spacing = 20
        
        let visualEffectView: UIVisualEffectView = UIVisualEffectView(effect: effect)
        visualEffectView.translatesAutoresizingMaskIntoConstraints = false
        visualEffectView.cornerConfiguration = .corners(radius: .containerConcentric())
        view.addSubview(visualEffectView)
        
        visualEffectView.topAnchor.constraint(equalTo: view.topAnchor).isActive = true
        visualEffectView.leadingAnchor.constraint(equalTo: view.leadingAnchor).isActive = true
        visualEffectView.bottomAnchor.constraint(equalTo: view.bottomAnchor).isActive = true
        visualEffectView.trailingAnchor.constraint(equalTo: view.trailingAnchor).isActive = true
        
        let pointerVisualEffectView: UIVisualEffectView = UIVisualEffectView(effect: UIGlassEffect(style: .regular))
        pointerVisualEffectView.translatesAutoresizingMaskIntoConstraints = false
        pointerVisualEffectView.cornerConfiguration = .capsule()
        view.addSubview(pointerVisualEffectView)
        
        pointerVisualEffectView.centerXAnchor.constraint(equalTo: view.centerXAnchor).isActive = true
        pointerVisualEffectView.centerYAnchor.constraint(equalTo: view.centerYAnchor).isActive = true
        pointerVisualEffectView.widthAnchor.constraint(equalToConstant: 8).isActive = true
        pointerVisualEffectView.heightAnchor.constraint(equalToConstant: 8).isActive = true
        
        var configuration: UIButton.Configuration = UIButton.Configuration.prominentGlass()
        configuration.baseBackgroundColor = .clear
        configuration.buttonSize = .large
        configuration.contentInsets = NSDirectionalEdgeInsets(top: 16, leading: 16, bottom: 16, trailing: 16)
        configuration.cornerStyle = .capsule
        configuration.image = UIImage(systemName: "circle.fill")?
            .applyingSymbolConfiguration(UIImage.SymbolConfiguration(font: UIFont.preferredFont(forTextStyle: .extraLargeTitle)))
        
        button = UIButton(configuration: configuration, primaryAction: UIAction { _ in
            self.capture = true
        })
        guard let button else {
            return
        }
        button.translatesAutoresizingMaskIntoConstraints = false
        button.configurationUpdateHandler = { button in
            guard var configuration: UIButton.Configuration = button.configuration else {
                return
            }
            
            configuration.baseBackgroundColor = .clear
            configuration.baseForegroundColor = self.colour
            
            button.configuration = configuration
        }
        visualEffectView.contentView.addSubview(button)
        
        button.bottomAnchor.constraint(equalTo: visualEffectView.contentView.safeAreaLayoutGuide.bottomAnchor,
                                              constant: -20).isActive = true
        button.centerXAnchor.constraint(equalTo: visualEffectView.contentView.safeAreaLayoutGuide.centerXAnchor).isActive = true
        
        var secondaryConfiguration: UIButton.Configuration = UIButton.Configuration.prominentGlass()
        secondaryConfiguration.buttonSize = .medium
        secondaryConfiguration.cornerStyle = .capsule
        secondaryConfiguration.image = UIImage(systemName: "9.circle.fill")
        // secondaryConfiguration.title = "9"
        
        secondaryButton = UIButton(configuration: secondaryConfiguration)
        guard let secondaryButton else {
            return
        }
        secondaryButton.translatesAutoresizingMaskIntoConstraints = false
        secondaryButton.configurationUpdateHandler = { button in
            guard var configuration: UIButton.Configuration = button.configuration else {
                return
            }
            
            configuration.baseBackgroundColor = .clear
            configuration.baseForegroundColor = self.colour
            if self.colours.count < 9 {
                configuration.image = UIImage(systemName: "\(9 - self.colours.count).circle.fill")
                // configuration.title = "\(9 - self.colours.count)"
            } else {
                configuration.image = UIImage(systemName: "ellipsis.circle.fill")
                // configuration.title = nil
            }
            
            button.configuration = configuration
        }
        secondaryButton.menu = .init(children: [
            UIDeferredMenuElement.uncached { completion in
                var children: [UIMenuElement] = self.colours.enumerated().map { index, colour in
                        UIMenu(title: colour.hex, subtitle: colour.rgba, image: .init(systemName: "swatchpalette.fill")?
                            .applyingSymbolConfiguration(.init(hierarchicalColor: colour)), children: [
                                UIMenu(options: .displayInline, children: [
                                    UIAction(title: "Delete Colour", image: .init(systemName: "minus.circle"), attributes: .destructive) { _ in
                                        UINotificationFeedbackGenerator().notificationOccurred(.success)
                                        
                                        self.colours.remove(at: index)
                                        secondaryButton.setNeedsUpdateConfiguration()
                                    }
                                ]),
                                UIMenu(options: .displayInline, children: [
                                    UIAction(title: "Show Colour", image: .init(systemName: "arrow.up.right.circle")) { _ in
                                        let viewController: UIViewController = .init()
                                        viewController.view.backgroundColor = colour
                                        viewController.navigationItem.leftBarButtonItem = .init(systemItem: .close,
                                                                                                primaryAction: .init(handler: { _ in
                                            viewController.dismiss(animated: true)
                                        }))
                                        
                                        let navigationController: UINavigationController = .init(rootViewController: viewController)
                                        navigationController.modalPresentationStyle = .fullScreen
                                        
                                        self.present(navigationController, animated: true)
                                    },
                                    UIAction(title: "Save Colour", image: .init(systemName: "arrow.down.circle")) { _ in
                                        guard let window = self.view.window, let windowScene = window.windowScene else {
                                            return
                                        }
                                        
                                        UIImageWriteToSavedPhotosAlbum(UIImage.from(color: colour, size: windowScene.screen.nativeBounds.size),
                                                                       self, #selector(self.image(_:didFinishSavingWithError:contextInfo:)), nil)
                                    }
                                ]),
                                UIMenu(options: .displayInline, children: [
                                    UIAction(title: "Copy RGBA", image: .init(systemName: "numbers")) { action in
                                        UINotificationFeedbackGenerator().notificationOccurred(.success)
                                        UIPasteboard.general.string = colour.rgba
                                    },
                                    UIAction(title: "Copy HEX", image: .init(systemName: "number")) { _ in
                                        UINotificationFeedbackGenerator().notificationOccurred(.success)
                                        UIPasteboard.general.string = colour.hex
                                    }
                                ])
                            ])
                }
                
                if !self.colours.isEmpty {
                    children.append(UIMenu(options: .displayInline, children: [
                        UIAction(title: "Clear All", image: UIImage(systemName: "trash"), attributes: .destructive, handler: { _ in
                            self.colours.removeAll()
                            secondaryButton.setNeedsUpdateConfiguration()
                        })
                    ]))
                }
                
                let elements: [UIMenu] = [
                    .init(options: .displayInline, children: [
                        UIDeferredMenuElement.uncached { completion in
                            func toNextMultipleOf3(from n: Int) -> Int {
                                let remainder = n % 3
                                return remainder == 0 ? 0 : 3 - remainder
                            }
                            
                            func nextMultipleOf3(from n: Int) -> Int {
                                let remainder = n % 3
                                return remainder == 0 ? n : n + (3 - remainder)
                            }
                            
                            func steps(from start: Int, to target: Int) -> Int {
                                max(0, target - start)
                            }
                            
                            let steps: Int = steps(from: self.colours.count, to: 9)
                            let nextMultiple: Int = toNextMultipleOf3(from: self.colours.count)
                            
                            let enough: Bool = self.colours.count == 9 || (self.colours.count.isMultiple(of: 3) && self.colours.count > 9)
                            let count: String? = if enough {
                                nil
                            } else if self.colours.count > 9 {
                                "\(nextMultiple) colour\(nextMultiple == 1 ? "" : "s") required"
                            } else {
                                "\(steps) colour\(steps == 1 ? "" : "s") required"
                            }
                            
                            let elements: [UIAction] = [
                                UIAction(title: "Show Gradient", subtitle: count, image: .init(systemName: "arrow.up.right.circle"),
                                         attributes: enough ? [] : .disabled, handler: { _ in
                                    let coloursController: ColourGradientController = .init(self.colours.trimmed(to: 3))
                                    let navigationController: UINavigationController = .init(rootViewController: coloursController)
                                    navigationController.modalPresentationStyle = .fullScreen
                                    self.present(navigationController, animated: true)
                                })
                            ]
                            
                            completion(elements)
                        }
                    ]),
                    .init(title: "Colours", image: .init(systemName: "swatchpalette"), children: children)
                ]
                
                completion(elements)
            }
        ])
        secondaryButton.showsMenuAsPrimaryAction = true
        visualEffectView.contentView.addSubview(secondaryButton)
        
        secondaryCenterXConstraint = secondaryButton.centerXAnchor.constraint(equalTo: button.centerXAnchor)
        secondaryCenterYConstraint = secondaryButton.centerYAnchor.constraint(equalTo: button.centerYAnchor)

        secondaryCenterXConstraint.isActive = true
        secondaryCenterYConstraint.isActive = true
        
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
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        startMotionUpdates()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        motionManager.stopDeviceMotionUpdates()
    }
    
    override var prefersHomeIndicatorAutoHidden: Bool { true }
    override var prefersStatusBarHidden: Bool { true }
    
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
    
    func startMotionUpdates() {
        guard motionManager.isDeviceMotionAvailable else { return }

        motionManager.deviceMotionUpdateInterval = 1.0 / 60.0

        // MARK: – Tunables
        let yawSensitivity: Double = 0.8       // higher = more rotation per device turn
        let baseRadius: CGFloat = 40
        let maxRadiusBoost: CGFloat = 40
        let radiusSmoothing: CGFloat = 0.15
        let layoutAnimationDuration: TimeInterval = 0.12
        let snapThreshold: Double = .pi / 4    // ~45° snap range

        // MARK: – Snap state
        var lastSnapAngle: Double = topStartAngle

        motionManager.startDeviceMotionUpdates(to: .main) { [weak self] motion, _ in
            guard let self, let motion else { return }

            // ------------------------
            // YAW → ORBIT ANGLE
            // ------------------------
            let rawYaw = motion.attitude.yaw
            let orbitYaw = rawYaw * yawSensitivity

            // Compute candidate angle relative to topStartAngle
            var angle = self.topStartAngle + orbitYaw

            // ------------------------
            // SNAP TO TOP / LEFT / RIGHT
            // ------------------------
            let topAngle = self.topStartAngle
            let rightAngle = self.topStartAngle + .pi / 2
            let leftAngle = self.topStartAngle - .pi / 2

            func normalizedAngle(_ angle: Double) -> Double {
                var a = angle
                while a > .pi { a -= 2 * .pi }
                while a < -.pi { a += 2 * .pi }
                return a
            }

            func angularDistance(_ a: Double, _ b: Double) -> Double {
                abs(normalizedAngle(a - b))
            }

            // Find the closest snap
            let distances = [
                (topAngle, angularDistance(angle, topAngle)),
                (rightAngle, angularDistance(angle, rightAngle)),
                (leftAngle, angularDistance(angle, leftAngle))
            ]

            var currentSnap: Double = lastSnapAngle
            if let closest = distances.min(by: { $0.1 < $1.1 }),
               closest.1 < snapThreshold {
                if closest.0 != lastSnapAngle {
                    lastSnapAngle = closest.0
                }
                angle = lastSnapAngle
                currentSnap = lastSnapAngle
            }

            // ------------------------
            // PITCH → ORBIT RADIUS
            // ------------------------
            let rawPitch = motion.attitude.pitch
            let normalizedPitch = min(max(abs(rawPitch) / (.pi / 4), 0), 1)
            let targetRadius = baseRadius + (CGFloat(normalizedPitch) * maxRadiusBoost)

            self.filteredRadius += (targetRadius - self.filteredRadius) * radiusSmoothing

            // ------------------------
            // POSITION (Auto Layout)
            // ------------------------
            let x = cos(angle) * self.filteredRadius
            let y = sin(angle) * self.filteredRadius

            self.secondaryCenterXConstraint.constant = x
            self.secondaryCenterYConstraint.constant = y

            UIView.animate(withDuration: layoutAnimationDuration,
                           delay: 0,
                           options: [.curveEaseOut, .allowUserInteraction]) {
                self.view.layoutIfNeeded()
            }
            
            // ------------------------
            // ROTATE BUTTON TO FACE UP
            // ------------------------
            var rotation: CGFloat = 0
            if currentSnap == rightAngle {
                rotation = .pi / 2   // rotate left 90° so button faces up
            } else if currentSnap == leftAngle {
                rotation = -.pi / 2    // rotate right 90° so button faces up
            }
            
            if let secondaryButton = self.secondaryButton {
                secondaryButton.transform = CGAffineTransform(rotationAngle: rotation)
            }
        }
    }
    
    @objc func image(_ image: UIImage, didFinishSavingWithError error: NSError?, contextInfo: UnsafeRawPointer) {
        UINotificationFeedbackGenerator().notificationOccurred(error == nil ? .success : .error)
        
        guard let error else {
            return
        }
        
        let alertController: UIAlertController = .init(title: "Colour Failed to Save", message: error.localizedDescription, preferredStyle: .alert)
        alertController.addAction(.init(title: "Dismiss", style: .cancel))
        present(alertController, animated: true)
    }
}

extension ViewController : AVCaptureVideoDataOutputSampleBufferDelegate {
    func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer,
                       from connection: AVCaptureConnection) {
        guard let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer), let colour = pixelBuffer.colour else {
            return
        }
        
        self.colour = colour
        
        guard let button, let secondaryButton else {
            return
        }
        
        Task {
            button.setNeedsUpdateConfiguration()
            secondaryButton.setNeedsUpdateConfiguration()
        }
        
        guard capture, colours.count < 9 else {
            capture = false
            return
        }
        
        capture = false
        colours.append(colour)
        
        UINotificationFeedbackGenerator(view: button).notificationOccurred(.success)
        Task {
            secondaryButton.setNeedsUpdateConfiguration()
        }
    }
}
