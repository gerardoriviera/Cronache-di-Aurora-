import SwiftUI
import WebKit

/// Indirizzo del sito Cloudflare: serve per il multigiocatore e per i testi presi dal foglio Google.
/// Senza connessione il gioco funziona lo stesso, con i testi originali e senza stanze.
let serverAurora = "https://cronache-di-aurora.gerardoriviera94.workers.dev"

private let coloreSfondo = Color(red: 0.07, green: 0.075, blue: 0.12)

@main
struct CronacheDiAuroraApp: App {
    var body: some Scene {
        WindowGroup {
            GiocoView()
                .ignoresSafeArea()
                .background(coloreSfondo.ignoresSafeArea())
                .statusBarHidden(true)
                .persistentSystemOverlays(.hidden)
        }
    }
}

/// Il gioco (index.html incluso nell'app) dentro una vista web a tutto schermo.
struct GiocoView: UIViewRepresentable {
    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = []
        config.websiteDataStore = .default() // il salvataggio resta nel telefono

        let impostazioni = """
        window.AURORA_SERVER = "\(serverAurora)"; window.AURORA_APP = true;
        (function(){ const h = window.webkit.messageHandlers.registro;
          ['log','warn','error'].forEach(function(k){ const o = console[k];
            console[k] = function(){ try { h.postMessage(k + ': ' + Array.from(arguments).map(String).join(' ')); } catch(e) {} o.apply(console, arguments); }; });
          window.addEventListener('error', function(e){ h.postMessage('errore JS: ' + e.message + ' @' + e.lineno); });
        })();
        """
        config.userContentController.addUserScript(
            WKUserScript(source: impostazioni, injectionTime: .atDocumentStart, forMainFrameOnly: true))
        config.userContentController.add(context.coordinator, name: "registro")
        config.userContentController.addScriptMessageHandler(context.coordinator, contentWorld: .page, name: "testi")

        let web = WKWebView(frame: .zero, configuration: config)
        web.isOpaque = false
        web.backgroundColor = UIColor(red: 0.07, green: 0.075, blue: 0.12, alpha: 1)
        web.scrollView.backgroundColor = web.backgroundColor
        web.scrollView.isScrollEnabled = false
        web.scrollView.bounces = false
        web.scrollView.contentInsetAdjustmentBehavior = .never
        web.allowsLinkPreview = false
        #if DEBUG
        if #available(iOS 16.4, *) { web.isInspectable = true }
        #endif

        if let url = Bundle.main.url(forResource: "index", withExtension: "html") {
            web.loadFileURL(url, allowingReadAccessTo: url.deletingLastPathComponent())
        }
        return web
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}

    func makeCoordinator() -> Coordinatore { Coordinatore() }

    /// Riceve i messaggi della pagina: il registro della console e la richiesta dei testi del foglio Google.
    final class Coordinatore: NSObject, WKScriptMessageHandler, WKScriptMessageHandlerWithReply {
        func userContentController(_ ucc: WKUserContentController, didReceive message: WKScriptMessage) {
            print("[Gioco]", message.body)
        }

        /// Scarica /testi.csv dal server in modo nativo (niente limiti CORS della pagina locale).
        func userContentController(_ ucc: WKUserContentController, didReceive message: WKScriptMessage,
                                   replyHandler: @escaping (Any?, String?) -> Void) {
            guard let url = URL(string: serverAurora + "/testi.csv?t=\(Int(Date().timeIntervalSince1970))") else {
                replyHandler(nil, nil); return
            }
            var req = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 8)
            req.setValue("text/csv", forHTTPHeaderField: "Accept")
            URLSession.shared.dataTask(with: req) { data, resp, err in
                let code = (resp as? HTTPURLResponse)?.statusCode ?? 0
                let testo = (code == 200 ? data.flatMap { String(data: $0, encoding: .utf8) } : nil)
                print("[Gioco] testi.csv: HTTP \(code), \(data?.count ?? 0) byte", err.map { "errore \($0.localizedDescription)" } ?? "")
                DispatchQueue.main.async { replyHandler(testo, nil) }
            }.resume()
        }
    }
}
