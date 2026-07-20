//
//  OnboardingModel.swift
//  Fuely
//
//  Created by Jarrod Norwell on 21/5/2026.
//

import ColourKit
import CoreLocation
import FontKit
import OnboardingKit
import SwiftUI
import UIKit

actor OnboardingModel {
    var cameraAccess: CameraAccess = CameraAccess()
    
    func camera(controller: UIViewController) async {
        var cameraController: OBController {
            let textConfiguration: LabelConfiguration = LabelConfiguration(alignment: .center,
                                                                           color: .label,
                                                                           font: UIFont.regular(from: .extraLargeTitle),
                                                                           text: "Camera")
            
            let secondaryTextConfiguration: LabelConfiguration = LabelConfiguration(alignment: .center,
                                                                                    color: .secondaryLabel,
                                                                                    font: UIFont.regular(from: .body),
                                                                                    text: "ColourCam needs access to your Camera to capture snapshots of colour from the environment")
            
            let buttons: [(UIButton.Configuration, @MainActor (UIViewController) async -> Void)] = [
                (UIButton.Configuration.configuration(.large, .capsule, nil, "Continue"), { controller in
                    let result: Bool = await self.cameraAccess.authorise()
                    
                    UserDefaults.standard.set(result, forKey: "colourcam.cameraAccessGranted")
                    UserDefaults.standard.set(true, forKey: "colourcam.onboardingComplete")
                    
                    if result {
                        onMainThread {
                            let tabController: TabController = TabController()
                            tabController.modalPresentationStyle = .fullScreen
                            controller.present(tabController, animated: true)
                        }
                    } else {
                        await self.settings(controller: controller)
                    }
                })
            ]
            
            let configuration: OBControllerConfiguration = OBControllerConfiguration(image: UIImage(systemName: "camera.fill"),
                                                                                     textConfiguration: textConfiguration,
                                                                                     secondaryConfiguration: secondaryTextConfiguration,
                                                                                     tertiaryConfiguration: nil,
                                                                                     buttons: buttons, colors: Colour.vibrantGreens)
            
            let obController: OBController = OBController(configuration: configuration)
            obController.modalPresentationStyle = .fullScreen
            return obController
        }
        
        await controller.present(cameraController, animated: true)
    }
    
    func settings(controller: UIViewController) async {
        var settingsController: OBController {
            let image: UIImage? = UIImage(systemName: "gearshape.fill")
            
            let textConfiguration: LabelConfiguration = LabelConfiguration(alignment: .center,
                                                                           color: .label,
                                                                           font: UIFont.regular(from: .extraLargeTitle),
                                                                           text: "Access Denied")
            
            let secondaryTextConfiguration: LabelConfiguration = LabelConfiguration(alignment: .center,
                                                                                    color: .secondaryLabel,
                                                                                    font: UIFont.regular(from: .body),
                                                                                    text: "Access to Camera has been denied and ColourCam cannot function without it. Please go to the Settings app to allow access")
            
            let buttons: [(UIButton.Configuration, @MainActor (UIViewController) async -> Void)] = [
                (UIButton.Configuration.configuration(.large, .capsule, nil, "Open Settings"), { controller in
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
        
        await controller.present(settingsController, animated: true)
    }
}
