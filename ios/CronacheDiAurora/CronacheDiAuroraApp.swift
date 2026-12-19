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

        let impostazioni = "window.AURORA_SERVER = \"\(serverAurora)\"; window.AURORA_APP = true;"
        config.userContentController.addUserScript(
            WKUserScript(source: impostazioni, injectionTime: .atDocumentStart, forMainFrameOnly: true))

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
}
