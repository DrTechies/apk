# Instant Dial

**Voice calls without phone numbers.** Both people enter the same private call code and tap **Dial**. A signaling service pairs them and WebRTC carries audio directly when network conditions allow.

## Install

Build artifacts appear after GitHub Actions completes a build:

- [Android APK](https://github.com/DrTechies/apk/releases/latest/download/app-release.apk)
- [Windows desktop app (.exe inside ZIP)](https://github.com/DrTechies/apk/releases/latest/download/instant-dial-windows.zip)
- [macOS app (.app inside ZIP)](https://github.com/DrTechies/apk/releases/latest/download/instant-dial-macos.zip)
- [Unsigned iOS app bundle (.app inside ZIP)](https://github.com/DrTechies/apk/releases/latest/download/instant-dial-ios-unsigned.zip)

**iOS note:** the CI build is unsigned. Installing on a physical iPhone or distributing through TestFlight requires Apple signing credentials and provisioning. A signed installable iOS release cannot be produced without those credentials.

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

The server listens on port 8080. For devices outside your computer, deploy it behind HTTPS/WSS and set the app endpoint at build time:

```sh
flutter build apk --release --dart-define=SIGNALING_URL=wss://your-host.example/ws
```

The default `ws://localhost:8080/ws` is for local development only. Android emulators can use `ws://10.0.2.2:8080/ws`; physical phones need a reachable server address.

To configure GitHub Actions, add a repository variable named `SIGNALING_URL` containing your deployed WSS endpoint. Without a deployed signaling server, the app can build but calls between devices will not connect.

## Build locally

Install Flutter and the platform toolchains, then:

```sh
flutter pub get
flutter run
```

Flutter builds Android, iOS, Windows, and macOS from this codebase. iOS and macOS builds require macOS with Xcode; Windows builds require Windows with Visual Studio C++ tools.

## Current implementation status

- Dial screen and shared-room-code matching: implemented.
- WebRTC microphone/audio negotiation: implemented in the client.
- WebSocket signaling server: implemented; it must be deployed and reachable for calls between devices.
- In-call mute and keypad event forwarding: implemented.
- Background-call notification, TURN relay for restrictive networks, account/friend discovery, TTS automation, and iOS signing: not implemented yet.
- The app does not secretly record calls or monitor keypad activity.

## Privacy

The signaling server forwards call setup and keypad events only. Audio is negotiated peer-to-peer through WebRTC; network topology can vary. This starter server does not authenticate accounts or persist room codes. Do not use a room code as a substitute for identity verification.
