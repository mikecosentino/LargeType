# LargeType

macOS menu bar app that shows the selected text (or the clipboard, if nothing is selected) in large, colour-coded tiles.

- **⌃⌥L** or click the menu bar icon: show large type
- Option-click or right-click the icon: menu (settings, change shortcut, open at login, quit)
- Esc, Return, Space or a click elsewhere: close

Settings has three views: Default, Dark and B&W (white text on near-black).

Reading selected text needs Accessibility permission in System Settings → Privacy & Security.

## Build

`./build.sh` builds `build/LargeType.app`. `./build.sh install` also copies it to `/Applications` and opens it. Needs Xcode and a Developer ID certificate.

`LargeType --snapshot "text" out.png [standard|dark|blackAndWhite]` renders the panel to a file.

## Release

Raise both version numbers in `build.sh`, commit and push, then run `./release.sh`. It notarizes with the `menuApp-notary` keychain profile (override with `NOTARY_PROFILE`) and publishes a GitHub release.
