import Foundation
import UIKit
import WebKit

#if DEBUG
/// Test-only agent: runs a closed set of operations on the widget WebView for UI tests.
///
/// XCUITest runs in another process and cannot reach the WebView, and the accessibility tree
/// does not carry `data-deuna-testid`. This agent runs inside the app, so it can call
/// `WKWebView.evaluateJavaScript`. The UI test sends commands through files in a directory
/// (simulator only: both processes see the same file system).
///
/// - Off unless the app is launched with `DEUNA_TESTING_CHANNEL_DIR`.
/// - Debug builds only.
/// - No arbitrary JavaScript: only the operations in `Operation`.
/// - Never returns the value of an input, only its length.
enum DeunaTestingAgent {
    static let channelDirKey = "DEUNA_TESTING_CHANNEL_DIR"

    private enum Operation: String {
        case exists, click, fill, text, valueLength, blur, contract
    }

    private static var timer: Timer?
    private static var busy = false

    static func startIfRequested() {
        guard let path = ProcessInfo.processInfo.environment[channelDirKey] else { return }
        let dir = URL(fileURLWithPath: path, isDirectory: true)
        DispatchQueue.main.async {
            timer = Timer(timeInterval: 0.1, repeats: true) { _ in poll(dir) }
            RunLoop.main.add(timer!, forMode: .common)
            NSLog("🧪 DeunaTestingAgent listening on \(path)")
        }
    }

    // MARK: - Commands

    private static func poll(_ dir: URL) {
        guard !busy else { return }
        let files = (try? FileManager.default.contentsOfDirectory(atPath: dir.path)) ?? []
        guard let name = files.filter({ $0.hasPrefix("cmd-") && $0.hasSuffix(".json") }).sorted().first else { return }
        let cmdURL = dir.appendingPathComponent(name)
        guard let data = try? Data(contentsOf: cmdURL),
              let cmd = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let id = cmd["id"] as? String else {
            try? FileManager.default.removeItem(at: cmdURL)
            return
        }
        try? FileManager.default.removeItem(at: cmdURL)
        busy = true
        run(cmd) { result in
            let out = dir.appendingPathComponent("res-\(id).json")
            let tmp = dir.appendingPathComponent("res-\(id).tmp")
            if let json = try? JSONSerialization.data(withJSONObject: result) {
                try? json.write(to: tmp)
                try? FileManager.default.moveItem(at: tmp, to: out)
            }
            busy = false
        }
    }

    private static func run(_ cmd: [String: Any], completion: @escaping ([String: Any]) -> Void) {
        guard let opName = cmd["op"] as? String, let op = Operation(rawValue: opName) else {
            return completion(["error": "unknown operation"])
        }
        let testId = cmd["testId"] as? String ?? ""
        let value = cmd["value"] as? String ?? ""
        let webViews = allWebViews()
        guard !webViews.isEmpty else { return completion(["webView": false]) }
        evaluate(script(op, testId: testId, value: value), on: webViews[...], completion: completion)
    }

    /// Asks each WebView in turn and answers with the first that found the element.
    private static func evaluate(_ js: String, on webViews: ArraySlice<WKWebView>,
                                 completion: @escaping ([String: Any]) -> Void) {
        guard let first = webViews.first else { return completion(["webView": true, "found": false]) }
        first.evaluateJavaScript(js) { result, _ in
            if let json = result as? String,
               let data = json.data(using: .utf8),
               var obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               obj["found"] as? Bool == true || webViews.count == 1 {
                obj["webView"] = true
                completion(obj)
            } else {
                evaluate(js, on: webViews.dropFirst(), completion: completion)
            }
        }
    }

    // MARK: - JavaScript

    private static func quote(_ s: String) -> String {
        let data = try? JSONSerialization.data(withJSONObject: [s])
        let arr = String(data: data ?? Data(), encoding: .utf8) ?? "[\"\"]"
        return String(arr.dropFirst().dropLast())
    }

    private static func script(_ op: Operation, testId: String, value: String) -> String {
        let selector = quote("[data-deuna-testid=\"\(testId.replacingOccurrences(of: "\"", with: ""))\"]")
        let body: String
        switch op {
        case .exists:
            body = "return JSON.stringify({found: !!el});"
        case .click:
            body = """
            if (!el) return JSON.stringify({found: false});
            el.scrollIntoView({block: 'center'}); el.click();
            return JSON.stringify({found: true});
            """
        case .fill:
            body = """
            if (!el) return JSON.stringify({found: false});
            var input = el.matches('input,textarea') ? el : el.querySelector('input,textarea');
            if (!input) return JSON.stringify({found: false});
            input.focus();
            var proto = input.tagName === 'TEXTAREA' ? HTMLTextAreaElement.prototype : HTMLInputElement.prototype;
            Object.getOwnPropertyDescriptor(proto, 'value').set.call(input, \(quote(value)));
            input.dispatchEvent(new Event('input', {bubbles: true}));
            input.dispatchEvent(new Event('change', {bubbles: true}));
            input.dispatchEvent(new Event('blur', {bubbles: true}));
            input.dispatchEvent(new Event('focusout', {bubbles: true}));
            return JSON.stringify({found: true});
            """
        case .text:
            body = "return JSON.stringify({found: !!el, text: el ? (el.innerText || el.textContent || '') : null});"
        case .valueLength:
            body = """
            if (!el) return JSON.stringify({found: false});
            var i = el.matches('input,textarea') ? el : el.querySelector('input,textarea');
            return JSON.stringify({found: !!i, length: i ? i.value.replace(/[^A-Za-z0-9]/g, '').length : null});
            """
        case .blur:
            body = "if (document.activeElement) document.activeElement.blur(); return JSON.stringify({found: true});"
        case .contract:
            body = """
            var b = document.body;
            return JSON.stringify({found: !!(b && b.getAttribute('data-deuna-widget')),
              widget: b ? b.getAttribute('data-deuna-widget') : null,
              version: b ? b.getAttribute('data-deuna-contract') : null});
            """
        }
        return "(function(){ var el = document.querySelector(\(selector)); \(body) })()"
    }

    // MARK: - Finding WebViews

    private static func allWebViews() -> [WKWebView] {
        var found: [WKWebView] = []
        let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        for window in scenes.flatMap({ $0.windows }) { collect(window, into: &found) }
        return found
    }

    private static func collect(_ view: UIView, into result: inout [WKWebView]) {
        if view.isHidden { return }
        if let web = view as? WKWebView { result.append(web); return }
        view.subviews.forEach { collect($0, into: &result) }
    }
}
#else
enum DeunaTestingAgent { static func startIfRequested() {} }
#endif
