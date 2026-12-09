//
//  DeunaWidget.swift
//  DeunaSDK
//
//  Created by deuna on 27/3/25.
//

import SwiftUI

public class DeunaWidgetConfiguration: NSObject {
    public let autoResizeConfig: AutoResizeConfig?

    init(autoResizeConfig: AutoResizeConfig? = nil) {
        self.autoResizeConfig = autoResizeConfig
    }
}

public class PaymentWidgetConfiguration: DeunaWidgetConfiguration {
    let orderToken: String
    let callbacks: PaymentWidgetCallbacks
    let userToken: String?
    let styleFile: String?
    let paymentMethods: [Json]
    let checkoutModules: [Json]
    let language: String?
    let theme: ThemeMode?
    let hidePayButton: Bool?
    let behavior: Json?
    let fraudCredentials: Json?
    let customUserAgent: String?
    let domain: String?

    public init(
        orderToken: String,
        callbacks: PaymentWidgetCallbacks,
        userToken: String? = nil,
        styleFile: String? = nil,
        paymentMethods: [Json] = [],
        checkoutModules: [Json] = [],
        language: String? = nil,
        theme: ThemeMode? = nil,
        hidePayButton: Bool? = false,
        behavior: Json? = nil,
        fraudCredentials: Json? = nil,
        customUserAgent: String? = nil,
        domain: String? = nil,
        autoResizeConfig: AutoResizeConfig? = nil
    ) {
        self.orderToken = orderToken
        self.callbacks = callbacks
        self.userToken = userToken
        self.styleFile = styleFile
        self.paymentMethods = paymentMethods
        self.checkoutModules = checkoutModules
        self.language = language
        self.theme = theme
        self.hidePayButton = hidePayButton
        self.behavior = behavior
        self.fraudCredentials = fraudCredentials
        self.customUserAgent = customUserAgent
        self.domain = domain
        super.init(autoResizeConfig: autoResizeConfig)
    }
}

public class NextActionWidgetConfiguration: DeunaWidgetConfiguration {
    let orderToken: String
    let callbacks: NextActionCallbacks
    let language: String?
    let theme: ThemeMode?
    let fraudCredentials: Json?
    let customUserAgent: String?
    let domain: String?

    public init(
        orderToken: String,
        callbacks: NextActionCallbacks,
        language: String? = nil,
        theme: ThemeMode? = nil,
        fraudCredentials: Json? = nil,
        customUserAgent: String? = nil,
        domain: String? = nil,
        autoResizeConfig: AutoResizeConfig? = nil
    ) {
        self.orderToken = orderToken
        self.callbacks = callbacks
        self.language = language
        self.theme = theme
        self.fraudCredentials = fraudCredentials
        self.customUserAgent = customUserAgent
        self.domain = domain
        super.init(autoResizeConfig: autoResizeConfig)
    }
}

public class VoucherWidgetConfiguration: DeunaWidgetConfiguration {
    let orderToken: String
    let callbacks: VoucherCallbacks
    let language: String?
    let theme: ThemeMode?
    let fraudCredentials: Json?
    let customUserAgent: String?
    let domain: String?

    public init(
        orderToken: String,
        callbacks: VoucherCallbacks,
        language: String? = nil,
        theme: ThemeMode? = nil,
        fraudCredentials: Json? = nil,
        customUserAgent: String? = nil,
        domain: String? = nil,
        autoResizeConfig: AutoResizeConfig? = nil
    ) {
        self.orderToken = orderToken
        self.callbacks = callbacks
        self.language = language
        self.theme = theme
        self.fraudCredentials = fraudCredentials
        self.customUserAgent = customUserAgent
        self.domain = domain
        super.init(autoResizeConfig: autoResizeConfig)
    }
}

public class CheckoutWidgetConfiguration: DeunaWidgetConfiguration {
    let orderToken: String
    let callbacks: CheckoutCallbacks
    let userToken: String?
    let styleFile: String?
    let language: String?
    let theme: ThemeMode?
    let hidePayButton: Bool?
    let closeEvents: Set<CheckoutEvent>
    let fraudCredentials: Json?
    let customUserAgent: String?
    let domain: String?

    public init(
        orderToken: String,
        callbacks: CheckoutCallbacks,
        closeEvents: Set<CheckoutEvent> = [],
        userToken: String? = nil,
        styleFile: String? = nil,
        language: String? = nil,
        theme: ThemeMode? = nil,
        hidePayButton: Bool? = false,
        fraudCredentials: Json? = nil,
        customUserAgent: String? = nil,
        domain: String? = nil,
        autoResizeConfig: AutoResizeConfig? = nil
    ) {
        self.orderToken = orderToken
        self.callbacks = callbacks
        self.userToken = userToken
        self.styleFile = styleFile
        self.language = language
        self.theme = theme
        self.hidePayButton = hidePayButton
        self.closeEvents = closeEvents
        self.fraudCredentials = fraudCredentials
        self.customUserAgent = customUserAgent
        self.domain = domain
        super.init(autoResizeConfig: autoResizeConfig)
    }
}

