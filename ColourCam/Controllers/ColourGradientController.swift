//
//  ColourGradientController.swift
//  ColourCam
//
//  Created by Jarrod Norwell on 20/12/2025.
//

import ColourKit
import Foundation
import OnboardingKit
import SwiftUI
import UIKit

class ColourGradientController : UIViewController {
    var button: UIButton? = nil,
        shareButton: UIButton? = nil
    var meshGradientView: UIHostingController<MeshGradientView>? = nil
    
    var colour: UIColor? = nil
    var colours: [UIColor]? = nil
    init(_ colour: UIColor? = nil) {
        self.colour = colour
        super.init(nibName: nil, bundle: nil)
    }
    
    init(_ colours: [UIColor]? = nil) {
        self.colours = colours
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.leadingItemGroups = [
            .init(barButtonItems: [
                .init(image: .init(systemName: "xmark.circle"), primaryAction: .init(handler: { _ in
                    self.dismiss(animated: true)
                })),
                .init(image: .init(systemName: "arrow.down.circle"), primaryAction: .init(handler: { _ in
                    guard let meshGradientView = self.meshGradientView else {
                        return
                    }
                    
                    let renderer = UIGraphicsImageRenderer(size: meshGradientView.view.frame.size)
                    let image = renderer.image { ctx in
                        meshGradientView.view.drawHierarchy(in: meshGradientView.view.frame, afterScreenUpdates: true)
                    }
                    
                    UIImageWriteToSavedPhotosAlbum(image, self, #selector(self.image(_:didFinishSavingWithError:contextInfo:)), nil)
                }))
            ], representativeItem: nil)
        ]
        
        view.backgroundColor = .systemBackground
        if let colour {
            view.backgroundColor = colour
        } else if let colours {
            meshGradientView = .init(rootView: MeshGradientView(colours: colours.map { Colour(uiColor: $0) }))
            guard let meshGradientView else {
                return
            }
            meshGradientView.view.translatesAutoresizingMaskIntoConstraints = false
            addChild(meshGradientView)
            view.addSubview(meshGradientView.view)
            meshGradientView.didMove(toParent: self)
            
            meshGradientView.view.topAnchor.constraint(equalTo: view.topAnchor).isActive = true
            meshGradientView.view.leadingAnchor.constraint(equalTo: view.leadingAnchor).isActive = true
            meshGradientView.view.bottomAnchor.constraint(equalTo: view.bottomAnchor).isActive = true
            meshGradientView.view.trailingAnchor.constraint(equalTo: view.trailingAnchor).isActive = true
        }
    }
    
    override var prefersStatusBarHidden: Bool { true }
    
    @objc func image(_ image: UIImage, didFinishSavingWithError error: NSError?, contextInfo: UnsafeRawPointer) {
        UINotificationFeedbackGenerator().notificationOccurred(error == nil ? .success : .error)
        
        guard let error else {
            return
        }
        
        let alertController: UIAlertController = .init(title: "Gradient Failed to Save", message: error.localizedDescription, preferredStyle: .alert)
        alertController.addAction(.init(title: "Dismiss", style: .cancel))
        present(alertController, animated: true)
    }
}
