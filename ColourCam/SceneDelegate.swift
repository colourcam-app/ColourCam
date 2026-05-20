//
//  SceneDelegate.swift
//  ColourCam
//
//  Created by Jarrod Norwell on 16/12/2025.
//

import ColourKit
import FontKit
import OnboardingKit
import SwiftUI
import UIKit

class SceneDelegate : UIResponder, UIWindowSceneDelegate {
    var window: UIWindow? = nil
    
    var onboardingModel: OnboardingModel = OnboardingModel()

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        guard let windowScene = scene as? UIWindowScene else {
            return
        }
        
        Task {
            await onboardingModel.cameraAccess.checkAuthorisationStatus()
            UserDefaults.standard.set(await onboardingModel.cameraAccess.authorised,
                                      forKey: "colourcam.3.0.1.cameraAccessGranted")
            
            let cameraAccessGranted: Bool = UserDefaults.standard.bool(forKey: "colourcam.3.0.1.cameraAccessGranted")
            let onboardingComplete: Bool = UserDefaults.standard.bool(forKey: "colourcam.3.0.1.onboardingComplete")
            
            window = UIWindow(windowScene: windowScene)
            guard let window else {
                return
            }
            
            window.rootViewController = if cameraAccessGranted && onboardingComplete {
                ViewController()
            } else {
                controller(onboardingModel, cameraAccessGranted, onboardingComplete)
            }
            
            window.makeKeyAndVisible()
        }
    }

    func sceneDidDisconnect(_ scene: UIScene) { }

    func sceneDidBecomeActive(_ scene: UIScene) { }

    func sceneWillResignActive(_ scene: UIScene) { }

    func sceneWillEnterForeground(_ scene: UIScene) { }

    func sceneDidEnterBackground(_ scene: UIScene) { }
    
    func controller(_ onboardingModel: OnboardingModel, _ cameraAccessGranted: Bool, _ onboardingComplete: Bool) -> UIViewController {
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
            
            return OBController(configuration: configuration)
        }
        
        var onboardingController: OBController {
            let image: UIImage? = UIImage(systemName: "lightspectrum.horizontal")
            
            let textConfiguration: LabelConfiguration = LabelConfiguration(alignment: .center,
                                                                           color: .label,
                                                                           font: UIFont.regular(from: .extraLargeTitle),
                                                                           text: "ColourCam")
            
            let secondaryTextConfiguration: LabelConfiguration = LabelConfiguration(alignment: .center,
                                                                                    color: .secondaryLabel,
                                                                                    font: UIFont.regular(from: .body),
                                                                                    text: "Capture colour information from the environment around you in real-time")
            
            let tertiaryTextConfiguration: LabelConfiguration = LabelConfiguration(alignment: .center,
                                                                                   color: .tertiaryLabel,
                                                                                   font: UIFont.regular(from: .callout),
                                                                                   text: "Developed by Jarrod Norwell\nLicensed under GPLv3")
            
            let buttons: [(UIButton.Configuration, @MainActor (UIViewController) async -> Void)] = [
                (UIButton.Configuration.glassConfiguration(.large, .capsule, nil, "Continue"), { controller in
                    await self.onboardingModel.camera(controller: controller)
                })
            ]
            
            let configuration: OBControllerConfiguration = OBControllerConfiguration(image: image,
                                                                                     textConfiguration: textConfiguration,
                                                                                     secondaryConfiguration: secondaryTextConfiguration,
                                                                                     tertiaryConfiguration: tertiaryTextConfiguration,
                                                                                     buttons: buttons, colors: Colour.vibrantBlues)
            
            return OBController(configuration: configuration)
        }
        
        return if !cameraAccessGranted && onboardingComplete {
            settingsController
        } else {
            onboardingController
        }
    }
}
