# LargeType

macOS menu bar app that shows text in large, colour-coded tiles. It works with your clipboard straight away, and can read selected text if you allow it.

![LargeType showing a code in large tiles](docs/default.png)

## Download

Needs an Apple silicon Mac with macOS 14 or later.

1. Go to the [latest release](https://github.com/mikecosentino/LargeType/releases/latest) and download the **LargeType** zip under **Assets**.
2. Open the zip, then drag **LargeType** into your **Applications** folder.
3. Open LargeType. If macOS asks whether to open an app downloaded from the internet, click **Open**.
4. macOS also asks about Accessibility access. That's optional: see [Permissions](#permissions).
5. Look for the text size icon in the menu bar. There's no Dock icon.
6. Copy some text and press **⌃⌥L** (Control-Option-L).

LargeType is signed and notarized by Apple. It makes no network connections, so your text stays on your Mac.

## Use

- **⌃⌥L** or click the menu bar icon: show large type
- Option-click or right-click the icon: menu (settings, quit)
- Esc, Return, Space or a click elsewhere: close

Settings has three views (Default, Dark, and B&W with white text on near-black), the shortcut, and Open at Login.

| Dark | B&W |
|---|---|
| ![Dark view](docs/dark.png) | ![B&W view](docs/bw.png) |

<img src="docs/settings.png" width="512" alt="Settings window">

## Permissions

**No permissions needed:** copy some text, then press ⌃⌥L. LargeType shows whatever is on your clipboard.

**Optional, with Accessibility permission:** select text in any app and press ⌃⌥L, without copying it first. If nothing is selected, LargeType still shows your clipboard.

### Turn on selected text

LargeType asks for this the first time it opens. You can click **Open System Settings** in that prompt and go to step 3, or start from the beginning:

1. Open **System Settings** from the Apple menu.
2. Click **Privacy & Security** in the sidebar, then **Accessibility**.
3. If **LargeType** is in the list, turn on its switch and skip to step 6.
4. If it isn't, click the **+** button below the list. Enter your password or use Touch ID if asked.
5. Open the **Applications** folder, choose **LargeType** and click **Open**. Make sure its switch is on.
6. Select some text in any app and press ⌃⌥L.

You can also get to the Accessibility list by Option-clicking the menu bar icon and choosing **Allow Reading Selected Text…**. That item disappears once permission is on.

If it still only shows your clipboard, quit LargeType and open it again. If that doesn't help, select LargeType in the list, click **−** to remove it, then add it again from step 4.

To go back to clipboard only, turn the switch off.

Some apps don't share their selected text directly. For those, LargeType briefly presses ⌘C and then restores your clipboard, so the text may appear in a clipboard history app.

## Build

`./build.sh` builds `build/LargeType.app`. `./build.sh install` also copies it to `/Applications` and opens it. Needs Xcode and a Developer ID certificate.

`LargeType --snapshot "text" out.png [standard|dark|blackAndWhite]` renders the panel to a file.

## Release

Raise both version numbers in `build.sh`, commit and push, then run `./release.sh`. It notarizes with the `menuApp-notary` keychain profile (override with `NOTARY_PROFILE`) and publishes a GitHub release.

## License

[MIT](LICENSE)
