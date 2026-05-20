//
//  CameraAccess.swift
//  ColourCam
//
//  Created by Jarrod Norwell on 17/12/2025.
//

import AVKit

actor CameraAccess {
    var authorised: Bool = false
    var status: AVAuthorizationStatus = .notDetermined
    
    func checkAuthorisationStatus() async {
        await withCheckedContinuation { continuation in
            status = AVCaptureDevice.authorizationStatus(for: .video)
            authorised = status == .authorized
            continuation.resume()
        }
    }
    
    func authorise() async -> Bool {
        authorised = await AVCaptureDevice.requestAccess(for: .video)
        return authorised
    }
}
