//
//  TabController.swift
//  ColourCam
//
//  Created by Jarrod Norwell on 26/5/2026.
//

import ColourKit
import UIKit

class TabController : UITabBarController {
    var meshGradientColors: MeshGradientColorsModel = MeshGradientColorsModel()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        tabs = [
            UITab(title: "Camera", image: UIImage(systemName: "camera"), identifier: "camera") { tab in
                CameraController()
            },
            UITab(title: "Gradient", image: UIImage(systemName: "line.3.crossed.swirl.circle.fill"), identifier: "gradient") { tab in
                GradientController()
            }
        ]
        view.backgroundColor = .systemBackground
    }
}
