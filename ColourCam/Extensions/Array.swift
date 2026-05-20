//
//  Array.swift
//  ColourCam
//
//  Created by Jarrod Norwell on 20/12/2025.
//

import Foundation
import UIKit

extension Array where Element == UIColor {
    func trimmed(to multiple: Int) -> [Element] {
        guard !isEmpty, multiple > 0 else {
            return []
        }
        
        let remainder = count % multiple
        return if remainder == 0 {
            self
        } else {
            Array(self.dropLast(remainder))
        }
    }
}
