# Aura

A cross-platform AI chat app with a dashboard for plugins, skills, account settings, recent chats, and number-free calling.

## Install

Choose your platform:

<p>
  <a href="https://github.com/DrTechies/apk/releases/latest/download/aura-android.apk"><img alt="Install for Android" src="https://img.shields.io/badge/Install-Android-3DDC84?style=for-the-badge&logo=android&logoColor=white"></a>
  <a href="https://github.com/DrTechies/apk/releases/latest/download/aura-ios.zip"><img alt="Install for iOS" src="https://img.shields.io/badge/Install-iOS-111111?style=for-the-badge&logo=apple&logoColor=white"></a>
</p>
<p>
  <a href="https://github.com/DrTechies/apk/releases/latest/download/aura-windows.zip"><img alt="Install for Windows" src="https://img.shields.io/badge/Install-Windows-0078D4?style=for-the-badge&logo=windows&logoColor=white"></a>
  <a href="https://github.com/DrTechies/apk/releases/latest/download/aura-macos.zip"><img alt="Install for macOS" src="https://img.shields.io/badge/Install-macOS-777777?style=for-the-badge&logo=apple&logoColor=white"></a>
</p>

These links become available after the first tagged release. Android receives an APK. Windows and macOS receive packaged desktop builds. The iOS download is an unsigned app bundle: installing it on a physical iPhone requires Apple signing and provisioning. A signed iOS release can be produced after Apple Developer credentials are configured in GitHub Actions.

## Current status

This repository currently contains the first Flutter UI scaffold. The chat screen is a UI prototype; it does not send prompts to an AI service yet. GitHub/Gmail OAuth, persistent accounts and chat history, and the calling/signaling backend still need implementation.

## Build locally

Install the Flutter SDK, then run:

```sh
flutter pub get
flutter create --platforms=android,ios,windows,macos .
flutter run
```

## Releases

Push a version tag such as `v0.1.0` to build platform packages and attach them to a GitHub Release:

```sh
git tag v0.1.0
git push origin v0.1.0
```

## Privacy and calling

Calls must be initiated and accepted knowingly by the participants. Audio, screenshots, location, and keypad activity are not collected covertly.
