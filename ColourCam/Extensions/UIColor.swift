//
//  UIColor.swift
//  ColourCam
//
//  Created by Jarrod Norwell on 29/5/2026.
//

import UIKit

extension UIColor {
    static func fromHex(_ rgba: UInt32) -> UIColor {
        return UIColor(
            red: CGFloat((Float((rgba & 0xff0000) >> 16)) / 255.0),
            green: CGFloat((Float((rgba & 0x00ff00) >> 8)) / 255.0),
            blue: CGFloat((Float((rgba & 0x0000ff) >> 0)) / 255.0),
            alpha: 1.0)
    }
    
    func toImage(size: CGSize) -> UIImage {
        let renderer: UIGraphicsImageRenderer = UIGraphicsImageRenderer(size: size)
        return renderer.image { context in
            setFill()
            context.fill(CGRect(origin: .zero, size: size))
        }
    }
    
    var hex: String {
        let components = cgColor.components
        let r: CGFloat = components?[0] ?? 0.0
        let g: CGFloat = components?[1] ?? 0.0
        let b: CGFloat = components?[2] ?? 0.0
        
        return .init(format: "#%02lX%02lX%02lX",
                     lroundf(Float(r * 255)),
                     lroundf(Float(g * 255)),
                     lroundf(Float(b * 255)))
    }
    
    var rgba: String {
        var r: CGFloat = 0
        var g: CGFloat = 0
        var b: CGFloat = 0
        var a: CGFloat = 0

        getRed(&r, green: &g, blue: &b, alpha: &a)
        r *= 255
        g *= 255
        b *= 255
        a *= 255
        return "\(Int(r)) \(Int(g)) \(Int(b)) \(Int(a))"
    }
}
