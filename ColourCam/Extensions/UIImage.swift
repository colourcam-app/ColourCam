//
//  UIImage.swift
//  ColourCam
//
//  Created by Jarrod Norwell on 20/12/2025.
//

import Foundation
import UIKit

extension UIImage {
    static func from(color: UIColor, size: CGSize) -> UIImage {
        let renderer: UIGraphicsImageRenderer = .init(size: size)
        return renderer.image { context in
            color.setFill()
            context.fill(.init(origin: .zero, size: size))
        }
    }
}
