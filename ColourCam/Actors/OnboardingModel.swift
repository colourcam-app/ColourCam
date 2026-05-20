//
//  OnboardingModel.swift
//  ColourCam
//
//  Created by Jarrod Norwell on 17/12/2025.
//

import ColourKit
import FontKit
import OnboardingKit
import SwiftUI
import UIKit

actor OnboardingModel {
    var cameraAccess: CameraAccess = CameraAccess()
    
    @MainActor func camera(controller: UIViewController) async {
        var cameraController: OBController {
            let image: UIImage? = UIImage(systemName: "camera.fill")
            
            let textConfiguration: LabelConfiguration = LabelConfiguration(alignment: .center,
                                                                           color: .label,
                                                                           font: UIFont.regular(from: .extraLargeTitle),
                                                                           text: "Camera")
            
            let secondaryTextConfiguration: LabelConfiguration = LabelConfiguration(alignment: .center,
                                                                                    color: .secondaryLabel,
                                                                                    font: UIFont.regular(from: .body),
                                                                                    text: "ColourCam requires access to the Camera to capture colour information from the environment")
            
            let buttons: [(UIButton.Configuration, @MainActor (UIViewController) async -> Void)] = [
                (UIButton.Configuration.glassConfiguration(.large, .capsule, nil, "Allow Access"), { controller in
                    let result: Bool = await self.cameraAccess.authorise()
                    
                    UserDefaults.standard.set(result,
                                              forKey: "colourcam.3.0.1.cameraAccessGranted")
                    UserDefaults.standard.set(true,
                                              forKey: "colourcam.3.0.1.onboardingComplete")
                    
                    if result {
                        DispatchQueue.main.async {
                            let viewController: ViewController = ViewController()
                            viewController.modalPresentationStyle = .fullScreen
                            controller.present(viewController, animated: true)
                        }
                    } else {
                        await self.settings(controller: controller)
                    }
                })
            ]
            
            let configuration: OBControllerConfiguration = OBControllerConfiguration(image: image,
                                                                                     textConfiguration: textConfiguration,
                                                                                     secondaryConfiguration: secondaryTextConfiguration,
                                                                                     tertiaryConfiguration: nil,
                                                                                     buttons: buttons, colors: Colour.vibrantBlues)
            
            let obController: OBController = OBController(configuration: configuration)
            obController.modalPresentationStyle = .fullScreen
            return obController
        }
        
        controller.present(cameraController, animated: true)
    }
    
    @MainActor func settings(controller: UIViewController) async {
        var settingsController: OBController {
            let image: UIImage? = UIImage(systemName: "gearshape.fill")
            
            let textConfiguration: LabelConfiguration = LabelConfiguration(alignment: .center,
                                                                           color: .label,
                                                                           font: UIFont.regular(from: .extraLargeTitle),
                                                                           text: "Access Denied")
            
            let secondaryTextConfiguration: LabelConfiguration = LabelConfiguration(alignment: .center,
                                                                                    color: .secondaryLabel,
                                                                                    font: UIFont.regular(from: .body),
                                                                                    text: "Access to the Camera has been denied and ColourCam cannot function without it. Please go to the Settings app to allow access")
            
            let buttons: [(UIButton.Configuration, @MainActor (UIViewController) async -> Void)] = [
                (UIButton.Configuration.glassConfiguration(.large, .capsule, nil, "Open Settings"), { controller in
                    guard let url: URL = URL(string: UIApplication.openSettingsURLString),
                          UIApplication.shared.canOpenURL(url) else {
                        return
                    }
                    
                    UIApplication.shared.open(url)
                })
            ]
            
            let configuration: OBControllerConfiguration = OBControllerConfiguration(image: image,
                                                                                     textConfiguration: textConfiguration,
                                                                                     secondaryConfiguration: secondaryTextConfiguration,
                                                                                     tertiaryConfiguration: nil,
                                                                                     buttons: buttons, colors: Colour.vibrantReds)
            
            let obController: OBController = OBController(configuration: configuration)
            obController.modalPresentationStyle = .fullScreen
            return obController
        }
        
        controller.present(settingsController, animated: true)
    }
}
