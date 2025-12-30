import SwiftUI
import React

/// SwiftUI wrapper for RCTRootView
struct RNContainerView: UIViewRepresentable {

    func makeUIView(context: Context) -> UIView {
        guard let bridge = (UIApplication.shared.delegate as? AppDelegate)?.bridge else {
            let errorView = UIView()
            errorView.backgroundColor = .systemRed
            return errorView
        }

        let rootView = RCTRootView(
            bridge: bridge,
            moduleName: "DynamicRNRenderer",
            initialProperties: nil
        )

        rootView.backgroundColor = UIColor(red: 0.1, green: 0.1, blue: 0.18, alpha: 1.0)

        return rootView
    }

    func updateUIView(_ uiView: UIView, context: Context) {
        // Updates handled through JS bridge
    }
}
