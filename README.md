# Audiomack Lite

A tiny, lightweight Windows app for listening to [audiomack.com](https://audiomack.com) in its own window, separate from your browser and its tabs. Handy for music while gaming.

> **Unofficial.** This project is not affiliated with, endorsed by, or connected to Audiomack. It simply opens the public audiomack.com website in a small window. All music and trademarks belong to their owners.

## Features

- Its own taskbar icon (pin it, click to open, close to quit)
- No browser UI, no tabs, no extensions, so it uses far less than a full browser
- Uses less memory while minimized; music keeps playing
- Remembers window size, position, maximized state and zoom
- Fully stops when you close it (nothing left running in the background)

## Install (Windows 10/11, 64-bit)

**Option A:** download this repo (green **Code** button → **Download ZIP**), unzip, and double-click **`Install.bat`**.

**Option B:** paste this into PowerShell:

```powershell
irm https://raw.githubusercontent.com/jteixeira21/audiomack-lite/main/install.ps1 | iex
```

Then right-click the Audiomack icon on your taskbar → **Pin to taskbar**.

If Windows shows "Windows protected your PC", click **More info → Run anyway** (this appears for any script downloaded from the internet).

Run the installer again at any time to update. Your sign-in and window settings are kept.

## How it works

`install.ps1` builds the app on your own PC. Nothing prebuilt is downloaded:

1. Downloads Microsoft's official WebView2 library from [NuGet](https://www.nuget.org/packages/Microsoft.Web.WebView2).
2. Downloads the site's icon.
3. Compiles [`src/Audiomack.cs`](src/Audiomack.cs) with the C# compiler that ships with Windows (.NET Framework 4.x).
4. Installs to `%LOCALAPPDATA%\AudiomackLite` and adds Start menu and desktop shortcuts.

It uses the Microsoft Edge WebView2 Runtime that's already included in Windows 10/11.

Your Audiomack sign-in is stored only on your PC (in `%LOCALAPPDATA%\AudiomackLite\data`), like a normal browser profile. This project collects nothing.

## Uninstall

Double-click **`Uninstall.bat`**, then unpin the taskbar icon if it's still there.

## License

[MIT](LICENSE)
