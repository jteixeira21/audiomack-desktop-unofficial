# Unofficial Audiomack Desktop App installer. Not affiliated with Audiomack.
# Builds a small WebView2 window for the public audiomack.com website.
# Run via Install.bat, or:  irm https://raw.githubusercontent.com/jteixeira21/audiomack-desktop-unofficial/main/install.ps1 | iex
$ErrorActionPreference = 'Stop'
try {
    Write-Host "Installing the unofficial Audiomack desktop app..." -ForegroundColor Cyan
    $root = Join-Path $env:LOCALAPPDATA 'AudiomackLite'
    $app  = Join-Path $root 'app'
    $tmp  = Join-Path $env:TEMP ('amk_' + [guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Force -Path $root, $tmp | Out-Null

    # 1) Close any running copy (so it can be updated)
    Write-Host "Closing any running copy..."
    Get-Process Audiomack -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
    Start-Sleep -Milliseconds 800
    $startLnk = Join-Path ([Environment]::GetFolderPath('Programs')) 'Audiomack.lnk'
    $deskLnk  = Join-Path ([Environment]::GetFolderPath('Desktop'))  'Audiomack.lnk'
    Remove-Item $startLnk, $deskLnk -Force -ErrorAction SilentlyContinue

    # 2) Get Microsoft's WebView2 library (official NuGet package)
    Write-Host "Downloading Microsoft WebView2 library..."
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    $wc = New-Object Net.WebClient
    $wc.Headers.Add('User-Agent', 'Mozilla/5.0')
    $pkg = Join-Path $tmp 'webview2.zip'
    $wc.DownloadFile('https://www.nuget.org/api/v2/package/Microsoft.Web.WebView2', $pkg)
    Expand-Archive -LiteralPath $pkg -DestinationPath (Join-Path $tmp 'pkg') -Force
    $libDir = Get-ChildItem (Join-Path $tmp 'pkg\lib') -Directory | Where-Object { $_.Name -match '^net4' } |
        Sort-Object Name -Descending | Select-Object -First 1
    if (-not $libDir) { throw "WebView2 package layout not recognized." }
    $core = Join-Path $libDir.FullName 'Microsoft.Web.WebView2.Core.dll'
    $wf   = Join-Path $libDir.FullName 'Microsoft.Web.WebView2.WinForms.dll'
    $loader = Join-Path $tmp 'pkg\runtimes\win-x64\native\WebView2Loader.dll'
    foreach ($f in $core, $wf, $loader) { if (-not (Test-Path $f)) { throw "Missing $f" } }

    # 3) Audiomack logo -> .ico
    $ico = Join-Path $tmp 'audiomack.ico'
    $saved = $false
    foreach ($u in @(
        'https://www.google.com/s2/favicons?domain=audiomack.com&sz=256',
        'https://audiomack.com/apple-touch-icon.png',
        'https://audiomack.com/favicon.ico')) {
        try {
            $b = $wc.DownloadData($u)
            if ($b.Length -lt 100) { continue }
            if ($b[0] -eq 0 -and $b[1] -eq 0 -and $b[2] -eq 1 -and $b[3] -eq 0) { [IO.File]::WriteAllBytes($ico, $b); $saved = $true; break }
            if ($b[0] -eq 0x89 -and $b[1] -eq 0x50 -and $b[2] -eq 0x4E -and $b[3] -eq 0x47) {
                $w = [int]$b[16]*16777216 + [int]$b[17]*65536 + [int]$b[18]*256 + [int]$b[19]
                $h = [int]$b[20]*16777216 + [int]$b[21]*65536 + [int]$b[22]*256 + [int]$b[23]
                $ms = New-Object IO.MemoryStream; $bw = New-Object IO.BinaryWriter($ms)
                $bw.Write([UInt16]0); $bw.Write([UInt16]1); $bw.Write([UInt16]1)
                $bw.Write([Byte]$(if ($w -ge 256) {0} else {$w})); $bw.Write([Byte]$(if ($h -ge 256) {0} else {$h}))
                $bw.Write([Byte]0); $bw.Write([Byte]0); $bw.Write([UInt16]1); $bw.Write([UInt16]32)
                $bw.Write([UInt32]$b.Length); $bw.Write([UInt32]22); $bw.Write($b); $bw.Flush()
                [IO.File]::WriteAllBytes($ico, $ms.ToArray()); $saved = $true; break
            }
        } catch {}
    }

    # 4) Build Audiomack.exe with the built-in Windows C# compiler
    Write-Host "Building Audiomack.exe..."
    New-Item -ItemType Directory -Force -Path $app | Out-Null
    Copy-Item $core, $wf, $loader -Destination $app -Force
    if ($saved) { Copy-Item $ico (Join-Path $app 'audiomack.ico') -Force }
    $src = Join-Path $tmp 'Audiomack.cs'
    $localSrc = $null
    if ($PSScriptRoot) { $localSrc = Join-Path $PSScriptRoot 'src\Audiomack.cs' }
    if ($localSrc -and (Test-Path $localSrc)) {
        $code = Get-Content -LiteralPath $localSrc -Raw
    } else {
        $code = $wc.DownloadString('https://raw.githubusercontent.com/jteixeira21/audiomack-desktop-unofficial/main/src/Audiomack.cs')
    }
    Set-Content -LiteralPath $src -Value $code -Encoding UTF8
    $csc = Join-Path $env:WINDIR 'Microsoft.NET\Framework64\v4.0.30319\csc.exe'
    if (-not (Test-Path $csc)) { throw "Windows C# compiler not found ($csc)." }
    $exe = Join-Path $app 'Audiomack.exe'
    $cargs = @('/nologo', '/target:winexe', '/platform:x64', '/optimize+', "/out:$exe",
        '/r:System.Windows.Forms.dll', '/r:System.Drawing.dll',
        "/r:$(Join-Path $app 'Microsoft.Web.WebView2.Core.dll')",
        "/r:$(Join-Path $app 'Microsoft.Web.WebView2.WinForms.dll')")
    if ($saved) { $cargs += "/win32icon:$(Join-Path $app 'audiomack.ico')" }
    $cargs += $src
    $out = & $csc @cargs 2>&1
    if ($LASTEXITCODE -ne 0 -or -not (Test-Path $exe)) { throw ("Build failed:`n" + ($out | Out-String)) }

    # 5) Shortcuts pointing at the real app
    $shell = New-Object -ComObject WScript.Shell
    foreach ($p in @($startLnk, $deskLnk)) {
        $s = $shell.CreateShortcut($p)
        $s.TargetPath = $exe
        $s.WorkingDirectory = $app
        $s.IconLocation = "$exe,0"
        $s.Description = 'Audiomack (unofficial desktop app)'
        $s.Save()
    }
    Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue

    Write-Host ""
    Write-Host "Done! Opening Audiomack..." -ForegroundColor Green
    Start-Process -FilePath $exe
    Write-Host ""
    Write-Host "Tip: right-click the Audiomack icon on your taskbar -> 'Pin to taskbar'." -ForegroundColor Yellow
    Write-Host "Sign in once; it remembers you."
} catch {
    Write-Host ""
    Write-Host ("Setup failed: " + $_.Exception.Message) -ForegroundColor Red
}
