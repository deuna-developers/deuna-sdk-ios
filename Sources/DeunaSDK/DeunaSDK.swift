import Foundation
import SwiftUI
import SystemConfiguration
import WebKit

public class DeunaSDKConfiguration: NSObject {
    public let environment: Environment
    public let publicApiKey: String
    /// Optional dark mode options (e.g. loading background color).
    public let darkModeConfig: DarkModeConfig?
    
    public init(environment: Environment, publicApiKey: String) {
        self.environment = environment
        self.publicApiKey = publicApiKey
        self.darkModeConfig = nil
    }
    
    public init(environment: Environment, publicApiKey: String, darkModeConfig: DarkModeConfig?) {
        self.environment = environment
        self.publicApiKey = publicApiKey
        self.darkModeConfig = darkModeConfig
    }
}

/// Class representing the Deuna SDK.
public class DeunaSDK: NSObject {
    /// The environment in which the SDK operates.
    public let configuration: DeunaSDKConfiguration
    
    private static var instance: DeunaSDK?
    
    /// Shared instance of the SDK.
    public static var shared: DeunaSDK {
        return instance!
    }
    
    /// Class to pass the user information to the vault widget when the url is building
    public class UserInfo {
        public let firstName: String?
        public let lastName: String?
        public let email: String

        public init(firstName: String, lastName: String, email: String) {
            self.firstName = firstName
            self.lastName = lastName
            self.email = email
        }

        public init(email: String) {
            self.firstName = nil
            self.lastName = nil
            self.email = email
        }
    }
    
    /// Initializes the SDK with the specified environment and API keys.
    ///
    /// - Parameters:
    ///   - environment: The environment in which the SDK operates.
    ///   - publicApiKey: The public API key for the checkout and elements process
    public init(environment: Environment, publicApiKey: String, useMainThread: Bool = false) {
        DeunaTasks.useMainThread = useMainThread
        self.configuration = DeunaSDKConfiguration(environment: environment, publicApiKey: publicApiKey)
    }
    
    /// Initializes the SDK with the specified environment, API key and dark mode options.
    ///
    /// - Parameters:
    ///   - environment: The environment in which the SDK operates.
    ///   - publicApiKey: The public API key for the checkout and elements process
    ///   - useMainThread: Run SDK tasks on the main thread.
    ///   - darkModeConfig: (Optional) Dark mode options, e.g. the loading background color (`#RRGGBB`).
    public init(
        environment: Environment,
        publicApiKey: String,
        useMainThread: Bool = false,
        darkModeConfig: DarkModeConfig? = nil
    ) {
        DeunaTasks.useMainThread = useMainThread
        self.configuration = DeunaSDKConfiguration(
            environment: environment,
            publicApiKey: publicApiKey,
            darkModeConfig: darkModeConfig
        )
    }
    
    /// Registers an unique instance of the Deuna SDK.
    ///
    /// - Parameters:
    ///   - environment: The environment in which the SDK operates.
    ///   - publicApiKey: The public API key for the checkout and elements process
    public static func initialize(environment: Environment, publicApiKey: String, useMainThread: Bool = false) {
        instance = DeunaSDK(
            environment: environment,
            publicApiKey: publicApiKey,
            useMainThread: useMainThread
        )
    }
    
    /// Registers an unique instance of the Deuna SDK with dark mode options.
    public static func initialize(
        environment: Environment,
        publicApiKey: String,
        useMainThread: Bool = false,
        darkModeConfig: DarkModeConfig? = nil
    ) {
        instance = DeunaSDK(
            environment: environment,
            publicApiKey: publicApiKey,
            useMainThread: useMainThread,
            darkModeConfig: darkModeConfig
        )
    }
    
    // MARK: - Internal
    
    var deunaWebViewController: DeunaWebViewController?
    
    /// Set custom styles on the payment widget, checkout widget or vault widget.
    /// - Parameters:
    ///   - data: The JSON data to update the payment widget UI
    public func setCustomStyle(data: [String: Any]) {
        deunaWebViewController?.setCustomStyle(data: data)
    }
    
    /// Close the active widget
    public func close(_ waitUntilExternalUrlIsClosed: VoidCallback? = nil) {
        guard let  deunaWebViewController else {
            waitUntilExternalUrlIsClosed?()
            return
        }
        
        deunaWebViewController.externalUrlHandler.waitUntilSafariViewIsClosed {
            deunaWebViewController.closeWebView(.systemAction)
            waitUntilExternalUrlIsClosed?()
        }
    }
    
    public func dispose(_ waitUntilExternalUrlIsClosed: VoidCallback? = nil) {
        guard let  deunaWebViewController else {
            waitUntilExternalUrlIsClosed?()
            return
        }
        
        deunaWebViewController.externalUrlHandler.waitUntilSafariViewIsClosed {
            deunaWebViewController.dispose()
            self.deunaWebViewController = nil
            waitUntilExternalUrlIsClosed?()
        }
    }
    
    /// Check if the data entered in the widget is valid
    public func isValid(completion: @escaping (Bool) -> Void) {
        deunaWebViewController?.isValid(completion: completion)
    }
    
    public func refetchOrder(completion: @escaping (Json?) -> Void) {
        deunaWebViewController?.refetchOrder(completion: completion)
    }
    
    public func submit(completion: @escaping (SubmitResult) -> Void) {
        if deunaWebViewController is PaymentWidgetViewController {
            paymentWidgetSubmitStrategy(completion: completion)
        } else {
            deunaWebViewController?.submit(completion: completion)
        }
    }
    
    func getWidgetState(completion: @escaping (Json?) -> Void) {
        deunaWebViewController?.getWidgetState(completion: completion)
    }
    
    func overrideBaseUrl(baseUrl: String, replaceWith: String) -> String {
        guard let url = URL(string: baseUrl),
              let host = url.host,
              let scheme = url.scheme else {
            return baseUrl
        }
        
        // First check if replaceWith contains https:// or http://
        if replaceWith.hasPrefix("http://") || replaceWith.hasPrefix("https://") {
            let originalHost = url.port != nil ? "\(host):\(url.port!)" : host
            let originalPrefix = "\(scheme)://\(originalHost)"
            
            return baseUrl.replacingOccurrences(of: originalPrefix, with: replaceWith)
        }
        
        // For domain without protocol, preserve original protocol and port
        let originalHost = url.port != nil ? "\(host):\(url.port!)" : host
        return baseUrl.replacingOccurrences(of: originalHost, with: replaceWith)
    }
}

@available(iOS 13.0, *)
struct DeunaWebViewRepresentable: UIViewControllerRepresentable {
    let webViewController: DeunaWebViewController

    func makeUIViewController(context: Context) -> DeunaWebViewController {
        return webViewController
    }

    func updateUIViewController(_ uiViewController: DeunaWebViewController, context: Context) {
        // Aquí puedes actualizar si es necesario
    }
}
