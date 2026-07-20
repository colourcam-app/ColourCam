//
//  OnMainThread.swift
//  ColourCam
//
//  Created by Jarrod Norwell on 16/7/2026.
//

import Foundation

func onMainThread(handler: @escaping @Sendable () -> Void) {
    DispatchQueue.main.async {
        handler()
    }
}
