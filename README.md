# LargeType

macOS menu bar app that shows the selected text (or the clipboard, if nothing is selected) in large, colour-coded tiles.

- **⌃⌥L** or click the menu bar icon: show large type
- Option-click or right-click the icon: menu (change shortcut, open at login, quit)
- Esc, Return, Space or a click elsewhere: close

Reading selected text needs Accessibility permission in System Settings → Privacy & Security.

## Build

`./build.sh` builds `build/LargeType.app`. `./build.sh install` also copies it to `/Applications` and opens it. Needs Xcode and a Developer ID certificate.

`LargeType --snapshot "text" out.png` renders the panel to a file.
