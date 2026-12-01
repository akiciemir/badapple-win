<#
    badapple-win installer
    https://github.com/akiciemir/badapple-win

    Install (PowerShell):
        irm https://raw.githubusercontent.com/akiciemir/badapple-win/main/install.ps1 | iex

    Then just type:
        badapple

    Uninstall:
        & ([scriptblock]::Create((irm https://raw.githubusercontent.com/akiciemir/badapple-win/main/install.ps1))) -Uninstall

    Options (when run as a script block or a downloaded file):
        -Uninstall   Remove the badapple command, profile hook and the PyPI package
        -Yes         Answer "yes" to every question (unattended install)
        -NoProfile   Do not touch PowerShell profile files (badapple.cmd is still created)

    Same options as environment variables (useful with irm | iex):
        $env:BADAPPLE_UNINSTALL = 1
        $env:BADAPPLE_YES = 1
        $env:BADAPPLE_NO_PROFILE = 1
        $env:BADAPPLE_PYTHON_VERSION = '3.13.1'   # python.org fallback version

    This file is intentionally pure ASCII so Windows PowerShell 5.1 parses it
    correctly no matter how it is downloaded.
#>
param(
    [switch]$Uninstall,
    [switch]$Yes,
    [switch]$NoProfile
)

Set-StrictMode -Off

# ---------------------------------------------------------------------------
# Settings
# ---------------------------------------------------------------------------
$script:BA = @{
    Package       = 'badapple'
    MinPython     = [version]'3.9'
    WingetId      = 'Python.Python.3.13'
    PyFallback    = '3.13.1'
    NeedMB        = 600      # badapple + numpy + opencv-python, with pip cache
    NeedMBPython  = 400      # extra space if Python has to be installed
    LowDiskMB     = 1500     # below this, pip runs with --no-cache-dir
    MinRamMB      = 300
    BaseDir       = (Join-Path $env:LOCALAPPDATA 'badapple')
    BinDir        = (Join-Path $env:LOCALAPPDATA 'badapple\bin')
    MarkerStart   = '# >>> badapple-win >>>'
    MarkerEnd     = '# <<< badapple-win <<<'
    Repo          = 'https://github.com/akiciemir/badapple-win'
}
$script:AutoYes   = $false
$script:OldPython = $null

# ---------------------------------------------------------------------------
# Output helpers
# ---------------------------------------------------------------------------
function Write-Step([string]$m) { Write-Host ""; Write-Host "==> $m" -ForegroundColor Cyan }
function Write-Ok([string]$m)   { Write-Host "    [ok] $m" -ForegroundColor Green }
function Write-Info([string]$m) { Write-Host "    $m" -ForegroundColor Gray }
function Write-Wrn([string]$m)  { Write-Host "    [!] $m" -ForegroundColor Yellow }
function Write-Bad([string]$m)  { Write-Host "    [x] $m" -ForegroundColor Red }

function Show-Banner {
    Write-Host ""
    Write-Host "   ____            _      _                _      " -ForegroundColor White
    Write-Host "  | __ )  __ _  __| |    / \   _ __  _ __ | | ___ " -ForegroundColor White
    Write-Host "  |  _ \ / _' |/ _' |   / _ \ | '_ \| '_ \| |/ _ \" -ForegroundColor Gray
    Write-Host "  | |_) | (_| | (_| |  / ___ \| |_) | |_) | |  __/" -ForegroundColor Gray
    Write-Host "  |____/ \__,_|\__,_| /_/   \_\ .__/| .__/|_|\___|" -ForegroundColor DarkGray
    Write-Host "                              |_|   |_|   for Windows" -ForegroundColor DarkGray
    Write-Host "  $($script:BA.Repo)" -ForegroundColor DarkGray
}

function Confirm-Action([string]$Question, [bool]$Default = $true) {
    if ($script:AutoYes) { return $true }
    $suffix = if ($Default) { '[Y/n]' } else { '[y/N]' }
    try {
        $answer = Read-Host "    $Question $suffix"
    } catch {
        return $Default
    }
    if ([string]::IsNullOrWhiteSpace($answer)) { return $Default }
    return ($answer.Trim().ToLower() -in @('y', 'yes', 'e', 'evet'))
}

# ---------------------------------------------------------------------------
# Environment checks
# ---------------------------------------------------------------------------
function Test-Platform {
    if ($env:OS -ne 'Windows_NT') {
        throw "This installer is for Windows. On Linux/macOS run: python3 -m pip install --user badapple; python3 -m badapple"
    }
    if ($PSVersionTable.PSVersion.Major -lt 5) {
        throw "PowerShell 5.0 or newer is required (found $($PSVersionTable.PSVersion)). Install Windows Management Framework 5.1 or PowerShell 7."
    }
    if (-not $env:LOCALAPPDATA -or -not (Test-Path $env:LOCALAPPDATA)) {
        throw "LOCALAPPDATA is not set or does not exist. Run this from a normal user session."
    }
    if ($env:PROCESSOR_ARCHITECTURE -eq 'ARM64' -or $env:PROCESSOR_ARCHITEW6432 -eq 'ARM64') {
        Write-Wrn "ARM64 Windows detected. opencv-python may have no native ARM64 wheel; x64 Python (emulated) is the safest choice."
    }
    try {
        $id = [Security.Principal.WindowsIdentity]::GetCurrent()
        $pr = New-Object Security.Principal.WindowsPrincipal($id)
        if ($pr.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
            Write-Wrn "Running as Administrator. badapple is installed for the account that runs this window only."
        }
    } catch {}
}

function Enable-Network {
    # Older Windows PowerShell defaults to TLS 1.0, which PyPI and python.org refuse.
    try {
        [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
    } catch {}
    # Use the system proxy with the current user's credentials (corporate networks).
    try {
        if ([Net.WebRequest]::DefaultWebProxy) {
            [Net.WebRequest]::DefaultWebProxy.Credentials = [Net.CredentialCache]::DefaultNetworkCredentials
        }
    } catch {}
}

function Test-Url([string]$Url) {
    try {
        $null = Invoke-WebRequest -Uri $Url -UseBasicParsing -Method Head -TimeoutSec 15 -ErrorAction Stop
        return $true
    } catch {
        # Any HTTP answer (even 403/404) means the network itself works.
        if ($_.Exception.Response) { return $true }
        return $false
    }
}

function Test-Internet {
    if (Test-Url 'https://pypi.org/simple/badapple/') {
        Write-Ok "Internet connection and pypi.org are reachable"
        return
    }
    $dnsOk = $false
    try { $null = [Net.Dns]::GetHostAddresses('pypi.org'); $dnsOk = $true } catch {}
    $msg = "Cannot reach https://pypi.org."
    if (-not $dnsOk) {
        $msg += " DNS lookup failed: you are probably offline. Check Wi-Fi/Ethernet and try again."
    } else {
        $msg += " DNS works, so a firewall, antivirus or proxy is blocking HTTPS."
        $msg += " Behind a proxy set it first, e.g.: `$env:HTTPS_PROXY='http://proxy:8080'"
    }
    throw $msg
}

function Get-FreeMB([string]$Path) {
    try {
        $root = [IO.Path]::GetPathRoot([IO.Path]::GetFullPath($Path))
        $drive = New-Object IO.DriveInfo($root)
        return [long][math]::Floor($drive.AvailableFreeSpace / 1MB)
    } catch {
        return [long]-1
    }
}

function Test-DiskSpace([int]$NeedMB) {
    $paths = @($env:LOCALAPPDATA, $env:TEMP) | Where-Object { $_ }
    $seen = @{}
    $minFree = [long]::MaxValue
    foreach ($p in $paths) {
        $root = try { [IO.Path]::GetPathRoot([IO.Path]::GetFullPath($p)) } catch { $null }
        if (-not $root -or $seen.ContainsKey($root)) { continue }
        $seen[$root] = $true
        $free = Get-FreeMB $p
        if ($free -lt 0) { Write-Wrn "Could not read free space on $root"; continue }
        if ($free -lt $minFree) { $minFree = $free }
        if ($free -lt $NeedMB) {
            throw "Not enough disk space on $root : $free MB free, about $NeedMB MB needed. Free some space (Disk Cleanup, empty Recycle Bin, delete %TEMP%) and run again."
        }
        Write-Ok "Disk $root has $free MB free (need ~$NeedMB MB)"
    }
    return $minFree
}

function Test-Memory {
    $freeMB = $null
    try {
        $os = Get-CimInstance -ClassName Win32_OperatingSystem -ErrorAction Stop
        $freeMB = [math]::Floor($os.FreePhysicalMemory / 1024)
    } catch {
        try {
            $os = Get-WmiObject -Class Win32_OperatingSystem -ErrorAction Stop
            $freeMB = [math]::Floor($os.FreePhysicalMemory / 1024)
        } catch {}
    }
    if ($null -eq $freeMB) { Write-Wrn "Could not read free memory, continuing anyway"; return }
    if ($freeMB -lt $script:BA.MinRamMB) {
        Write-Wrn "Only $freeMB MB RAM free. Installation should work, but close some programs if playback stutters."
    } else {
        Write-Ok "$freeMB MB RAM free"
    }
}

# ---------------------------------------------------------------------------
# PATH helpers (raw registry access keeps %VARIABLES% in the user PATH intact)
# ---------------------------------------------------------------------------
function Update-SessionPath {
    $all = @(
        [Environment]::GetEnvironmentVariable('Path', 'Machine'),
        [Environment]::GetEnvironmentVariable('Path', 'User'),
        $env:Path
    ) -join ';'
    $seen = @{}
    $out = New-Object System.Collections.Generic.List[string]
    foreach ($p in ($all -split ';')) {
        if ([string]::IsNullOrWhiteSpace($p)) { continue }
        $k = $p.Trim().TrimEnd('\').ToLowerInvariant()
        if ($seen.ContainsKey($k)) { continue }
        $seen[$k] = $true
        $out.Add($p.Trim())
    }
    $env:Path = $out -join ';'
}

function Send-EnvironmentChange {
    # Setting a user variable through .NET broadcasts WM_SETTINGCHANGE, so
    # Explorer and newly opened terminals pick up the new PATH without a reboot.
    try {
        [Environment]::SetEnvironmentVariable('BADAPPLE_WIN_REFRESH', '1', 'User')
        [Environment]::SetEnvironmentVariable('BADAPPLE_WIN_REFRESH', $null, 'User')
    } catch {}
}

function Get-UserPathKey {
    $key = [Microsoft.Win32.Registry]::CurrentUser.OpenSubKey('Environment', $true)
    if (-not $key) { $key = [Microsoft.Win32.Registry]::CurrentUser.CreateSubKey('Environment') }
    return $key
}

function Add-UserPath([string]$Dir) {
    if ([string]::IsNullOrWhiteSpace($Dir)) { return $false }
    $Dir = $Dir.Trim().TrimEnd('\')
    $changed = $false
    $key = Get-UserPathKey
    try {
        $raw = [string]$key.GetValue('Path', '', [Microsoft.Win32.RegistryValueOptions]::DoNotExpandEnvironmentNames)
        $parts = @($raw -split ';' | Where-Object { -not [string]::IsNullOrWhiteSpace($_) })
        $exists = $parts | Where-Object { [Environment]::ExpandEnvironmentVariables($_).Trim().TrimEnd('\') -ieq $Dir }
        if (-not $exists) {
            $new = (@($parts) + $Dir) -join ';'
            if ($new.Length -gt 2047) {
                Write-Wrn "Your user PATH is very long ($($new.Length) chars). Some old tools truncate PATH above 2047 chars."
            }
            $key.SetValue('Path', $new, [Microsoft.Win32.RegistryValueKind]::ExpandString)
            $changed = $true
        }
    } finally {
        $key.Close()
    }
    $inSession = ($env:Path -split ';') | Where-Object { $_.Trim().TrimEnd('\') -ieq $Dir }
    if (-not $inSession) { $env:Path = "$($env:Path.TrimEnd(';'));$Dir" }
    return $changed
}

function Remove-UserPath([string]$Dir) {
    if ([string]::IsNullOrWhiteSpace($Dir)) { return $false }
    $Dir = $Dir.Trim().TrimEnd('\')
    $changed = $false
    $key = Get-UserPathKey
    try {
        $raw = [string]$key.GetValue('Path', '', [Microsoft.Win32.RegistryValueOptions]::DoNotExpandEnvironmentNames)
        $parts = @($raw -split ';' | Where-Object { -not [string]::IsNullOrWhiteSpace($_) })
        $keep = @($parts | Where-Object { [Environment]::ExpandEnvironmentVariables($_).Trim().TrimEnd('\') -ine $Dir })
        if ($keep.Count -ne $parts.Count) {
            $key.SetValue('Path', ($keep -join ';'), [Microsoft.Win32.RegistryValueKind]::ExpandString)
            $changed = $true
        }
    } finally {
        $key.Close()
    }
    $env:Path = (($env:Path -split ';') | Where-Object { $_ -and ($_.Trim().TrimEnd('\') -ine $Dir) }) -join ';'
    return $changed
}

# ---------------------------------------------------------------------------
# Python discovery and installation
# ---------------------------------------------------------------------------
function Get-PythonInfo([string]$Exe, [string[]]$PreArgs = @()) {
    # No double quotes in the code: Windows PowerShell 5.1 mangles them for native programs.
    $code = "import sys,struct;print('%d.%d.%d|%d|%s'%(sys.version_info[0],sys.version_info[1],sys.version_info[2],struct.calcsize('P')*8,sys.executable))"
    try {
        $out = & $Exe @PreArgs -c $code 2>$null
        if ($LASTEXITCODE -ne 0 -or -not $out) { return $null }
        $line = ([string]($out | Select-Object -Last 1)).Trim()
        $parts = $line.Split('|')
        if ($parts.Count -lt 3) { return $null }
        if (-not (Test-Path -LiteralPath $parts[2])) { return $null }
        return [pscustomobject]@{
            Version = [version]$parts[0]
            Bits    = [int]$parts[1]
            Exe     = $parts[2]
        }
    } catch {
        return $null
    }
}

function Find-Python {
    $candidates = New-Object System.Collections.Generic.List[object]

    # 1) Whatever the user normally runs. The Microsoft Store "python.exe" alias
    #    stub fails the version probe below, so it is skipped automatically.
    foreach ($c in @(@{ n = 'py'; a = @('-3') }, @{ n = 'python3'; a = @() }, @{ n = 'python'; a = @() })) {
        $cmds = @(Get-Command $c.n -CommandType Application -ErrorAction SilentlyContinue)
        foreach ($cmd in $cmds) { $candidates.Add(@{ e = $cmd.Path; a = $c.a }) }
    }

    # 2) Usual install folders, in case Python is installed but not on PATH.
    $globs = @(
        (Join-Path $env:LOCALAPPDATA 'Programs\Python\Python3*\python.exe'),
        (Join-Path $env:LOCALAPPDATA 'Python\pythoncore-3*\python.exe'),
        (Join-Path $env:LOCALAPPDATA 'Python\bin\python.exe')
    )
    if ($env:ProgramFiles)        { $globs += (Join-Path $env:ProgramFiles 'Python3*\python.exe') }
    if (${env:ProgramFiles(x86)}) { $globs += (Join-Path ${env:ProgramFiles(x86)} 'Python3*\python.exe') }
    foreach ($g in $globs) {
        $found = @(Resolve-Path -Path $g -ErrorAction SilentlyContinue | Sort-Object -Property Path -Descending)
        foreach ($f in $found) { $candidates.Add(@{ e = $f.Path; a = @() }) }
    }

    $best64 = $null
    $best32 = $null
    $probed = @{}
    foreach ($c in $candidates) {
        $k = ($c.e + ' ' + ($c.a -join ' ')).ToLowerInvariant()
        if ($probed.ContainsKey($k)) { continue }
        $probed[$k] = $true
        $info = Get-PythonInfo $c.e $c.a
        if (-not $info) { continue }
        if ($info.Version -lt $script:BA.MinPython) {
            if (-not $script:OldPython) { $script:OldPython = $info }
            continue
        }
        if ($info.Bits -eq 64 -and -not $best64) { $best64 = $info }
        if ($info.Bits -ne 64 -and -not $best32) { $best32 = $info }
        if ($best64) { break }
    }
    if ($best64) { return $best64 }
    return $best32
}

function Install-PythonFromPythonOrg {
    $ver = if ($env:BADAPPLE_PYTHON_VERSION) { $env:BADAPPLE_PYTHON_VERSION } else { $script:BA.PyFallback }
    $isArm = ($env:PROCESSOR_ARCHITECTURE -eq 'ARM64' -or $env:PROCESSOR_ARCHITEW6432 -eq 'ARM64')
    $suffix = if (-not [Environment]::Is64BitOperatingSystem) { '' } elseif ($isArm) { '-arm64' } else { '-amd64' }
    $url = "https://www.python.org/ftp/python/$ver/python-$ver$suffix.exe"
    $tmp = Join-Path $env:TEMP "badapple-python-$ver$suffix.exe"

    Write-Info "Downloading $url"
    try {
        Invoke-WebRequest -Uri $url -OutFile $tmp -UseBasicParsing -TimeoutSec 600 -ErrorAction Stop
    } catch {
        throw "Could not download the Python installer ($($_.Exception.Message)). Install Python manually from https://www.python.org/downloads/ (tick 'Add python.exe to PATH') and run this again."
    }

    if (-not (Test-Path $tmp) -or (Get-Item $tmp).Length -lt 5MB) {
        Remove-Item $tmp -Force -ErrorAction SilentlyContinue
        throw "The downloaded Python installer looks broken (file too small). Check your connection and try again."
    }

    # Refuse to run anything that is not signed by the Python Software Foundation.
    $sig = Get-AuthenticodeSignature -FilePath $tmp
    if ($sig.Status -ne 'Valid' -or $sig.SignerCertificate.Subject -notlike '*Python Software Foundation*') {
        Remove-Item $tmp -Force -ErrorAction SilentlyContinue
        throw "The Python installer signature could not be verified (status: $($sig.Status)). Aborting for safety."
    }
    Write-Ok "Installer signature verified (Python Software Foundation)"

    Write-Info "Installing Python $ver for the current user (no admin needed), this can take a minute..."
    $installArgs = @('/quiet', 'InstallAllUsers=0', 'PrependPath=1', 'Include_pip=1', 'Include_launcher=1',
              'InstallLauncherAllUsers=0', 'Include_test=0', 'Include_doc=0', 'SimpleInstall=1')
    $proc = Start-Process -FilePath $tmp -ArgumentList $installArgs -Wait -PassThru
    Remove-Item $tmp -Force -ErrorAction SilentlyContinue
    switch ($proc.ExitCode) {
        0     { }
        3010  { Write-Wrn "Python installed; Windows wants a restart at some point (not needed for badapple)." }
        1602  { throw "Python installation was cancelled." }
        1618  { throw "Another installation is already running. Wait for it to finish and run this again." }
        default { throw "The Python installer failed with exit code $($proc.ExitCode). Install Python manually from https://www.python.org/downloads/ and run this again." }
    }
}

function Install-Python {
    $min = $script:BA.MinPython
    if ($script:OldPython) {
        Write-Wrn "Found Python $($script:OldPython.Version) at $($script:OldPython.Exe), but $min or newer is needed."
    } else {
        Write-Wrn "No working Python $min+ found (the Microsoft Store shortcut does not count)."
    }
    if (-not (Confirm-Action "Install Python 3.13 now? (per-user, no admin, ~150 MB)")) {
        throw "Python is required. Install it from https://www.python.org/downloads/ (tick 'Add python.exe to PATH') and run this installer again."
    }

    $null = Test-DiskSpace ($script:BA.NeedMB + $script:BA.NeedMBPython)

    $winget = Get-Command winget -CommandType Application -ErrorAction SilentlyContinue
    if ($winget) {
        Write-Info "Installing Python with winget ($($script:BA.WingetId))..."
        & $winget.Path install --id $script:BA.WingetId -e --scope user --silent --accept-package-agreements --accept-source-agreements
        $wingetCode = $LASTEXITCODE
        Update-SessionPath
        $py = Find-Python
        if ($py) { return $py }
        Write-Wrn "winget finished with code $wingetCode but Python is still not usable. Trying the python.org installer..."
    } else {
        Write-Info "winget not available, using the official python.org installer."
    }

    Install-PythonFromPythonOrg
    Update-SessionPath
    $py = Find-Python
    if (-not $py) {
        throw "Python was installed but cannot be started from this window. Close this window, open a new PowerShell and run the installer again."
    }
    return $py
}

# ---------------------------------------------------------------------------
# pip
# ---------------------------------------------------------------------------
function Test-Pip([string]$Py) {
    & $Py -m pip --version *> $null
    return ($LASTEXITCODE -eq 0)
}

function Initialize-Pip($PyInfo) {
    $py = $PyInfo.Exe
    if (Test-Pip $py) {
        $v = (& $py -m pip --version 2>$null | Select-Object -First 1)
        Write-Ok "pip works ($v)"
        return
    }

    Write-Wrn "pip is not installed for this Python. Trying ensurepip..."
    & $py -m ensurepip --upgrade --default-pip
    if (Test-Pip $py) { Write-Ok "pip installed with ensurepip"; return }

    Write-Wrn "ensurepip did not work. Trying the official get-pip.py..."
    $minor = "$($PyInfo.Version.Major).$($PyInfo.Version.Minor)"
    $url = if ($minor -eq '3.9') { 'https://bootstrap.pypa.io/pip/3.9/get-pip.py' } else { 'https://bootstrap.pypa.io/get-pip.py' }
    $tmp = Join-Path $env:TEMP 'badapple-get-pip.py'
    try {
        Invoke-WebRequest -Uri $url -OutFile $tmp -UseBasicParsing -TimeoutSec 120 -ErrorAction Stop
    } catch {
        throw "Could not download get-pip.py ($($_.Exception.Message))."
    }
    & $py $tmp --user --no-warn-script-location
    Remove-Item $tmp -Force -ErrorAction SilentlyContinue
    if (Test-Pip $py) { Write-Ok "pip installed with get-pip.py"; return }

    throw "pip could not be installed. Reinstall Python from https://www.python.org/downloads/ with the 'pip' option ticked, then run this again."
}

function Get-PythonScriptDirs([string]$Py) {
    $code = "import sysconfig,os;print(sysconfig.get_path('scripts'));print(sysconfig.get_path('scripts',os.name+'_user'))"
    $out = & $Py -c $code 2>$null
    if ($LASTEXITCODE -ne 0) { return @() }
    return @($out | ForEach-Object { ([string]$_).Trim() } | Where-Object { $_ })
}

# ---------------------------------------------------------------------------
# badapple package
# ---------------------------------------------------------------------------
function Install-BadAppleProject([string]$Py, [long]$FreeMB) {
    $base = @('-m', 'pip', 'install', '--upgrade', '--disable-pip-version-check',
              '--no-warn-script-location', '--timeout', '60', '--retries', '5')
    if ($FreeMB -ge 0 -and $FreeMB -lt $script:BA.LowDiskMB) {
        Write-Info "Disk space is tight, installing without the pip cache."
        $base += '--no-cache-dir'
    }
    $pkg = $script:BA.Package

    Write-Info "Downloading badapple + numpy + opencv-python (~135 MB), please wait..."
    & $Py @base $pkg
    if ($LASTEXITCODE -eq 0) { return }

    Write-Wrn "Install failed, retrying as a per-user install..."
    & $Py @base '--user' $pkg
    if ($LASTEXITCODE -eq 0) { return }

    Write-Wrn "Still failing, upgrading pip and trying once more..."
    & $Py -m pip install --upgrade --user --disable-pip-version-check --no-warn-script-location pip
    & $Py @base '--user' $pkg
    if ($LASTEXITCODE -eq 0) { return }

    throw ("pip could not install '$pkg'. Common causes: connection dropped (just run again), " +
           "disk full, antivirus blocking files in AppData, or a proxy/SSL-inspecting firewall " +
           "(set `$env:HTTPS_PROXY or ask IT). Read the pip error above for details.")
}

function Test-BadAppleProject([string]$Py) {
    & $Py -c "import importlib.util,sys;sys.exit(0 if importlib.util.find_spec('badapple') else 1)" 2>$null
    if ($LASTEXITCODE -ne 0) {
        throw "The badapple package was installed but Python cannot find it. Run the installer again; if it keeps failing, open an issue at $($script:BA.Repo)/issues"
    }
    $cv = & $Py -c "import cv2;print(cv2.__version__)" 2>&1
    if ($LASTEXITCODE -ne 0) {
        $text = ($cv | Out-String)
        if ($text -match 'DLL load failed|ImportError: DLL') {
            throw "OpenCV cannot load its DLLs. Install the Microsoft Visual C++ Redistributable (https://aka.ms/vs/17/release/vc_redist.x64.exe) and run badapple again."
        }
        throw "OpenCV (cv2) failed to import:`n$text"
    }
    Write-Ok "badapple and OpenCV $(([string]($cv | Select-Object -Last 1)).Trim()) import correctly"
}

# ---------------------------------------------------------------------------
# The "badapple" command
# ---------------------------------------------------------------------------
function Get-CmdSafePath([string]$Path) {
    # .cmd files are read in the OEM code page, so non-ASCII user names (Omer, Sukru...)
    # would break. Replacing the profile part with %LOCALAPPDATA% / %USERPROFILE% avoids that.
    foreach ($v in @('LOCALAPPDATA', 'APPDATA', 'USERPROFILE')) {
        $val = [Environment]::GetEnvironmentVariable($v)
        if ($val -and $Path.StartsWith($val, [StringComparison]::OrdinalIgnoreCase)) {
            return "%$v%" + $Path.Substring($val.Length)
        }
    }
    return $Path
}

function Install-CommandShim([string]$Py) {
    $bin = $script:BA.BinDir
    $null = New-Item -ItemType Directory -Force -Path $bin
    $target = Get-CmdSafePath $Py
    if ($target -match '[^\x20-\x7E]') {
        Write-Wrn "Python path has non-ASCII characters; badapple.cmd will use the 'py' launcher instead."
        $line = 'py -3 -m badapple %*'
    } else {
        $line = "`"$target`" -m badapple %*"
    }
    $content = "@echo off`r`nrem Created by badapple-win - $($script:BA.Repo)`r`n$line`r`n"
    [IO.File]::WriteAllText((Join-Path $bin 'badapple.cmd'), $content, [Text.Encoding]::ASCII)
    if (Add-UserPath $bin) { $script:PathChanged = $true }
    Write-Ok "Created $bin\badapple.cmd (works in cmd, PowerShell and Windows Terminal)"
}

function Get-ProfilePaths {
    $docs = [Environment]::GetFolderPath('MyDocuments')   # follows OneDrive redirection
    if (-not $docs) { return @() }
    $list = @(Join-Path $docs 'WindowsPowerShell\profile.ps1')
    $pwsh7Dir = Join-Path $docs 'PowerShell'
    if ((Get-Command pwsh -ErrorAction SilentlyContinue) -or (Test-Path $pwsh7Dir) -or $PSVersionTable.PSVersion.Major -ge 6) {
        $list += (Join-Path $pwsh7Dir 'profile.ps1')
    }
    return $list
}

function Remove-ProfileBlock([string]$Text) {
    $pattern = '(?s)(\r?\n)?' + [regex]::Escape($script:BA.MarkerStart) + '.*?' + [regex]::Escape($script:BA.MarkerEnd) + '(\r?\n)?'
    return [regex]::Replace($Text, $pattern, "`r`n").TrimEnd()
}

function Write-ProfileText([string]$Path, [string]$Text) {
    $dir = Split-Path -Parent $Path
    if (-not (Test-Path $dir)) { $null = New-Item -ItemType Directory -Force -Path $dir }
    # UTF-8 with BOM: Windows PowerShell 5.1 and PowerShell 7 both read it correctly.
    [IO.File]::WriteAllText($Path, $Text, (New-Object Text.UTF8Encoding($true)))
}

function Install-ProfileHook([string]$Py) {
    $pyLit = $Py.Replace("'", "''")
    $fnBody = "if (Test-Path -LiteralPath '$pyLit') { & '$pyLit' -m badapple @args } else { python -m badapple @args }"

    # Available right now in this window, no restart needed.
    Set-Item -Path 'function:global:badapple' -Value ([scriptblock]::Create($fnBody))

    $policy = [string](Get-ExecutionPolicy)
    if ($policy -in @('Restricted', 'AllSigned')) {
        Write-Info "Execution policy is '$policy', so PowerShell profiles do not load. Skipping the profile; badapple.cmd covers it."
        return
    }

    $block = @(
        $script:BA.MarkerStart,
        "# Added by badapple-win ($($script:BA.Repo)). Run the uninstaller or delete this block to undo.",
        "function badapple { $fnBody }",
        $script:BA.MarkerEnd
    ) -join "`r`n"

    foreach ($p in (Get-ProfilePaths)) {
        try {
            $old = ''
            if (Test-Path -LiteralPath $p) { $old = [string](Get-Content -LiteralPath $p -Raw -ErrorAction Stop) }
            $clean = Remove-ProfileBlock $old
            $new = if ($clean) { "$clean`r`n`r`n$block`r`n" } else { "$block`r`n" }
            Write-ProfileText $p $new
            Write-Ok "Profile hook written: $p"
        } catch {
            Write-Wrn "Could not update $p ($($_.Exception.Message)). badapple.cmd still works."
        }
    }
}

# ---------------------------------------------------------------------------
# Uninstall
# ---------------------------------------------------------------------------
function Invoke-Uninstall {
    Write-Step "Removing badapple"

    foreach ($p in (Get-ProfilePaths)) {
        if (-not (Test-Path -LiteralPath $p)) { continue }
        try {
            $old = [string](Get-Content -LiteralPath $p -Raw -ErrorAction Stop)
            if ($old -and $old.Contains($script:BA.MarkerStart)) {
                $clean = Remove-ProfileBlock $old
                Write-ProfileText $p $(if ($clean) { "$clean`r`n" } else { '' })
                Write-Ok "Profile hook removed: $p"
            }
        } catch {
            Write-Wrn "Could not clean $p ($($_.Exception.Message))"
        }
    }

    if (Remove-UserPath $script:BA.BinDir) { Write-Ok "Removed $($script:BA.BinDir) from PATH" }
    if (Test-Path $script:BA.BaseDir) {
        Remove-Item -LiteralPath $script:BA.BaseDir -Recurse -Force -ErrorAction SilentlyContinue
        Write-Ok "Deleted $($script:BA.BaseDir)"
    }
    Remove-Item -Path 'function:global:badapple' -ErrorAction SilentlyContinue

    $py = Find-Python
    if ($py) {
        & $py.Exe -m pip uninstall -y --disable-pip-version-check $script:BA.Package
        if ($LASTEXITCODE -eq 0) { Write-Ok "PyPI package 'badapple' uninstalled" }
    }
    Send-EnvironmentChange

    Write-Host ""
    Write-Host "  Done. Python, numpy and opencv-python were left installed." -ForegroundColor Green
    Write-Host "  To remove them too: python -m pip uninstall numpy opencv-python" -ForegroundColor DarkGray
}

# ---------------------------------------------------------------------------
# Main
# ---------------------------------------------------------------------------
function Invoke-BadAppleSetup([bool]$DoUninstall, [bool]$AutoYes, [bool]$SkipProfile) {
    # Native tools write progress to stderr; never let that abort the script.
    $ErrorActionPreference = 'Continue'
    # The PowerShell 5.1 progress bar makes downloads up to 10x slower.
    $ProgressPreference = 'SilentlyContinue'
    $script:AutoYes = $AutoYes
    $script:PathChanged = $false

    Show-Banner
    Test-Platform
    Enable-Network

    if ($DoUninstall) { Invoke-Uninstall; return }

    Write-Step "1/6  Checking the system"
    Test-Internet
    $freeMB = Test-DiskSpace $script:BA.NeedMB
    Test-Memory

    Write-Step "2/6  Looking for Python $($script:BA.MinPython)+"
    $py = Find-Python
    if (-not $py) { $py = Install-Python }
    Write-Ok "Python $($py.Version) ($($py.Bits)-bit): $($py.Exe)"
    if ($py.Bits -ne 64) {
        Write-Wrn "32-bit Python: recent numpy/opencv wheels may be missing. 64-bit Python is recommended."
    }

    Write-Step "3/6  Checking pip"
    Initialize-Pip $py

    Write-Step "4/6  Fixing PATH (python, pip)"
    $pyDir = Split-Path -Parent $py.Exe
    if ($pyDir -notmatch '\\WindowsApps(\\|$)') {
        if (Add-UserPath $pyDir) { $script:PathChanged = $true; Write-Ok "Added $pyDir" }
    }
    foreach ($d in (Get-PythonScriptDirs $py.Exe)) {
        if (-not (Test-Path -LiteralPath $d)) { $null = New-Item -ItemType Directory -Force -Path $d -ErrorAction SilentlyContinue }
        if (Add-UserPath $d) { $script:PathChanged = $true; Write-Ok "Added $d" }
    }
    Write-Ok "python and pip are on PATH"

    Write-Step "5/6  Installing badapple from PyPI"
    Install-BadAppleProject $py.Exe $freeMB
    Test-BadAppleProject $py.Exe

    Write-Step "6/6  Creating the 'badapple' command"
    Install-CommandShim $py.Exe
    if ($SkipProfile) {
        Set-Item -Path 'function:global:badapple' -Value ([scriptblock]::Create("& '$($py.Exe.Replace("'", "''"))' -m badapple @args"))
        Write-Info "Skipping profile files (-NoProfile)."
    } else {
        Install-ProfileHook $py.Exe
    }
    if ($script:PathChanged) { Send-EnvironmentChange }

    Write-Host ""
    Write-Host "  ============================================" -ForegroundColor Green
    Write-Host "   Installed! Type  badapple  and enjoy." -ForegroundColor Green
    Write-Host "  ============================================" -ForegroundColor Green
    Write-Host "   badapple --help      all options" -ForegroundColor DarkGray
    Write-Host "   Ctrl+C               stop playback" -ForegroundColor DarkGray
    if (-not $env:WT_SESSION) {
        Write-Host ""
        Write-Wrn "Tip: Windows Terminal with a monospace font (Cascadia Mono) looks and runs much better than the old console."
    }
    try {
        $w = $Host.UI.RawUI.WindowSize.Width
        if ($w -and $w -lt 80) { Write-Wrn "Your window is only $w columns wide; maximize it for a sharper picture." }
    } catch {}
    Write-Host ""
}

# Entry point. No 'exit' anywhere: with irm | iex that would close the user's window.
$__baUninstall = [bool]$Uninstall -or ($env:BADAPPLE_UNINSTALL -in @('1', 'true', 'yes'))
$__baYes       = [bool]$Yes       -or ($env:BADAPPLE_YES -in @('1', 'true', 'yes'))
$__baNoProfile = [bool]$NoProfile -or ($env:BADAPPLE_NO_PROFILE -in @('1', 'true', 'yes'))
try {
    Invoke-BadAppleSetup -DoUninstall $__baUninstall -AutoYes $__baYes -SkipProfile $__baNoProfile
} catch {
    Write-Host ""
    Write-Bad $_.Exception.Message
    Write-Host ""
    Write-Host "    Nothing was broken; fix the problem above and run the same command again." -ForegroundColor DarkGray
    Write-Host "    Still stuck? $($script:BA.Repo)/issues" -ForegroundColor DarkGray
    Write-Host ""
}
