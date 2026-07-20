//
//  GradientController.swift
//  ColourCam
//
//  Created by Jarrod Norwell on 26/5/2026.
//

import ColourKit
import ConstraintKit
import FontKit
import OnboardingKit
import SwiftUI
import UIKit

class GradientController : UIViewController {
    override var prefersStatusBarHidden: Bool { true }
    
    var vibrancyVisualEffectView: UIVisualEffectView? = nil
    
    var label: UILabel? = nil
    
    var hostingController: UIHostingController = UIHostingController(rootView: MeshGradientView(colours: Colour.vibrantRainbow))
    
    var stackView: UIStackView? = nil
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        
        navigationItem.rightBarButtonItems = [
            UIBarButtonItem(image: UIImage(systemName: "photo.badge.arrow.down"), primaryAction: UIAction { action in
                let renderer: UIGraphicsImageRenderer = UIGraphicsImageRenderer(size: self.view.frame.size)
                let image: UIImage = renderer.image { context in
                    self.hostingController.view.drawHierarchy(in: self.view.frame, afterScreenUpdates: true)
                }
                
                UIImageWriteToSavedPhotosAlbum(image,
                                               self,
                                               #selector(self.image(_:didFinishSavingWithError:contextInfo:)),
                                               nil)
            }),
            UIBarButtonItem(image: UIImage(systemName: "list.bullet.rectangle"), menu: UIMenu(children: [
                UIDeferredMenuElement.uncached({ completion in
                    let children: [UIMenuElement] = if let tabBarController: TabController = self.tabBarController as? TabController {
                        tabBarController.meshGradientColors.colours.map(\.uiColor).enumerated().map { index, colour in
                                UIMenu(title: colour.hex, subtitle: colour.rgba, image: .init(systemName: "swatchpalette.fill")?
                                    .applyingSymbolConfiguration(.init(hierarchicalColor: colour)), children: [
                                        UIMenu(options: .displayInline, children: [
                                            UIAction(title: "Delete Colour", image: .init(systemName: "minus.circle"), attributes: .destructive) { _ in
                                                UINotificationFeedbackGenerator().notificationOccurred(.success)
                                                
                                                tabBarController.meshGradientColors.colours.remove(at: index)
                                                self.updateMeshGradientAndLabel()
                                            }
                                        ]),
                                        UIMenu(options: .displayInline, children: [
                                            UIAction(title: "Save Colour", image: .init(systemName: "arrow.down.circle")) { _ in
                                                UIImageWriteToSavedPhotosAlbum(colour.toImage(size: self.view.frame.size),
                                                                               self,
                                                                               #selector(self.image(_:didFinishSavingWithError:contextInfo:)),
                                                                               nil)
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
                    } else {
                        []
                    }
                    
                    completion(children)
                })
            ]))
        ]
        
        hostingController.view.translatesAutoresizingMaskIntoConstraints = false
        addChild(hostingController)
        view.insertSubview(hostingController.view, belowSubview: view)
        hostingController.didMove(toParent: self)
        
        hostingController.view.top.constraint(equalTo: view.top).isActive = true
        hostingController.view.left.constraint(equalTo: view.left).isActive = true
        hostingController.view.bottom.constraint(equalTo: view.bottom).isActive = true
        hostingController.view.right.constraint(equalTo: view.right).isActive = true
        
        let visualEffectView: UIVisualEffectView = UIVisualEffectView(effect: UIBlurEffect(style: .systemUltraThinMaterial))
        visualEffectView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(visualEffectView)
        
        visualEffectView.top.constraint(equalTo: view.top).isActive = true
        visualEffectView.left.constraint(equalTo: view.left).isActive = true
        visualEffectView.bottom.constraint(equalTo: view.bottom).isActive = true
        visualEffectView.right.constraint(equalTo: view.right).isActive = true
        
        vibrancyVisualEffectView = UIVisualEffectView(effect: UIVibrancyEffect(blurEffect: UIBlurEffect(style: .systemUltraThinMaterial)))
        guard let vibrancyVisualEffectView else {
            return
        }
        vibrancyVisualEffectView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(vibrancyVisualEffectView)
        
        vibrancyVisualEffectView.top.constraint(equalTo: view.top).isActive = true
        vibrancyVisualEffectView.left.constraint(equalTo: view.left).isActive = true
        vibrancyVisualEffectView.bottom.constraint(equalTo: view.bottom).isActive = true
        vibrancyVisualEffectView.right.constraint(equalTo: view.right).isActive = true
        
        label = UILabel()
        guard let label else {
            return
        }
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = UIFont.regular(from: .headline)
        label.numberOfLines = 2
        label.textAlignment = .center
        label.textColor = .white
        vibrancyVisualEffectView.contentView.addSubview(label)
        
        label.centerX.constraint(equalTo: vibrancyVisualEffectView.contentView.salg.centerX).isActive = true
        label.top.constraint(equalTo: vibrancyVisualEffectView.contentView.salg.top, constant: 20).isActive = true
        label.left.constraint(greaterThanOrEqualTo: vibrancyVisualEffectView.contentView.salg.left, constant: 20).isActive = true
        label.right.constraint(lessThanOrEqualTo: vibrancyVisualEffectView.contentView.salg.right, constant: -20).isActive = true
        
        
        let listButton: UIButton = UIButton.button(with: .configuration(.large, .capsule, UIImage(systemName: "list.bullet")), actions: ({ action in
            
        }, { action in
            
        }), UIMenu(children: [
            UIDeferredMenuElement.uncached({ completion in
                let children: [UIMenuElement] = if let tabBarController: TabController = self.tabBarController as? TabController {
                    tabBarController.meshGradientColors.colours.map(\.uiColor).enumerated().map { index, colour in
                            UIMenu(title: colour.hex, subtitle: colour.rgba, image: .init(systemName: "swatchpalette.fill")?
                                .applyingSymbolConfiguration(.init(hierarchicalColor: colour)), children: [
                                    UIMenu(options: .displayInline, children: [
                                        UIAction(title: "Delete Colour", image: .init(systemName: "minus.circle"), attributes: .destructive) { _ in
                                            UINotificationFeedbackGenerator().notificationOccurred(.success)
                                            
                                            tabBarController.meshGradientColors.colours.remove(at: index)
                                            self.updateMeshGradientAndLabel()
                                        }
                                    ]),
                                    UIMenu(options: .displayInline, children: [
                                        UIAction(title: "Save Colour", image: .init(systemName: "arrow.down.circle")) { _ in
                                            UIImageWriteToSavedPhotosAlbum(colour.toImage(size: self.view.frame.size),
                                                                           self,
                                                                           #selector(self.image(_:didFinishSavingWithError:contextInfo:)),
                                                                           nil)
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
                } else {
                    []
                }
                
                completion(children)
            })
        ]))
        listButton.width.constraint(equalTo: listButton.salg.height, multiplier: 3 / 2).isActive = true
        
        let saveButton: UIButton = UIButton.button(with: .configuration(.large, .capsule, UIImage(systemName: "arrow.down")), actions: ({ action in
            let renderer: UIGraphicsImageRenderer = UIGraphicsImageRenderer(size: self.view.frame.size)
            let image: UIImage = renderer.image { context in
                self.hostingController.view.drawHierarchy(in: self.view.frame, afterScreenUpdates: true)
            }
            
            UIImageWriteToSavedPhotosAlbum(image,
                                           self,
                                           #selector(self.image(_:didFinishSavingWithError:contextInfo:)),
                                           nil)
        }, { action in
            
        }))
        saveButton.width.constraint(equalTo: saveButton.salg.height, multiplier: 3 / 2).isActive = true
        
        stackView = UIStackView(arrangedSubviews: [
            listButton,
            saveButton
        ])
        guard let stackView: UIStackView else {
            return
        }
        stackView.translatesAutoresizingMaskIntoConstraints = false
        stackView.axis = .horizontal
        stackView.distribution = .equalSpacing
        stackView.spacing = 20.0
        view.addSubview(stackView)
        
        stackView.left.constraint(greaterThanOrEqualTo: view.salg.left, constant: 20).isActive = true
        stackView.right.constraint(lessThanOrEqualTo: view.salg.right, constant: -20).isActive = true
        stackView.bottom.constraint(equalTo: view.salg.bottom, constant: -20).isActive = true
        stackView.centerX.constraint(equalTo: view.salg.centerX).isActive = true
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        if let tabBarController, let tab = tabBarController.tabs.last {
            tab.badgeValue = nil
        }
        
        updateMeshGradientAndLabel()
    }
    
    func updateMeshGradientAndLabel() {
        guard let label: UILabel, let stackView: UIStackView else {
            return
        }
        
        if let tabBarController: TabController = tabBarController as? TabController {
            let steps: Int = IntExtension.steps(from: tabBarController.meshGradientColors.colours.count, to: 9)
            let nextMultiple: Int = IntExtension.toNextMultipleOf3(from: tabBarController.meshGradientColors.colours.count)
            
            let enough: Bool = tabBarController.meshGradientColors.colours.count == 9 || (tabBarController.meshGradientColors.colours.count.isMultiple(of: 3) && tabBarController.meshGradientColors.colours.count > 9)
            let remainingString: String? = if enough {
                nil
            } else if tabBarController.meshGradientColors.colours.count > 9 {
                "\(nextMultiple) More Colour\(nextMultiple == 1 ? "" : "s") Needed"
            } else {
                "\(steps) More Colour\(steps == 1 ? "" : "s") Needed"
            }
            
            hostingController.rootView = if enough {
                MeshGradientView(colours: tabBarController.meshGradientColors.colours)
            } else {
                MeshGradientView(colours: Colour.vibrantRainbow)
            }
            
            label.text = if tabBarController.meshGradientColors.colours.isEmpty {
                "No Colours Captured"
            } else {
                remainingString
            }
            
            stackView.isHidden = !enough
        }
    }
}

extension GradientController {
    @objc func image(_ image: UIImage, didFinishSavingWithError error: NSError?, contextInfo: UnsafeRawPointer) {
        UINotificationFeedbackGenerator().notificationOccurred(error == nil ? .success : .error)
        
        var title: String = "Saved Successfully"
        var message: String = "Image has been saved to the Photo Library successfully"
        
        if !error.isNil, let error {
            title = "Error"
            message = error.localizedDescription
        }
        
        let alertController: UIAlertController = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alertController.addAction(UIAlertAction(title: "Dismiss", style: .cancel))
        present(alertController, animated: true)
    }
}
