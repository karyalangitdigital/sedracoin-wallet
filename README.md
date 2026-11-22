<div align="center">
  <img src="assets/sedra.png" alt="Sedra Wallet Logo" width="120" />
  <h1>Sedra Wallet</h1>
  <p>The Ultimate Self-Custodial Wallet for the Sedra (SDR) Network.</p>
</div>

<p align="center">
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-green.svg" alt="License: MIT"/></a>
  <a href="https://github.com/karyalangitdigital/sedracoin-wallet/actions/workflows/ci.yml"><img src="https://github.com/karyalangitdigital/sedracoin-wallet/actions/workflows/ci.yml/badge.svg" alt="CI status"/></a>
  <a href="https://flutter.dev"><img src="https://img.shields.io/badge/Flutter-02569B?logo=flutter&logoColor=white" alt="Flutter"/></a>
  <img src="https://img.shields.io/badge/platform-Android%20%7C%20iOS-lightgrey" alt="Platform: Android & iOS"/>
  <a href="https://sedracoin.com"><img src="https://img.shields.io/badge/network-Sedra%20(SDR)-orange" alt="Network: Sedra"/></a>
  <img src="https://img.shields.io/badge/status-active-success" alt="Status: active"/>
  <a href="https://github.com/karyalangitdigital/sedracoin-wallet/blob/main/CONTRIBUTING.md"><img src="https://img.shields.io/badge/PRs-welcome-brightgreen.svg" alt="PRs welcome"/></a>
  <a href="https://github.com/karyalangitdigital/sedracoin-wallet/issues"><img src="https://img.shields.io/github/issues/karyalangitdigital/sedracoin-wallet" alt="Open issues"/></a>
</p>

---

## Table of Contents

