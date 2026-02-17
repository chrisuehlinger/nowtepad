import SwiftUI
import UIKit

struct PencilTouchInterceptorView: UIViewRepresentable {
    var onPencilTouch: (CGPoint) -> Void

    func makeUIView(context: Context) -> PencilInterceptorUIView {
        let view = PencilInterceptorUIView()
        view.onPencilTouch = onPencilTouch
        view.isMultipleTouchEnabled = true
        return view
    }

    func updateUIView(_ uiView: PencilInterceptorUIView, context: Context) {
        uiView.onPencilTouch = onPencilTouch
    }
}

class PencilInterceptorUIView: UIView {
    var onPencilTouch: ((CGPoint) -> Void)?

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first, touch.type == .pencil else {
            super.touchesBegan(touches, with: event)
            return
        }
        let location = touch.location(in: self)
        onPencilTouch?(location)
    }
}
