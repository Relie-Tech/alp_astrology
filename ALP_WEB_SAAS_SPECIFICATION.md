# 🌐 ALP Web SaaS Architecture & Anti-Piracy Security Specification
**Akshaya Lagna Paddati (ALP) - Universal Web Platform Specification**  
*Document Version: 1.0 | Date: October 04, 2026*  
*Target Users: Worldwide Astrology Students, Researchers, and Professional Astrologers*

---

## 🏛️ 1. Executive Vision & Core Philosophy

The ALP Web platform is designed to provide an **uncompromised, desktop-class astrological workbench** accessible from any web browser worldwide, combining:
1. **Offline-First Capability:** Seamlessly performs complex astronomical computations even when internet access drops in consultation rooms.
2. **Zero-Piracy Security Architecture:** Protects Dr. S. Pothuvudaimoorthy's proprietary ALP algorithms and Rules 1–5 from reverse-engineering, tampering, and illegal redistribution.
3. **Mandatory Universal Responsiveness:** Dynamic viewport adaptation across 4K Desktops, Laptops, Tablets (iPads), and Mobile devices.

---

## 🛡️ 2. Anti-Crack & Intellectual Property (IP) Protection

Because the application runs in a web browser, we implement a **defense-in-depth security model** to prevent unauthorized copying, formula leakage, and credential sharing.

### 2.1. WebAssembly (WASM) Proprietary Engine Compilation
* **The Vulnerability in Traditional Web Apps:** Plain JavaScript can be easily read, debugged, and scraped via Chrome DevTools.
* **The ALP Solution:** The core calculation logic (Rules 1-5, Lagna progression formula, Sub-Lord matrices) is compiled from **C++ / Rust / Dart into WebAssembly (`.wasm`) binary format**.
* **Why WASM is Crack-Proof:**
  * WASM compiles into compact machine-level bytecode.
  * Variable names, logic branches, and mathematical formulas cannot be read or decompiled into readable JavaScript.
  * Execution speed is near-native (20x faster than pure JS).

### 2.2. Concurrent Session Limiting (Anti-Account Sharing)
Astrology students often share one login credential across dozens of friends. We enforce strict session concurrency:
* **Single Active Device Policy:** When User A logs into their Laptop in Chennai, any existing active session on another computer (e.g., London) is immediately revoked via WebSocket heartbeat.
* **Device Fingerprinting:** Generates a cryptographic hardware fingerprint (Canvas fingerprint, WebGL renderer, OS platform, screen resolution).
* **Suspicious Activity Flagging:** Rapid IP hops between different countries trigger automatic OTP verification.

### 2.3. Anti-DevTools & Client Tampering Protections
* **Debugger Deterrence Traps:** Periodic `debugger;` loops execute if developer tools are detected open.
* **Context Menu & Shortcut Locking:** Disables `Right-Click -> Inspect Element`, `F12`, `Ctrl+Shift+I`, and `Ctrl+U` in production mode.
* **Console Cleansing:** Automatically flushes the developer console and silences internal calculation logs.
* **Domain Lock & CORS Strictness:** API endpoints will only answer requests containing valid signed origin headers (`app.alpastrology.com`).

### 2.4. Cryptographic Heartbeat & License Verification
* For offline usage, the server issues a **Time-Bounded Cryptographic License Token (JWT)** signed with an RS256 private key.
* The license token permits offline calculations for up to **14 to 30 days**.
* Once the device connects to the internet, a silent background sync validates subscription status and refreshes the token.

---

## 📐 3. Mandatory Responsive Viewport Matrix

The web interface must dynamically reorganize its layout based on screen real estate, ensuring zero horizontal scrolling and optimal information density.

```
┌────────────────────────────────────────────────────────────────────────────────────────┐
│                              RESPONSIVE BREAKPOINT SYSTEM                              │
├─────────────────────┬───────────────────┬──────────────────────┬───────────────────────┤
│ Screen Category     │ Viewport Range    │ Layout Architecture  │ Specialized Features  │
├─────────────────────┼───────────────────┼──────────────────────┼───────────────────────┤
│ 🖥️ Ultra / Desktop │ >= 1440px         │ 3-Column Studio View │ Side-by-side Chart,   │
│                     │                   │                      │ Dasha, Client Record, │
│                     │                   │                      │ Rules 1-5 Inspector   │
├─────────────────────┼───────────────────┼──────────────────────┼───────────────────────┤
│ 💻 Standard Laptop  │ 1025px - 1439px   │ 2-Column Split View  │ Left: South Indian    │
│                     │                   │                      │ Chart; Right: Tabbed  │
│                     │                   │                      │ Dasha/Panchangam      │
├─────────────────────┼───────────────────┼──────────────────────┼───────────────────────┤
│ 📱 Tablet / iPad    │ 768px - 1024px    │ Adaptive Grid View   │ Landscape: 2-Column;  │
│                     │                   │                      │ Portrait: Stacked with│
│                     │                   │                      │ Bottom Drawers        │
├─────────────────────┼───────────────────┼──────────────────────┼───────────────────────┤
│ 📱 Mobile Handset   │ <= 767px          │ Single-Column Flow   │ Collapsible Floating  │
│                     │                   │                      │ HUD & Sticky Bottom   │
│                     │                   │                      │ TabBar Navigation     │
└─────────────────────┴───────────────────┴──────────────────────┴───────────────────────┘
```

