# QR to Clipboard

![The QR to Clipboard card: a QR code above the app's notification reading Copied to clipboard, with the link it held](media/social-preview.png)

A one-shot macOS app: launch it, it scans every display for QR codes and copies what it finds to the clipboard, then quits.

## Heads-up

I didn't write this code, and I haven't reviewed it. It was written entirely by an AI coding agent, to solve one very specific problem in my own setup. It works for me, but that's the only guarantee I can give, so read it before you run it.

I'm sharing it because it might be useful to someone else, and putting useful things online is still something I care about.

Since it's built around my own needs, I may not merge pull requests, especially ones that take it in a different direction. Suggestions and issues are still welcome: if something is broken or there's a better way to do it, I'd like to know. And if you need it to work differently, fork it and make it yours.

## How it works

- One QR code: copied right away.
- Several: a dialog lists them, click the one to copy (Escape cancels).
- None: nothing is copied.

A notification confirms what was copied, or says nothing was found. Any content is copied, not only URLs (Wi-Fi networks, contacts, plain text).

## Install

```zsh
brew trust --cask fharper/tap/qr-to-clipboard
brew install fharper/tap/qr-to-clipboard
```

QR to Clipboard isn't notarized, so macOS blocks its first launch. To allow it, open System Settings > Privacy & Security and click Open Anyway.

To build it from source instead, see [Build](#build).

## Build

```zsh
./build.sh
```

The app lands in `build/QR to Clipboard.app`. Requires macOS 14 or later and the Swift toolchain from Xcode.

## Permissions

On first run, macOS asks for Screen & System Audio Recording (System Settings > Privacy & Security) and for notifications. Allow both, then run the app again.

## Trademark

QR Code is a registered trademark of DENSO WAVE INCORPORATED.
