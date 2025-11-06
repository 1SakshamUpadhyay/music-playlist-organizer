# Interactive helper to build and run the project (PowerShell)
# Usage: open PowerShell in the project root and run: .\run.ps1

$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$src = Join-Path $root 'src\playlist.c'
$buildDir = Join-Path $root 'build'
$exePath = Join-Path $buildDir 'playlist.exe'
$webDir = Join-Path $root 'web'
$serverProcess = $null
$port = 8000

if (-not (Test-Path $buildDir)) {
    New-Item -ItemType Directory -Path $buildDir | Out-Null
}

function Show-Menu {
    Clear-Host
    Write-Host "Project helper - step-by-step runner" -ForegroundColor Cyan
    Write-Host "1) Compile C with gcc (MinGW/MSYS2)"
    Write-Host "2) Compile C with cl (Visual Studio)"
    Write-Host "3) Run compiled executable"
    Write-Host "4) Open web/index.html in default browser"
    Write-Host "5) Serve web/ with Python (background)"
    Write-Host "6) Stop background web server (if running)"
    Write-Host "7) Show quick verification checks"
    Write-Host "8) Exit"
}

function Compile-GCC {
    $gcc = Get-Command gcc -ErrorAction SilentlyContinue
    if (-not $gcc) {
        Write-Host "gcc not found on PATH. Install MinGW/MSYS2 or use Visual Studio (cl)." -ForegroundColor Yellow
        return
    }
    try {
        Write-Host "Compiling $src with gcc..."
        & gcc $src -o $exePath -Wall || throw $LASTEXITCODE
        Write-Host "Built: $exePath" -ForegroundColor Green
    } catch {
        Write-Host "Compilation failed: $_" -ForegroundColor Red
    }
}

function Compile-CL {
    $cl = Get-Command cl -ErrorAction SilentlyContinue
    if (-not $cl) {
        Write-Host "cl.exe not found on PATH. Open 'Developer Command Prompt' or run vcvarsvars.bat first." -ForegroundColor Yellow
        return
    }
    try {
        Write-Host "Compiling $src with cl..."
        # cl writes output in the current directory, set /Fe to place exe in build
        & cl /nologo /Fe:$exePath $src || throw $LASTEXITCODE
        Write-Host "Built: $exePath" -ForegroundColor Green
    } catch {
        Write-Host "Compilation failed: $_" -ForegroundColor Red
    }
}

function Run-Exe {
    if (-not (Test-Path $exePath)) {
        Write-Host "Executable not found. Compile first (option 1 or 2)." -ForegroundColor Yellow
        return
    }
    Write-Host "Running: $exePath" -ForegroundColor Cyan
    & $exePath
}

function Open-Web {
    $index = Join-Path $webDir 'index.html'
    if (-not (Test-Path $index)) { Write-Host "$index not found." -ForegroundColor Red; return }
    Start-Process $index
    Write-Host "Opened $index in default browser." -ForegroundColor Green
}

function Serve-Python {
    $py = (Get-Command python -ErrorAction SilentlyContinue) -or (Get-Command py -ErrorAction SilentlyContinue)
    if (-not $py) { Write-Host "Python not found on PATH. Install Python 3." -ForegroundColor Yellow; return }
    if ($serverProcess -and -not $serverProcess.HasExited) { Write-Host "Server already running (PID $($serverProcess.Id))." -ForegroundColor Yellow; return }
    Write-Host "Starting Python HTTP server on port $port (serving $webDir) ..."
    $proc = Start-Process -FilePath $py.Source -ArgumentList "-m","http.server","$port" -WorkingDirectory $webDir -PassThru -WindowStyle Minimized
    if ($proc) {
        $global:serverProcess = $proc
        Write-Host "Server started (PID $($proc.Id)). Open http://localhost:$port" -ForegroundColor Green
    } else {
        Write-Host "Failed to start server." -ForegroundColor Red
    }
}

function Stop-Server {
    if (-not $serverProcess) { Write-Host "No server known to this script." -ForegroundColor Yellow; return }
    try {
        if (-not $serverProcess.HasExited) {
            Stop-Process -Id $serverProcess.Id -ErrorAction Stop
            Write-Host "Stopped server (PID $($serverProcess.Id))." -ForegroundColor Green
        } else {
            Write-Host "Server process already exited." -ForegroundColor Yellow
        }
    } catch {
        Write-Host "Failed to stop server: $_" -ForegroundColor Red
    }
    $global:serverProcess = $null
}

function Quick-Checks {
    Write-Host "Quick verification:" -ForegroundColor Cyan
    Write-Host " - playlist.c exists: " -NoNewline; Write-Host (Test-Path $src)
    Write-Host " - build dir exists: " -NoNewline; Write-Host (Test-Path $buildDir)
    Write-Host " - exe exists: " -NoNewline; Write-Host (Test-Path $exePath)
    Write-Host " - web/index.html exists: " -NoNewline; Write-Host (Test-Path (Join-Path $webDir 'index.html'))
    Write-Host " - python available: " -NoNewline; Write-Host ((Get-Command python -ErrorAction SilentlyContinue) -ne $null -or (Get-Command py -ErrorAction SilentlyContinue) -ne $null)
    Write-Host " - gcc available: " -NoNewline; Write-Host ((Get-Command gcc -ErrorAction SilentlyContinue) -ne $null)
    Write-Host " - cl available: " -NoNewline; Write-Host ((Get-Command cl -ErrorAction SilentlyContinue) -ne $null)
}

# Main loop
while ($true) {
    Show-Menu
    $choice = Read-Host "Select an option (1-8)"
    switch ($choice) {
        '1' { Compile-GCC; Read-Host 'Press Enter to continue...' }
        '2' { Compile-CL; Read-Host 'Press Enter to continue...' }
        '3' { Run-Exe; Read-Host 'Press Enter to continue...' }
        '4' { Open-Web; Read-Host 'Press Enter to continue...' }
        '5' { Serve-Python; Read-Host 'Press Enter to continue...' }
        '6' { Stop-Server; Read-Host 'Press Enter to continue...' }
        '7' { Quick-Checks; Read-Host 'Press Enter to continue...' }
        '8' { break }
        default { Write-Host 'Invalid selection.' -ForegroundColor Red; Start-Sleep -Seconds 1 }
    }
}

Write-Host "Exiting. If a background server was started, stop it using option 6 or run Stop-Process with the PID shown earlier." -ForegroundColor Cyan