- [What is Sedra Wallet?](#what-is-sedra-wallet)
- [Key Features](#key-features)
  - [Apple-Inspired Fluid Design (Human Interface Guidelines)](#apple-inspired-fluid-design-human-interface-guidelines)
  - [Core Wallet Capabilities](#core-wallet-capabilities)
  - [Send & Receive Security](#send--receive-security)
  - [Built-in Sedra AI Assistant](#built-in-sedra-ai-assistant)
  - [Resilient Network Connectivity](#resilient-network-connectivity)
- [Screenshots](#screenshots)
- [Architecture](#architecture)
  - [Send-transaction flow](#send-transaction-flow)
- [Project Structure](#project-structure)
- [Code Intelligence (CodeGraph)](#code-intelligence-codegraph)
- [Building from Source](#building-from-source)
  - [Android](#android)
  - [iOS](#ios)
  - [Testing](#testing)
- [Contributing](#contributing)
- [Roadmap](#roadmap)
- [Support](#support)
- [Donations](#donations)
- [Acknowledgments](#acknowledgments)
- [Useful Links](#useful-links)
- [License](#license)

## What is Sedra Wallet?

Sedra Wallet is a fast, secure, and intuitive self-custodial wallet designed specifically for the **Sedra** blockchain ecosystem. Built with Flutter, it interacts seamlessly with Sedra's BlockDAG / GHOSTDAG architecture, offering users full control over their funds with robust local security.

Developed by **KARYA LANGIT DIGITAL**.

## Key Features

### Apple-Inspired Fluid Design (Human Interface Guidelines)
- **Fluid Micro-Interactions**: Custom `ApplePressable` spring physics on all interactive cards and action buttons, offering instant tactile feedback on touch-down and critically damped recoil.
- **Glassmorphism & Depth**: Apple-style translucent frosted glass balance card (`BackdropFilter` sigma 20 blur) with ambient shadows and delicate contour borders.
- **iOS Segmented Control**: Modern pill-style segmented tab navigation with a floating indicator for frictionless switching between Transactions and UTXOs.
- **Apple Action Buttons**: Continuous curved rounded pill buttons (`16px` radius) with directional iconography and optimal touch targets (50px+ height).
- **Apple-Style Modals & Popups**: Unified modal sheet design (`28px` corner radius, ambient drop shadows, iOS capsule search bar, tactile haptic feedback, and custom status checkmarks) across **Language**, **Theme**, **Currency**, and **Push Notifications** dialogs.
- **Harmonized Submenu Navigation**: Seamless iOS-style back navigation (`arrow_back_ios_new_rounded`) with consistent header typography and positioning across all settings submenus (**Network**, **Advanced**, **Security**, and **Contacts**).
- **Responsive & Accessible**: Strict WCAG 2.1 AA compliant color contrast (4.5:1+), fluid zero-overflow layouts across phones, tablets, and desktop displays.

### Core Wallet Capabilities
- **Self-Custodial & Secure**: You own your private keys. Securely stored locally using encrypted storage and protected via biometric authentication (Face ID / Fingerprint).
- **Tangem NFC Hardware Wallet**: Contactless cold-storage hardware wallet integration via Tangem NFC cards. Scan and sign directly with your physical card with 0 subscription fees.
- **1-Click CSV Tax & Accounting Export**: Direct 1-tap transaction export next to your activity history, allowing seamless tax reporting and record archiving.
- **Batched Multi-Recipient Transfers**: Send SDR to multiple addresses in a single BlockDAG transaction to save fees and streamline payroll/airdrop distribution.
- **Address Book with Verified Badges & Identicons**: Built-in visual identicons and automated badge classification for Mining Pools, CEXs, and Official Treasury.
- **Background Balance Sync & Alerts**: Periodic balance checking and instant local deposit alerts without third-party server tracking.
- **Live Price Sparkline & Analytics**: Embedded real-time price trend visualization in the main glassmorphism card.
- **Fast Transactions**: Near-instant Sedra (SDR) transfers leveraging BlockDAG's rapid sub-second finality.
- **QR Code Support**: Effortlessly send and receive funds by scanning or sharing QR codes.
- **Deep Links (`sedra:` URIs)**: Payment links with recipient, amount and an optional message/OP_RETURN payload open straight into the send sheet — registered on both Android and iOS.
- **UTXO Management**: Native compound UTXO feature to merge small mining or transfer UTXOs into a single large UTXO for optimal speed and low fees.
- **Crash-Resistant by Design**: The whole app boots inside a guarded zone with global Flutter and platform error handlers, so unexpected RPC or storage failures are logged instead of silently crashing the wallet.
- **Multilingual Support**: Available in multiple languages to support Sedra's global community.

### Send & Receive Security
Hardened against common crypto-mobile attack vectors (clipboard swap, look-alike addresses, screen capture):

- **Screen-Capture Protection**: On Android, `FLAG_SECURE` blocks screenshots, screen recording and the app preview in the recent-tasks switcher — seed phrases, addresses and amounts can never be captured by other apps or shoulder-surfing.
- **Paste Warning**: When the destination address is pasted from the clipboard, the send sheet shows a verify-before-send warning (it clears on manual typing or contact selection) — awareness aid against clipboard address-substitution malware.
- **Address Fingerprint**: The send confirmation screen highlights the first and last 4 characters of the destination so users can eyeball-match the address they were actually given.
- **Own-Address Detection**: Sending to one of your own wallet addresses is almost always a mistake; the wallet detects it and requires explicit confirmation before continuing.
- **Clipboard Auto-Clear**: After copying a receive/contact address, the clipboard is automatically wiped 60 seconds later — but only if its content still matches what the wallet put there, so anything else you copied in the meantime is untouched.

### Built-in Sedra AI Assistant
- An integrated smart assistant powered by AI.
- Exclusively dedicated to answering questions regarding the Sedra ecosystem, BlockDAG technology, SDR tokenomics, mining (kHeavyHash), and wallet usage.
- Automatically adapts to the wallet's active language.
- **One-Tap Onboarding & BYOK**: Direct in-app link to Assistant settings to paste your free [Google AI Studio](https://aistudio.google.com/apikey) API key without confusion. There is no built-in or shared key, ensuring usage and quotas always run safely on your own personal account.
- **Dual-Row Quick Suggestion Capsules**: Two independent, horizontally scrollable rows of quick inquiry chips styled with subtle ambient shadows above the bottom chat bar.
- **Fixed Engine**: No engine-version picker — the assistant always uses the default model, with automatic fallback across supported models when one is unavailable on your key.

### Resilient Network Connectivity
- **Smart Fallback Mechanism**: Interacts with the blockchain using high-performance gRPC over HTTP/2. If the node connection fails or ALPN is unsupported, the wallet instantly and gracefully falls back to the REST API without crashing or degrading user experience.
- **Custom Node Configuration**: Flexibility to connect to custom public or private Sedra nodes (with or without TLS/SSL).

## Screenshots

<p align="center"><sub>A glimpse of the Sedra Wallet UI.</sub></p>

<table align="center">
  <tr>
    <td align="center"><img src="docs/screenshots/home.png" width="220" alt="Home &amp; balance"/><br/><sub>Home &amp; Balance</sub></td>
    <td align="center"><img src="docs/screenshots/send.png" width="220" alt="Send SDR"/><br/><sub>Send SDR</sub></td>
    <td align="center"><img src="docs/screenshots/receive.png" width="220" alt="Receive / QR"/><br/><sub>Receive / QR</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/assistant.png" width="220" alt="Sedra Assistant"/><br/><sub>Sedra Assistant</sub></td>
    <td align="center"><img src="docs/screenshots/utxos.png" width="220" alt="UTXO management"/><br/><sub>UTXO Management</sub></td>
    <td align="center"><img src="docs/screenshots/settings.png" width="220" alt="Settings"/><br/><sub>Settings</sub></td>
  </tr>
</table>

## Architecture

The app is organized around a **Riverpod** state layer on top of a **gRPC/REST** RPC service with a built-in **circuit breaker + REST fallback**, so balances, UTXOs, and history keep updating even when the node is unreachable.

```mermaid
graph TD
    UI["Flutter UI - Riverpod + Hooks"] --> WM["Wallet Manager / HD Keys (BIP39-BIP44)"]
    UI --> TN["Transaction & UTXO Notifiers"]
    TN --> TB["Transaction Builder"]
    TB --> SG["Signer - Schnorr / ECDSA"]
    SG --> RPC["GrpcService"]
    RPC --> CB{"Circuit Breaker"}
    CB -->|healthy, TLS| NODE[("Sedra Node - n.sedra-seed-3:443")]
    CB -->|down or ALPN unsupported| API[("REST - api.sedracoin.com")]
    NODE --> STR["Notification streams - UTXOs & DAA score"]
    STR --> TN
    API --> POLL["REST polling fallback"]
    POLL --> TN
    API --> DATA["Balance / UTXO set / tx history"]
    DATA --> TN
```

### Send-transaction flow

```mermaid
sequenceDiagram
    participant U as User
    participant S as Send Sheet
    participant B as Tx Builder
    participant G as Signer
    participant R as RPC (gRPC/REST)
    U->>S: Enter recipient + amount
    S->>B: Select UTXOs & estimate fee
    B->>G: Sign inputs
    G-->>B: Signed raw transaction
    B->>R: SubmitTransaction
    R-->>U: Broadcast result + tx id
```

## Project Structure

```text
.
├── android/            # Android host app (Kotlin — com.karyalangitdigital.sedracoinwallet)
├── ios/                # iOS host app (Swift — same bundle id)
├── lib/                # Dart/Flutter source (feature-first modules)
├── test/               # Unit & widget tests
├── integration_test/   # On-device end-to-end smoke test
├── docs/               # App screenshots & donation QR assets
└── .github/            # CI workflow, issue & PR templates
```

```text
lib/
  sedra/        # Core protocol: bip32/bip39, address, tx builder/signer, RPC (gRPC+REST), API
  wallet*/      # Wallet, keys, auth, balance, signer, home
  transactions/ # History, sync engine, cache
  utxos/        # UTXO list, selection, compounding
  send_sheet/   # Send flow UI
  receive/      # Address & QR
  settings*/    # Node, API, explorer, theme, language
  ai/ push/ coingecko/ ...  # Assistant, notifications, price feed
```

## Code Intelligence (CodeGraph)

This codebase is pre-indexed with [CodeGraph](https://github.com/colbymchenry/codegraph) for AI-driven symbol mapping, call graph navigation, and architecture analysis.

To explore or resync the knowledge graph locally:
```bash
# Check index status and symbol graph metrics
codegraph status

# Explore symbols, functions, and call paths
codegraph explore "WalletService submitTransaction"

# Sync changes after code modifications
codegraph sync
```

## Building from Source

To build and run Sedra Wallet locally, ensure you have the [Flutter SDK](https://flutter.dev) stable channel (`>=3.44.0`, Dart `>=3.12.0`) installed.

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs   # codegen (freezed / json_serializable / l10n)
flutter run
```

### Android
```bash
# Debug mode
flutter run

# Release APK
flutter build apk --release

# App Bundle for Google Play
flutter build appbundle --release
```

### iOS
Requires macOS with Xcode 15+ (the `ios/` scaffold is included with the `sedra:` URL schemes, camera and Face ID usage strings pre-configured).
```bash
# Debug on simulator / device
flutter run

# Release build for iOS
flutter build ios --release

# CI-style build without code signing
flutter build ios --release --no-codesign
```

### Testing
```bash
# Static analysis + unit & widget tests
flutter analyze
flutter test

# On-device end-to-end smoke test
flutter test integration_test -d <device-id>
```

## Contributing

Contributions of all kinds are welcome — bug reports, translations, code, docs. Please read [CONTRIBUTING.md](CONTRIBUTING.md) before opening a pull request. By participating, you also agree to the [Code of Conduct](CODE_OF_CONDUCT.md).

- 🐞 Report bugs / request features via the [issue templates](https://github.com/karyalangitdigital/sedracoin-wallet/issues/new/choose).
- 🛡️ Report security issues privately — see [SECURITY.md](SECURITY.md).
- 🌐 Help translate into your language — see [TRANSLATORS.md](TRANSLATORS.md).

## Roadmap

Sedra Wallet is under active development. Priorities for upcoming releases:

- [x] Hardware-wallet support (Tangem NFC contactless cards integration).
- [ ] Reachable TLS-enabled Sedra gRPC endpoints so real-time subscription streams replace REST polling.
- [ ] In-app fiat on/off-ramp integrations.
- [ ] Batched multi-output transactions and BIP21 payment-request URIs.
- [ ] WalletConnect-style dApp bridge.

Suggestions and volunteers are welcome — open a feature-request issue to discuss.

## Support

Hit a bug, wallet error, or have a usage question? Reach out any of these ways:

- **Email us directly:** [karyalangitdigital@gmail.com](mailto:karyalangitdigital@gmail.com) — please include app version, device, and steps to reproduce.
- **Bug tracker:** [GitHub Issues](https://github.com/karyalangitdigital/sedracoin-wallet/issues) — use the [Bug report template](https://github.com/karyalangitdigital/sedracoin-wallet/issues/new?template=bug_report.yml).
- **Developer discussion:** [GitHub Discussions](https://github.com/karyalangitdigital/sedracoin-wallet/discussions)
- **Security issues:** private disclosure only — see [SECURITY.md](SECURITY.md).

## Donations

Sedra Wallet is free and open-source (MIT). If it has been useful to you, you can support ongoing development by sending a small amount of **SDR** to the address below. Scan the QR with any Sedra wallet:

<div align="center">
  <img src="docs/donation-sedra-qr.png" width="280" alt="Sedra donation QR code"/><br/>
  <sub>💚 Send SDR to support Sedra Wallet development</sub><br/><br/>
  <code>sedra:qpqay7yl2j4ct6kufcm92vclm5mtrhlyz544adcxcy7zfrxurthkuugyk0xtu</code>
</div>

Every donation — big or small — helps fund new features, security audits, and translations. Thank you!

## Acknowledgments

- The **Kaspium Wallet** authors and **Appditto LLC** — Sedra Wallet is a fork, adapted for the Sedra network.
- The **Sedra** core team for the network, block explorers and public REST endpoints.
- The Flutter, Riverpod and open-source crypto communities.
- Every translator listed in [TRANSLATORS.md](TRANSLATORS.md).

## Useful Links

- **Sedra Homepage:** [sedracoin.com](https://sedracoin.com)
- **Sedra Explorer:** [explorer.sedracoin.com](https://explorer.sedracoin.com)
- **Official Sedra Mobile Wallet (reference upstream):** [github.com/sedracoin/SedraCoinMobileWallet](https://github.com/sedracoin/SedraCoinMobileWallet)
- **Issue tracker:** [github.com/karyalangitdigital/sedracoin-wallet/issues](https://github.com/karyalangitdigital/sedracoin-wallet/issues)
- **Security policy:** [SECURITY.md](SECURITY.md)

## License

Sedra Wallet is open-source software released under the [MIT License](LICENSE) by **KARYA LANGIT DIGITAL**.

This project is a fork of [Kaspium](https://github.com/azbuky/kaspium) — originally developed by Appditto LLC and the Kaspium Wallet authors — and is adapted for the Sedra network. Upstream MIT copyright notices are retained in the [LICENSE](LICENSE) file.
