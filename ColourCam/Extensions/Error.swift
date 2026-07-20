//
//  Error.swift
//  ColourCam
//
//  Created by Jarrod Norwell on 29/5/2026.
//

import Foundation

extension Optional<Error> {
    var isNil: Bool {
        self == nil
    }
}

extension Optional<NSError> {
    var isNil: Bool {
        self == nil
    }
}
