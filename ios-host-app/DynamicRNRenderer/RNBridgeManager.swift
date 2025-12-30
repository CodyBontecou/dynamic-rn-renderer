import Foundation
import React

class RNBridgeManager: ObservableObject {
    static let shared = RNBridgeManager()

    @Published var isReady = false
    @Published var lastError: String?

    private var bridge: RCTBridge? {
        (UIApplication.shared.delegate as? AppDelegate)?.bridge
    }

    private init() {
        // Listen for bridge ready notification
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(bridgeDidLoad),
            name: NSNotification.Name.RCTJavaScriptDidLoad,
            object: nil
        )
    }

    @objc private func bridgeDidLoad() {
        DispatchQueue.main.async {
            self.isReady = true
        }
    }

    /// Execute transpiled JavaScript code in the React Native context
    func executeCode(_ transpiledCode: String) {
        guard let bridge = bridge else {
            lastError = "Bridge not initialized"
            return
        }

        // Inject the code into the JS context
        let jsCode = """
        (function() {
            try {
                var React = require('react');
                var ReactNative = require('react-native');
                var componentFactory = \(transpiledCode);
                var Component = componentFactory(React, ReactNative);
                if (global.updateDynamicComponent) {
                    global.updateDynamicComponent(Component);
                }
            } catch (e) {
                console.error('Dynamic code error:', e);
            }
        })();
        """

        bridge.enqueueJSCall("eval", args: [jsCode])
    }

    /// Request code compilation from the bundler server
    func compileAndRun(code: String, serverURL: String = "http://localhost:3000") async throws {
        let url = URL(string: "\(serverURL)/compile")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let body = ["code": code]
        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw BundlerError.invalidResponse
        }

        let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]

        if httpResponse.statusCode == 200, let transpiledCode = json?["transpiledCode"] as? String {
            await MainActor.run {
                executeCode(transpiledCode)
                lastError = nil
            }
        } else if let error = json?["error"] as? String {
            throw BundlerError.compilationFailed(error)
        } else {
            throw BundlerError.unknown
        }
    }

    enum BundlerError: LocalizedError {
        case invalidResponse
        case compilationFailed(String)
        case unknown

        var errorDescription: String? {
            switch self {
            case .invalidResponse:
                return "Invalid response from bundler server"
            case .compilationFailed(let message):
                return "Compilation failed: \(message)"
            case .unknown:
                return "Unknown error occurred"
            }
        }
    }
}
