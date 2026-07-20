//
//  Int.swift
//  ColourCam
//
//  Created by Jarrod Norwell on 26/5/2026.
//

import Foundation

struct IntExtension {
    static func toNextMultipleOf3(from n: Int) -> Int {
        let remainder = n % 3
        return remainder == 0 ? 0 : 3 - remainder
    }
    
    static func nextMultipleOf3(from n: Int) -> Int {
        let remainder = n % 3
        return remainder == 0 ? n : n + (3 - remainder)
    }
    
    static func steps(from start: Int, to target: Int) -> Int {
        max(0, target - start)
    }
}