### Detailed Layout Specifications:

#### 1. Ultra-Wide & Desktop Monitors (>= 1440px)
* **Left Column (30%):** Client Profile, Birth Details Form, Universal Geo-Coordinate Picker with Interactive Map.
* **Center Column (45%):** Large High-Resolution South Indian Chart with Royal Gold Medallion, Planet Badges, Retrograde Indicators, and Lagna Progressions.
* **Right Column (25%):** Instant Chronometry Panel — Active Dasha Timeline, Panchangam Table, and Rules 1-5 Real-time Verification Matrix.

#### 2. Laptops (1025px - 1439px - MacBook Air, 13"/15" Windows Laptops)
* **Left Panel (50%):** South Indian Chart with Collapsible HUD toolbar.
* **Right Panel (50%):** Tabbed Workspace (Tab 1: Dasha Chronometry, Tab 2: Panchangam, Tab 3: Horary Matrix, Tab 4: Consultation Notes).

#### 3. Tablets / iPads (768px - 1024px)
* **Touch-Optimized Elements:** Minimum 48px tap targets for rasi boxes and planetary badges.
* **Sliding Bottom Drawers:** Dasha sub-periods and Panchangam slide up smoothly from the bottom without hiding the natal chart.

#### 4. Mobile Viewports (<= 767px)
* 100% parity with the mobile app experience.
* Collapsible single-row HUD saving 95px viewport space.
* Sticky quick-action buttons for recalculation and chart export.

---

## ⚡ 4. Offline Storage & Data Synchronization

Professional astrologers see hundreds of clients. The web platform must store client records locally with automatic cloud synchronization.

```mermaid
graph TD
    Browser[Web Browser Client] -->|Read / Write| LocalDB[(IndexedDB / Hive Wasm)]
    LocalDB -->|Runs Offline| WasmEngine[ALP Calculation Wasm Engine]
    Browser -->|When Online| CloudSync[Encrypted WebSocket / HTTPS Sync]
    CloudSync -->|Encrypted Backup| CloudDB[(ALP Cloud Database)]
```

### Storage Capabilities:
1. **Encrypted Local Storage (IndexedDB):** Stores client horoscopes, saved birth times, and consultation notes locally on the laptop with AES-GCM client-side encryption.
2. **Instant Search:** Search across 10,000+ saved clients by name, phone number, star, or date of birth in under 5 milliseconds.
3. **Cross-Device Cloud Sync (Pro Tier):** When a user saves a client on their laptop, it automatically appears on their mobile app in real-time.
4. **Export & Print Studio:** 
   * 1-Click High-Resolution PDF export (A4 format).
   * Customizable consultation header with Astrologer's Name, Center Logo, and Contact Info.

---

## 💰 5. Commercial Subscription Architecture (SaaS)

```
┌────────────────────────────────────────────────────────────────────────┐
│                        ALP WEB SUBSCRIPTION TIERS                      │
├─────────────────────┬──────────────────┬───────────────────────────────┤
│ Tier                │ Price Target     │ Permitted Features            │
├─────────────────────┼──────────────────┼───────────────────────────────┤
│ 🎓 Student Tier     │ ₹299 / month     │ • Full ALP Progression Chart  │
│                     │ ₹2,499 / year    │ • Dasha up to Antardasha      │
│                     │                  │ • Up to 50 Saved Clients      │
│                     │                  │ • 1 Active Device Session     │
├─────────────────────┼──────────────────┼───────────────────────────────┤
│ 👑 Professional     │ ₹799 / month     │ • Unlimited Horary (Prasannam)│
│    Astrologer       │ ₹6,999 / year    │ • Sookshma & Prana Chronometry│
│                     │                  │ • Unlimited Client Database   │
│                     │                  │ • Branded PDF Report Printing │
│                     │                  │ • 2 Simultaneous Devices      │
├─────────────────────┼──────────────────┼───────────────────────────────┤
│ 🌍 International    │ $19 / month      │ • All Pro Features            │
│    Scholars         │ $149 / year      │ • Multi-Currency Support      │
│                     │                  │ • Priority Global CDN Speed   │
└─────────────────────┴──────────────────┴───────────────────────────────┘
```

---

## 🚀 6. Recommended Technology Stack for Web

1. **Frontend UI Framework:** Flutter Web or React with Next.js (Tailored for high-density dashboards).
2. **Math & Calculation Core:** C++ / Rust compiled to **WebAssembly (WASM)** via Emscripten.
3. **Local Database:** **IndexedDB** wrapped with Hive/Isar Web for high-speed offline caching.
4. **Styling & Design System:** Matching the Mobile App's **Royal Vedic Design System** (Royal Amber `#E05615`, Surya Gold `#FDB937`, Warm Pearl Ivory `#FAF9F6`, and Amethyst Purple `#7B1FA2`).
5. **Hosting & CDN:** Cloudflare Pages / AWS CloudFront with Edge Caching and DDoS mitigation.

---
*Document saved in project workspace root: `ALP_WEB_SAAS_SPECIFICATION.md`*
