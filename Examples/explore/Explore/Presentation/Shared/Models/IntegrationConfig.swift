import Foundation

/// Persisted source-of-truth configuration used to initialize and run SDK widgets.
struct IntegrationConfig: Codable {
    var environment: ExploreEnvironment
    var privateKey: String
    var publicKey: String
    var orderToken: String
    var userToken: String
    var fraudId: String
    var fraudProvidersJson: String
    var merchantName: String
    var merchantCountryCode: String
    var merchantCurrencyCode: String
    var hidePayButton: Bool
    var enableSplitPayment: Bool
    var presentationMode: ExplorePresentationMode
    var themeMode: ExploreThemeMode
    var darkModeBackgroundColor: String
    var selectedWidget: ExploreWidget
    var userInfoFirstName: String
    var userInfoLastName: String
    var userInfoEmail: String
    var domain: String
    var callbackUrlSuccess: String
    var callbackUrlCanceled: String
    var callbackUrlPending: String

    // Scheme registered in this app's own Info.plist (CFBundleURLSchemes: "explore"),
    // so "Generar" in the drawer can fill working deep links without the user having
    // to know it.
    static let callbackUrlScheme = "explore"

    static func generateDefaultCallbackUrls() -> (success: String, canceled: String, pending: String) {
        (
            success: "\(callbackUrlScheme)://success",
            canceled: "\(callbackUrlScheme)://canceled",
            pending: "\(callbackUrlScheme)://pending"
        )
    }

    static let `default` = IntegrationConfig(
        environment: .sandbox,
        privateKey: "",
        publicKey: "YOUR_PUBLIC_API_KEY",
        orderToken: "",
        userToken: "",
        fraudId: "",
        fraudProvidersJson: """
            {
              "CYBERSOURCE": {
                "orgId": "your_org_id",
                "merchantId": "your_merchant_id"
              },
              "RISKIFIED": {
                "storeDomain": "your_domain.com"
              },
              "MERCADOPAGO": {}
            }
            """,
        merchantName: "",
        merchantCountryCode: "US",
        merchantCurrencyCode: "USD",
        hidePayButton: true,
        enableSplitPayment: false,
        presentationMode: .modal,
        themeMode: .light,
        darkModeBackgroundColor: "",
        selectedWidget: .paymentWidget,
        userInfoFirstName: "",
        userInfoLastName: "",
        userInfoEmail: "",
        domain: "",
        callbackUrlSuccess: "",
        callbackUrlCanceled: "",
        callbackUrlPending: ""
    )

    enum CodingKeys: String, CodingKey {
        case environment
        case privateKey
        case publicKey
        case orderToken
        case userToken
        case fraudId
        case fraudProvidersJson
        case merchantName
        case merchantCountryCode
        case merchantCurrencyCode
        case hidePayButton
        case enableSplitPayment
        case presentationMode
        case themeMode
        case darkModeBackgroundColor
        case selectedWidget
        case userInfoFirstName
        case userInfoLastName
        case userInfoEmail
        case domain
        case callbackUrlSuccess
        case callbackUrlCanceled
        case callbackUrlPending
    }

