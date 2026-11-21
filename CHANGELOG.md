# Changelog

## 1.6.0 - Advanced Tier-1 Wallet Features

* **Background Balance Sync & Receive Notifications**: Built-in periodic balance monitor (`BackgroundBalanceSyncService`) alerting users with instant local notifications upon detecting incoming SDR deposits.
* **Address Book with Verified Badges & Identicons**: Added dynamic algorithmic color identicons for each contact along with automatic badge verification for Mining Pools, Exchanges/CEXs, Official Treasury, and Community accounts.
* **Portfolio Analytics & Price Sparkline Chart**: Embedded real-time price trend indicators and custom sparkline chart (`PriceSparklineWidget`) directly on the main translucent balance card.
* **Batched Multi-Recipient Send (Split Transfer)**: Introduced multi-output transaction support (`BatchSendSheet`) accessible from the send flow, allowing users to send SDR to multiple destinations in a single BlockDAG transaction.

## 1.5.0 - Tangem NFC Hardware Wallet & 1-Click CSV Export

* **Tangem NFC Hardware Wallet Integration**: Introduced self-custodial hardware wallet support via contactless Tangem NFC cards. Includes card detection, card info verification, and cryptographic signing with zero third-party subscription fees (100% free open-source MIT).
* **1-Click Transaction CSV Export**: Added an instant download button directly adjacent to the transaction tabs, allowing users to export full accounting and tax records in a single tap without digging into advanced settings.

## 1.4.0 - Apple Design & Fluid UI Overhaul

* **Apple Design System & Fluid Physics**: Redesigned core user interface adhering to Apple Human Interface Guidelines and WWDC fluid interfaces.
* **Tactile Spring Physics (`ApplePressable`)**: Added instant pointer-down touch feedback with critically damped spring recoil across all buttons, cards, and transaction cells.
* **Translucent Frosted Glass**: Modernized balance card with `BackdropFilter` blur effect, depth hierarchy, and ambient glow.
* **iOS Segmented Tab Control**: Replaced tab bar with native-style segmented capsule control for Transactions and UTXOs.
* **Apple Pill Action Buttons**: Streamlined send/receive and sheet buttons with continuous corner curves and directional symbols.
* **WCAG 2.1 AA & Multi-Device Ergonomics**: Enhanced text contrast ratio (> 4.5:1) and fluid zero-overflow responsiveness across mobile, tablet, and desktop viewports.
* **Send & Receive Security Hardening**: Android `FLAG_SECURE` (screenshots/recording/recent-app preview blocked), paste-from-clipboard address warning, 4-4 address fingerprint on the send confirmation screen, own-address detection with explicit confirmation, and 60-second clipboard auto-clear after copying receive/contact addresses.
* **AI Assistant Bring-Your-Own-Key**: Removed the built-in Gemini API key entirely — users configure their Google AI Studio API key in Assistant settings with automatic model fallback.
* **Quieter Network Logging**: Clean state-transition reporting on gRPC outages without repetitive stack trace noise.

## 1.3.0 - Sedra Wallet (Karya Langit Digital)

* **App Identity & Rebranding:** Completely rebranded to Sedra Wallet by Karya Langit Digital (`com.karyalangitdigital.sedracoinwallet`).
* **Performance Boost:** Significant improvements to the transactions list refresh mechanism. Balances, UTXOs, and transactions now sync concurrently, reducing loading times drastically.
* **Network Reliability:** Implemented a smart and seamless fallback mechanism. If the primary gRPC connection (HTTP/2 TLS) fails or ALPN is not supported by the node, the wallet intelligently falls back to the REST API without crashing.
* **Data Parsing Fixes:** Fixed severe `type 'int' is not a subtype of type 'String'` crashes during REST API fallback by adding robust `BigInt` parsing logic for handling large numeric data across different platforms.
* **AI Assistant Updates:** The Sedra Assistant is now strictly focused on the Sedra ecosystem. It will politely decline non-crypto or irrelevant topics. Also removed the redundant initial greeting when opening the AI floating chat.
* **Updated Licensing & Documentation:** Restructured `README.md` to highlight Sedra-specific features (BlockDAG, GHOSTDAG, Compound UTXOs, AI integration) and updated the `LICENSE` under KARYA LANGIT DIGITAL.

## 1.2.0 - Sedra Wallet

* Integrated AI Assistant for the Sedra Ecosystem.
* Added support for multiple languages.
* General bug fixes and UI improvements.

## 1.1.0 - Sedra Wallet

* Implemented Compound UTXOs to optimize wallet performance and fees.
* Support for custom nodes and gRPC configurations.

## 1.0.0 - Sedra Wallet Initial Release

* First stable release of Sedra Wallet supporting basic send, receive, QR code scanning, and biometric security.
