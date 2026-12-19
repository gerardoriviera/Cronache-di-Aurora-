# Cronache di Aurora per iPhone e iPad

Progetto Xcode che contiene il gioco (`CronacheDiAurora/index.html`) in una vista web a tutto schermo.

- Il gioco gira dentro l'app, anche senza internet. Il salvataggio resta sul dispositivo.
- Con internet, multigiocatore e testi dal foglio Google passano dal sito Cloudflare indicato in `CronacheDiAuroraApp.swift` (`serverAurora`).
- Ogni volta che il gioco cambia, copia `public/index.html` in `ios/CronacheDiAurora/index.html`.

## Avviare l'app
1. Apri `CronacheDiAurora.xcodeproj` con Xcode.
2. In alto scegli un simulatore (per esempio iPhone 16) e premi ▶︎.
3. Per il tuo iPhone: collegalo, sceglilo in alto, poi in **Signing & Capabilities** seleziona il tuo account in **Team**.