    init(
        environment: ExploreEnvironment,
        privateKey: String,
        publicKey: String,
        orderToken: String,
        userToken: String,
        fraudId: String,
        fraudProvidersJson: String,
        merchantName: String,
        merchantCountryCode: String,
        merchantCurrencyCode: String,
        hidePayButton: Bool,
        enableSplitPayment: Bool,
        presentationMode: ExplorePresentationMode,
        themeMode: ExploreThemeMode = .light,
        darkModeBackgroundColor: String = "",
        selectedWidget: ExploreWidget,
        userInfoFirstName: String = "",
        userInfoLastName: String = "",
        userInfoEmail: String = "",
        domain: String = "",
        callbackUrlSuccess: String = "",
        callbackUrlCanceled: String = "",
        callbackUrlPending: String = ""
    ) {
        self.environment = environment
        self.privateKey = privateKey
        self.publicKey = publicKey
        self.orderToken = orderToken
        self.userToken = userToken
        self.fraudId = fraudId
        self.fraudProvidersJson = fraudProvidersJson
        self.merchantName = merchantName
        self.merchantCountryCode = merchantCountryCode
        self.merchantCurrencyCode = merchantCurrencyCode
        self.hidePayButton = hidePayButton
        self.enableSplitPayment = enableSplitPayment
        self.presentationMode = presentationMode
        self.themeMode = themeMode
        self.darkModeBackgroundColor = darkModeBackgroundColor
        self.selectedWidget = selectedWidget
        self.userInfoFirstName = userInfoFirstName
        self.userInfoLastName = userInfoLastName
        self.userInfoEmail = userInfoEmail
        self.domain = domain
        self.callbackUrlSuccess = callbackUrlSuccess
        self.callbackUrlCanceled = callbackUrlCanceled
        self.callbackUrlPending = callbackUrlPending
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let defaults = IntegrationConfig.default
        environment =
            try container.decodeIfPresent(ExploreEnvironment.self, forKey: .environment)
            ?? defaults.environment
        privateKey =
            try container.decodeIfPresent(String.self, forKey: .privateKey) ?? defaults.privateKey
        publicKey = try container.decodeIfPresent(String.self, forKey: .publicKey) ?? defaults.publicKey
        orderToken =
            try container.decodeIfPresent(String.self, forKey: .orderToken) ?? defaults.orderToken
        userToken = try container.decodeIfPresent(String.self, forKey: .userToken) ?? defaults.userToken
        fraudId = try container.decodeIfPresent(String.self, forKey: .fraudId) ?? defaults.fraudId
        fraudProvidersJson =
            try container.decodeIfPresent(String.self, forKey: .fraudProvidersJson)
            ?? defaults.fraudProvidersJson
        merchantName =
            try container.decodeIfPresent(String.self, forKey: .merchantName) ?? defaults.merchantName
        merchantCountryCode =
            try container.decodeIfPresent(String.self, forKey: .merchantCountryCode)
            ?? defaults.merchantCountryCode
        merchantCurrencyCode =
            try container.decodeIfPresent(String.self, forKey: .merchantCurrencyCode)
            ?? defaults.merchantCurrencyCode
        hidePayButton =
            try container.decodeIfPresent(Bool.self, forKey: .hidePayButton) ?? defaults.hidePayButton
        enableSplitPayment =
            try container.decodeIfPresent(Bool.self, forKey: .enableSplitPayment)
            ?? defaults.enableSplitPayment
        presentationMode =
            try container.decodeIfPresent(ExplorePresentationMode.self, forKey: .presentationMode)
            ?? defaults.presentationMode
        themeMode =
            try container.decodeIfPresent(ExploreThemeMode.self, forKey: .themeMode)
            ?? defaults.themeMode
        darkModeBackgroundColor =
            try container.decodeIfPresent(String.self, forKey: .darkModeBackgroundColor)
            ?? defaults.darkModeBackgroundColor
        selectedWidget =
            try container.decodeIfPresent(ExploreWidget.self, forKey: .selectedWidget)
            ?? defaults.selectedWidget
        userInfoFirstName =
            try container.decodeIfPresent(String.self, forKey: .userInfoFirstName) ?? defaults.userInfoFirstName
        userInfoLastName =
            try container.decodeIfPresent(String.self, forKey: .userInfoLastName) ?? defaults.userInfoLastName
        userInfoEmail =
            try container.decodeIfPresent(String.self, forKey: .userInfoEmail) ?? defaults.userInfoEmail
        domain =
            try container.decodeIfPresent(String.self, forKey: .domain) ?? defaults.domain
        callbackUrlSuccess =
            try container.decodeIfPresent(String.self, forKey: .callbackUrlSuccess) ?? defaults.callbackUrlSuccess
        callbackUrlCanceled =
            try container.decodeIfPresent(String.self, forKey: .callbackUrlCanceled) ?? defaults.callbackUrlCanceled
        callbackUrlPending =
            try container.decodeIfPresent(String.self, forKey: .callbackUrlPending) ?? defaults.callbackUrlPending
    }
}

/// Backward-compatible alias used by current UI and tests.
typealias ExploreConfig = IntegrationConfig

/// Editable copy of the applied configuration used by the drawer before pressing "Explorar".
struct ExploreDraftConfig {
    var environment: ExploreEnvironment
    var privateKey: String
    var publicKey: String
    var orderToken: String
    var userToken: String
    var fraudId: String
    var fraudProvidersJson: String
    var merchantName: String
    var merchantCountryCode: String
    var merchantCurrencyCode: String
    var hidePayButton: Bool
    var enableSplitPayment: Bool
    var presentationMode: ExplorePresentationMode
    var themeMode: ExploreThemeMode
    var darkModeBackgroundColor: String
    var selectedWidget: ExploreWidget
    var userInfoFirstName: String
    var userInfoLastName: String
    var userInfoEmail: String
    var domain: String
    var callbackUrlSuccess: String
    var callbackUrlCanceled: String
    var callbackUrlPending: String

    init(from config: ExploreConfig) {
        environment = config.environment
        privateKey = config.privateKey
        publicKey = config.publicKey
        orderToken = config.orderToken
        userToken = config.userToken
        fraudId = config.fraudId
        fraudProvidersJson = config.fraudProvidersJson
        merchantName = config.merchantName
        merchantCountryCode = config.merchantCountryCode
        merchantCurrencyCode = config.merchantCurrencyCode
        hidePayButton = config.hidePayButton
        enableSplitPayment = config.enableSplitPayment
        presentationMode = config.presentationMode
        themeMode = config.themeMode
        darkModeBackgroundColor = config.darkModeBackgroundColor
        selectedWidget = config.selectedWidget
        userInfoFirstName = config.userInfoFirstName
        userInfoLastName = config.userInfoLastName
        userInfoEmail = config.userInfoEmail
        domain = config.domain
        callbackUrlSuccess = config.callbackUrlSuccess
        callbackUrlCanceled = config.callbackUrlCanceled
        callbackUrlPending = config.callbackUrlPending
    }

    func toAppliedConfig() -> ExploreConfig {
        ExploreConfig(
            environment: environment,
            privateKey: privateKey,
            publicKey: publicKey,
            orderToken: orderToken,
            userToken: userToken,
            fraudId: fraudId,
            fraudProvidersJson: fraudProvidersJson,
            merchantName: merchantName,
            merchantCountryCode: merchantCountryCode,
            merchantCurrencyCode: merchantCurrencyCode,
            hidePayButton: hidePayButton,
            enableSplitPayment: enableSplitPayment,
            presentationMode: presentationMode,
            themeMode: themeMode,
            darkModeBackgroundColor: darkModeBackgroundColor,
            selectedWidget: selectedWidget,
            userInfoFirstName: userInfoFirstName,
            userInfoLastName: userInfoLastName,
            userInfoEmail: userInfoEmail,
            domain: domain,
            callbackUrlSuccess: callbackUrlSuccess,
            callbackUrlCanceled: callbackUrlCanceled,
            callbackUrlPending: callbackUrlPending
        )
    }
}
