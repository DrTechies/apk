# Instant Dial

**Voice calls without phone numbers.** Both people enter the same private call code and tap **Dial**. The signaling service pairs them and WebRTC carries the audio directly when network conditions allow.

## Install

Builds are attached to GitHub Releases:

- [Android APK](https://github.com/DrTechies/apk/releases/latest/download/instant-dial-android.apk)
- [iOS IPA](https://github.com/DrTechies/apk/releases/latest/download/instant-dial-ios.ipa)
- [Windows app (.exe)](https://github.com/DrTechies/apk/releases/latest/download/instant-dial-windows.zip)
- [macOS app (.app)](https://github.com/DrTechies/apk/releases/latest/download/instant-dial-macos.zip)

The links work once a successful tagged release exists. iOS distribution requires Apple signing credentials; without them CI can compile an unsigned app but cannot produce an installable iPhone IPA. Configure the signing secrets described in the workflow before publishing iOS builds.

## How calling works

1. Both people agree on a private call code and share it privately.
2. Both enter the same code and tap **Dial**.
3. The signaling server pairs the two participants.
4. WebRTC negotiates a direct audio connection.

The code is a room identifier, not a phone number. Anyone who knows it may attempt to join, so use a fresh, hard-to-guess code and don't post it publicly. Calls should only happen with both participants' knowledge and consent.

## Run the signaling server

Requires Go 1.23+.

```sh
cd server
go mod tidy
go run .
```

The server listens on port 8080. For devices outside your computer, deploy it behind HTTPS/WSS and set the app's endpoint at build time:

```sh
flutter build apk --release --dart-define=SIGNALING_URL=wss://your-host.example/ws
```

The default `ws://localhost:8080/ws` is for local development only. Android emulators can use `ws://10.0.2.2:8080/ws`; physical phones need a reachable server address.

## Build locally

Install Flutter and the platform toolchains, then:

```sh
flutter pub get
flutter run
```

Flutter builds Android, iOS, Windows, and macOS from this codebase. iOS and macOS builds require macOS with Xcode; Windows builds require Windows with Visual Studio C++ tools.

## Current implementation status

- Dial screen and shared-room-code flow: implemented.
- WebRTC microphone/audio negotiation: implemented in the client.
- WebSocket signaling server: implemented; it must be deployed and reachable for calls between devices.
- Background-call notification, reliable TURN relay, account/friend discovery, TTS automation, and keypad-event transport: not implemented yet.
- iOS App Store/TestFlight signing and Windows code signing: require publisher credentials.

## Privacy

The signaling server relays call setup messages only. Audio is negotiated peer-to-peer through WebRTC; network topology can vary. This starter server does not authenticate accounts or persist room codes. Do not use a room code as a substitute for identity verification.
