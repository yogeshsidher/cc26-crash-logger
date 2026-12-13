param(
    [string]$GameDir = $PSScriptRoot
)

$ErrorActionPreference = "SilentlyContinue"
$created = $false
$mutex = New-Object System.Threading.Mutex($true, "Local\CC26CrashLoggerBg", [ref]$created)
if (-not $created) {
    exit 0
}

try {
    if (-not $GameDir) { $GameDir = (Get-Location).Path }
    $logDir = Join-Path $GameDir "cc26_logs"
    if (-not (Test-Path $logDir)) {
        New-Item -ItemType Directory -Path $logDir -Force | Out-Null
    }

    $envLog = Join-Path $logDir "session_env.log"
    $diagLog = Join-Path $logDir "diag_trace.log"
    $crashLog = Join-Path $logDir "last_crash.txt"
    $winEvtLog = Join-Path $logDir "windows_crash_event.txt"
    $outZip = Join-Path $logDir "cc26_crash_report.zip"
    $startTime = Get-Date

    function Write-Env($line) {
        $stamp = (Get-Date).ToString("yyyy-MM-dd HH:mm:ss")
        Add-Content -Path $envLog -Value "[$stamp] $line" -Encoding UTF8
    }

    "=== CC26 Crash Logger Session ===" | Set-Content -Path $envLog -Encoding UTF8
    Write-Env ("GameDir: " + $GameDir)
    $os = Get-CimInstance Win32_OperatingSystem
    if ($os) {
        Write-Env ("OS: " + $os.Caption + " Build " + $os.BuildNumber + " (" + $os.OSArchitecture + ")")
    }
    $cpu = Get-CimInstance Win32_Processor | Select-Object -First 1
    if ($cpu) {
        Write-Env ("CPU: " + $cpu.Name)
    }
    $gpu = Get-CimInstance Win32_VideoController | Select-Object -First 1
    if ($gpu) {
        Write-Env ("GPU: " + $gpu.Name + " Driver " + $gpu.DriverVersion)
    }

    foreach ($dllName in @("CricketCaptain.exe", "SDL2.dll", "SDL2_orig.dll")) {
        $p = Join-Path $GameDir $dllName
        if (Test-Path $p) {
            $fi = Get-Item $p
            $h = (Get-FileHash $p -Algorithm SHA256).Hash
            Write-Env ("File: " + $dllName + " Size=" + $fi.Length + " Modified=" + $fi.LastWriteTime.ToString("s") + " SHA256=" + $h)
        } else {
            Write-Env ("File: " + $dllName + " MISSING")
        }
    }

    Write-Env "Waiting for CricketCaptain.exe to start..."
    $proc = $null
    $waitStart = Get-Date
    while ($null -eq $proc) {
        $proc = Get-Process -Name "CricketCaptain" -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($null -eq $proc) {
            if (((Get-Date) - $waitStart).TotalMinutes -ge 15) {
                Write-Env "Timed out waiting for CricketCaptain.exe (15m). Exiting."
                exit 0
            }
            Start-Sleep -Milliseconds 500
        }
    }

    Write-Env ("Detected CricketCaptain.exe PID=" + $proc.Id + " Path=" + $proc.Path)
    $gamePid = $proc.Id

    # Monitor until CricketCaptain.exe exits
    while ($true) {
        $alive = Get-Process -Id $gamePid -ErrorAction SilentlyContinue
        if ($null -eq $alive) {
            break
        }
        Start-Sleep -Milliseconds 750
    }

    Write-Env ("CricketCaptain.exe PID=" + $gamePid + " exited.")

    # Wait briefly for Windows Error Reporting / Event Viewer to flush any crash record
    Start-Sleep -Seconds 2

    $events = Get-WinEvent -FilterHashtable @{
        LogName   = "Application"
        Id        = 1000, 1001
        StartTime = $startTime
    } -ErrorAction SilentlyContinue | Where-Object {
        $_.Message -match "CricketCaptain|SDL2"
    } | Select-Object -First 10

    if ($events) {
        "=== Windows Application Crash Events ===" | Set-Content -Path $winEvtLog -Encoding UTF8
        foreach ($ev in $events) {
            Add-Content -Path $winEvtLog -Value ("[" + $ev.TimeCreated.ToString("s") + "] ID=" + $ev.Id) -Encoding UTF8
            Add-Content -Path $winEvtLog -Value $ev.Message -Encoding UTF8
            Add-Content -Path $winEvtLog -Value "----------------------------------------" -Encoding UTF8
        }
        Write-Env "Captured Windows Event Viewer crash entries."
    } else {
        Write-Env "No Windows Application crash events found for this session."
    }

    # Package all available logs into cc26_logs\cc26_crash_report.zip
    $filesToZip = @()
    foreach ($f in @($envLog, $diagLog, $crashLog, $winEvtLog)) {
        if (Test-Path $f) {
            $filesToZip += $f
        }
    }
    if ($filesToZip.Count -gt 0) {
        try {
            Add-Type -AssemblyName System.IO.Compression
            Add-Type -AssemblyName System.IO.Compression.FileSystem
            $tmpZip = Join-Path $env:TEMP ("cc26_crash_report_" + [guid]::NewGuid().ToString("N") + ".zip")
            $fsOut = [System.IO.File]::Open($tmpZip, [System.IO.FileMode]::Create, [System.IO.FileAccess]::ReadWrite, [System.IO.FileShare]::None)
            $zip = New-Object System.IO.Compression.ZipArchive($fsOut, [System.IO.Compression.ZipArchiveMode]::Create, $false)
            foreach ($src in $filesToZip) {
                $entryName = [System.IO.Path]::GetFileName($src)
                $entry = $zip.CreateEntry($entryName, [System.IO.Compression.CompressionLevel]::Optimal)
                $inStream = [System.IO.File]::Open($src, [System.IO.FileMode]::Open, [System.IO.FileAccess]::Read, [System.IO.FileShare]::ReadWrite)
                $outStream = $entry.Open()
                $inStream.CopyTo($outStream)
                $outStream.Dispose()
                $inStream.Dispose()
            }
            $zip.Dispose()
            $fsOut.Dispose()
            if (Test-Path $outZip) { Remove-Item $outZip -Force }
            Move-Item -Path $tmpZip -Destination $outZip -Force
            Write-Env ("Created zip: " + $outZip)
        } catch {
            Write-Env ("Zip failed: " + $_.Exception.Message)
        }
    }
}
finally {
    if ($mutex) {
        $mutex.ReleaseMutex() | Out-Null
        $mutex.Dispose()
    }
}