public class ElementsWidgetConfiguration: DeunaWidgetConfiguration {
    let userToken: String?
    let callbacks: ElementsCallbacks
    let closeEvents: Set<ElementsEvent>
    let userInfo: DeunaSDK.UserInfo?
    let styleFile: String?
    let types: [Json]
    let language: String?
    let theme: ThemeMode?
    let orderToken: String?
    let widgetExperience: ElementsWidgetExperience?
    let hidePayButton: Bool?
    let behavior: Json?
    let fraudCredentials: Json?
    let customUserAgent: String?
    let domain: String?

    public init(
        userToken: String? = nil,
        callbacks: ElementsCallbacks,
        closeEvents: Set<ElementsEvent> = [],
        userInfo: DeunaSDK.UserInfo? = nil,
        styleFile: String? = nil,
        types: [Json] = [],
        language: String? = nil,
        theme: ThemeMode? = nil,
        orderToken: String? = nil,
        widgetExperience: ElementsWidgetExperience? = nil,
        hidePayButton: Bool? = false,
        behavior: Json? = nil,
        fraudCredentials: Json? = nil,
        customUserAgent: String? = nil,
        domain: String? = nil,
        autoResizeConfig: AutoResizeConfig? = nil
    ) {
        self.userToken = userToken
        self.callbacks = callbacks
        self.closeEvents = closeEvents
        self.userInfo = userInfo
        self.styleFile = styleFile
        self.types = types
        self.language = language
        self.theme = theme
        self.orderToken = orderToken
        self.widgetExperience = widgetExperience
        self.hidePayButton = hidePayButton
        self.behavior = behavior
        self.fraudCredentials = fraudCredentials
        self.customUserAgent = customUserAgent
        self.domain = domain
        super.init(autoResizeConfig: autoResizeConfig)
    }
}

@available(iOS 14.0, *)
public struct DeunaWidget: View {
    public let deunaSDK: DeunaSDK
    public let configuration: DeunaWidgetConfiguration

    private var scrollNeededAction: ((CGFloat) -> Void)?

    /// Set `autoResizeConfig` in the configuration to enable automatic resizing
    /// to the WebView content height when embedded inside a `ScrollView`.
    public init(deunaSDK: DeunaSDK, configuration: DeunaWidgetConfiguration) {
        self.deunaSDK = deunaSDK
        self.configuration = configuration
    }

    /// Called when the keyboard covers the focused input and the outer ScrollView needs to scroll.
    /// The CGFloat is the suggested scroll amount in points.
    public func onScrollNeeded(_ action: @escaping (CGFloat) -> Void) -> DeunaWidget {
        var copy = self
        copy.scrollNeededAction = action
        return copy
    }

    @State private var widgetView: AnyView?
    @State private var internalHeight: CGFloat = 1

    public var body: some View {
        let autoResize = configuration.autoResizeConfig != nil
        ZStack {
            if let widgetView = widgetView {
                widgetView.frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: autoResize ? nil : .infinity)
        .frame(height: autoResize ? max(internalHeight, 1) : nil)
        .onAppear {
            internalHeight = configuration.autoResizeConfig?.initialHeight ?? 150

            switch configuration {
            case let config as PaymentWidgetConfiguration:
                widgetView = AnyView(deunaSDK.paymentWidget(configuration: config))

            case let config as CheckoutWidgetConfiguration:
                widgetView = AnyView(deunaSDK.checkoutWidget(configuration: config))

            case let config as ElementsWidgetConfiguration:
                widgetView = AnyView(deunaSDK.elementsWidget(configuration: config))

            case let config as NextActionWidgetConfiguration:
                widgetView = AnyView(deunaSDK.nextActionWidget(configuration: config))

            case let config as VoucherWidgetConfiguration:
                widgetView = AnyView(deunaSDK.voucherWidget(configuration: config))

            default:
                print("❌ DeunaWidget error: unknown configuration type \(type(of: configuration))")
            }

            if autoResize {
                deunaSDK.deunaWebViewController?.isAutoResizeEnabled = true
                deunaSDK.deunaWebViewController?.onScrollNeeded = scrollNeededAction
                deunaSDK.deunaWebViewController?.onHeightChange = { newHeight in
                    internalHeight = newHeight
                }
            }
        }
    }
}
