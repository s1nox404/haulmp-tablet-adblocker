# uBlock Origin Lite for the HaulMP tablet

This unofficial Windows integration loads uBlock Origin Lite in HaulMP’s in-game tablet for :
-YouTube
-YouTube Music
-Spotify
-Apple Music
After a one-time installation, it works with your usual HaulMP shortcut. The extension also filters other sites opened through the tablet's WebView2 hosts.

## Screenshot

![Ad blocker test running inside the HaulMP tablet](tablet-adblock-test.png)

The screenshot shows a 62% score on a general ad-block test in the HaulMP tablet. It does not measure ad blocking during YouTube or YouTube Music playback.

## Requirements

- Windows 10 or 11.
- Euro Truck Simulator 2 on Steam and HaulMP installed in its default location (`%LOCALAPPDATA%\HaulMP`).
- HaulMP using its WebView2 tablet mode. Tested with **HaulMP 0.86.13, client build 924**.
- Administrator approval from the Windows account that runs HaulMP.
- An internet connection for the initial uBlock Origin Lite download.

## Installation

1. Close ETS2 and the HaulMP launcher.
2. Download `HaulMP-Tablet-Adblocker.zip` from the [latest release](https://github.com/s1nox404/haulmp-tablet-adblocker/releases/latest) and extract it. Keep the scripts together in the same folder.
3. Right-click `Install.cmd` and choose **Run as administrator**. Wait for the `Installed` message.

Setup downloads the pinned Edge build of [uBlock Origin Lite](https://github.com/uBlockOrigin/uBOL-home/releases/tag/2026.1223.54), verifies its SHA-256 checksum, and installs it under `%LOCALAPPDATA%\HaulMP-Tablet-uBlock`. It applies app-specific WebView2 startup arguments in your Windows registry. The HaulMP and ETS2 program files stay intact.

## Tutorial
https://youtu.be/dEFUCoAcTLw

## Usage

1. Open HaulMP with your usual shortcut and select **Play ETS2**.
2. Open the in-game tablet and select **YouTube** or **YouTube Music**.

## Compatibility and support

- The persistent install was verified on HaulMP 0.86.13, build 924. Both tablet browser profiles loaded the extension, and the tester reported that ad blocking worked in game. Live pre-roll and mid-roll coverage has not been measured systematically.
- A HaulMP update that changes the browser engine or executable names can affect compatibility. Browser stores do not automatically update this unpacked copy of uBlock Origin Lite.
- If setup appears to have failed, run `Setup.cmd status` in Command Prompt from the extracted folder. Both HaulMP hosts should show `configured`, and the extension files should show `present`. If you open a GitHub issue, include your HaulMP version, which tablet app you used, and the status output.

## Uninstallation

Close ETS2 and the HaulMP launcher, then run `Uninstall.cmd` as administrator from the same Windows account. The script removes the startup options it installed and deletes the downloaded extension files from `%LOCALAPPDATA%\HaulMP-Tablet-uBlock`. HaulMP’s browser profiles and sign-in data stay in place. If you ran an older uninstaller, run this version to remove the remaining extension files.

## Credits

The content blocker and filter lists come from [uBlock Origin Lite](https://github.com/uBlockOrigin/uBOL-home). This project only configures the HaulMP integration using [Microsoft WebView2 startup options](https://learn.microsoft.com/en-us/microsoft-edge/webview2/reference/win32/webview2-idl?view=webview2-1.0.4258.31). It is unaffiliated with HaulMP, uBlock Origin Lite, and Microsoft.
Developed with assistance from [OpenAI Codex](https://openai.com/codex/).
