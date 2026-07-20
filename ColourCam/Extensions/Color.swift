//
//  Color.swift
//  ColourCam
//
//  Created by Jarrod Norwell on 29/5/2026.
//

import SwiftUI
import UIKit

extension Color {
    var uiColor: UIColor {
        UIColor(self)
    }
    
    var seethrough: Color {
        opacity(1.0 / 3.0)
    }
}
