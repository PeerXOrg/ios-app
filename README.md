# PeerX for iOS

**PeerX** turns an organization account into a signed pass in Apple Wallet, backed by an access QR that refreshes before it expires.

The app signs in against the organization's backend, renders the current access code, and keeps it valid in the background. The same code is packaged as a PassKit pass and added to Apple Wallet, so the pass on the lock screen always carries a live QR. An App Clip delivers the pass without a full install.

## Features

- Apple Wallet passes built and signed on device (PKCS#7, SHA-256).
- Rotating access QR with automatic refresh and a local notification before it expires.
- Face ID in front of the on-screen code.
- App Clip target for the Wallet flow without a full install.
- English and Russian, following the system language.

## Architecture

The project is generated with Tuist. The app and App Clip targets are thin; the pass pipeline, networking, authentication, and UI live in a shared Swift package, `PeerXCore`, consumed by both.

```
ios-app/
├── PeerX/            # App target
├── PeerXClip/        # App Clip target
├── PeerXCore/        # Shared Swift package
│   └── Sources/PeerXCore/
│       ├── Auth/          # Sign-in, token store (Keychain)
│       ├── Networking/    # API client
│       ├── QR/            # Token model, refresh scheduler
│       ├── Pass/          # Pass build, signing, presentation
│       ├── Notifications/ # Expiry notification
│       └── UI/            # SwiftUI flow, biometric gate, QR view
├── Project.swift     # Tuist project
└── Tuist.swift
```

`PeerXCore` depends on:

- [swift-certificates](https://github.com/apple/swift-certificates) — X.509 and PKCS#7 for pass signing
- [swift-crypto](https://github.com/apple/swift-crypto) — cryptographic primitives
- [ZIPFoundation](https://github.com/weichsel/ZIPFoundation) — `.pkpass` archive assembly

## Requirements

- iOS 17.0 or later
- Xcode 27
- Swift 6
- [Tuist](https://tuist.dev) and [mise](https://mise.jdx.dev), with tool versions pinned in `mise.toml`

## Building

```sh
mise install
tuist install
tuist generate
```

This produces `PeerX.xcworkspace`. Open it and run the `PeerX` scheme, or build from the command line:

```sh
xcodebuild -workspace PeerX.xcworkspace -scheme PeerX -destination 'generic/platform=iOS' build
```

Pass signing requires an Apple Wallet pass type certificate. Continuous integration injects the certificate and App Store Connect credentials as secrets and ships the build to TestFlight; see `.github/workflows/deploy.yml`.

## License

PeerX is released under the BSD 3-Clause License. See [LICENSE](LICENSE).
