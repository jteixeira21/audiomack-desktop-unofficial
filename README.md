# Unofficial Audiomack Desktop App (Windows)

Audiomack doesn't have an official desktop app, so I made this small unofficial one for myself, and anyone else who wants it.

It's nothing fancy: just the regular [audiomack.com](https://audiomack.com) website in its own lightweight window, with its own taskbar icon. That way you can play music while gaming (or with 80 browser tabs open) without running a whole browser for it.

> **Not affiliated with Audiomack.** This is a personal, fan-made project. It is not made, endorsed, or supported by Audiomack. It only opens the public audiomack.com website. It doesn't download music, unlock paid features, or change how the site works. All music, names and logos belong to their owners.

## What you get

- Its own taskbar icon (pin it, click to open, close to quit)
- No browser bar, tabs or extensions, so it uses much less than a full browser
- Uses less memory while minimized, and the music keeps playing
- Remembers window size, position, full-screen state and zoom
- Fully stops when you close it, with nothing left running in the background

## Install (Windows 10/11, 64-bit)

**Option A:** download this repo (green **Code** button → **Download ZIP**), unzip it, and double-click **`Install.bat`**.

**Option B:** paste this into PowerShell:

```powershell
irm https://raw.githubusercontent.com/jteixeira21/audiomack-desktop-unofficial/main/install.ps1 | iex
```

Then right-click the Audiomack icon on your taskbar → **Pin to taskbar**.

If Windows shows "Windows protected your PC", click **More info → Run anyway**. That box appears for any script downloaded from the internet.

Run the installer again any time to update. Your sign-in and window settings are kept.

## How it works

`install.ps1` builds the app on your own PC, so nothing prebuilt is downloaded:

1. Downloads Microsoft's official WebView2 library from [NuGet](https://www.nuget.org/packages/Microsoft.Web.WebView2).
2. Downloads the site's icon for the shortcut.
3. Compiles [`src/Audiomack.cs`](src/Audiomack.cs) (about 130 lines, easy to read) with the C# compiler that ships with Windows.
4. Installs to `%LOCALAPPDATA%\AudiomackLite` and adds Start menu and desktop shortcuts.

It uses the Microsoft Edge WebView2 Runtime that's already part of Windows 10/11.

Your Audiomack sign-in is stored only on your PC (in `%LOCALAPPDATA%\AudiomackLite\data`), like a normal browser profile. This project collects nothing.

## Uninstall

Double-click **`Uninstall.bat`**, then unpin the taskbar icon if it's still there.

## License

The code in this repo is [MIT](LICENSE). That covers this wrapper only, not Audiomack's site, content or brand.
