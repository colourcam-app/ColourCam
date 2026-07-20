//
//  TappableVisualEffectView.swift
//  ColourCam
//
//  Created by Jarrod Norwell on 29/5/2026.
//

import UIKit

class TappableVisualEffectView : UIVisualEffectView {
    var didTap: (() -> Void)? = nil
    
    override init(effect: UIVisualEffect?) {
        super.init(effect: effect)
        
        let gesture: UILongPressGestureRecognizer = UILongPressGestureRecognizer(target: self, action: #selector(gesture(_:)))
        gesture.allowableMovement = 10.0
        gesture.minimumPressDuration = 0.01
        addGestureRecognizer(gesture)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    var didDrag: Bool = false
    @objc func gesture(_ gesture: UILongPressGestureRecognizer) {
        switch gesture.state {
        case .changed:
            didDrag = true
        case .ended:
            if !didDrag {
                didTap?()
            }
            
            didDrag = false
        default:
            break
        }
    }
}
