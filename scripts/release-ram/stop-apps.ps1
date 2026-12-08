<#
.SYNOPSIS
  Closes the apps that hold RAM on a Windows developer machine.

.DESCRIPTION
  Part of the "Release RAM" task, see docs/Release-RAM.md. Each app is closed politely first (CloseMainWindow, so the app
  can save), then killed when it is still alive after -GraceSeconds. With -DryRun nothing is closed, the script only lists
  what it would close.

  Two lists: -Apps are process names; -Keywords are matched (case-insensitive) against the process name and the file's
  product, company and description, so "jetbrains" finds idea64, pycharm64 and the other JetBrains IDEs, and "baidu" finds
  every Baidu app. The command line and the path are not matched, so an editor's helper process that only lives in a
  folder named after an extension is not closed. Never closed: this script's own process tree, the shell, services
  (session 0) and programs under the Windows folder; a keyword that matches only those finds nothing.

.PARAMETER Apps
  Process names without ".exe". Default: Obsidian, studio64 (Android Studio), chrome, msedge, llama-server.
.PARAMETER Keywords
  Default: baidu, copilot, jetbrains (the owner's order of 2026-12-02).
.PARAMETER IncludeOneDrive
  Also close OneDrive. Off by default: repositories can live in OneDrive, and closing it pauses their sync.

.EXAMPLE
  pwsh -File scripts/release-ram/stop-apps.ps1 -DryRun
  pwsh -File scripts/release-ram/stop-apps.ps1 -Apps obsidian,chrome -Keywords @()
#>
[CmdletBinding()]
param(
    [string[]]$Apps = @('Obsidian', 'studio64', 'chrome', 'msedge', 'llama-server'),
    [string[]]$Keywords = @('baidu', 'copilot', 'jetbrains'),
    [switch]$IncludeOneDrive,
    [int]$GraceSeconds = 8,
    [switch]$DryRun
)

$ErrorActionPreference = 'Continue'
$totalMb = 0

# Never close this script, its parents (the shell, the agent that runs it) or the Windows shell.
$protected = @{}
$cursor = Get-CimInstance Win32_Process -Filter "ProcessId=$PID" -ErrorAction SilentlyContinue
while ($cursor -and -not $protected.ContainsKey([int]$cursor.ProcessId)) {
    $protected[[int]$cursor.ProcessId] = $true
    $cursor = Get-CimInstance Win32_Process -Filter "ProcessId=$($cursor.ParentProcessId)" -ErrorAction SilentlyContinue
}
$protectedNames = @('explorer', 'pwsh', 'powershell', 'cmd', 'conhost', 'WindowsTerminal', 'OpenConsole', 'claude', 'System', 'Idle')

$names = [System.Collections.Generic.List[string]]::new()
foreach ($a in $Apps) { $names.Add($a) }
if ($IncludeOneDrive) { $names.Add('OneDrive') }
if ($Keywords.Count -gt 0) {
    $pattern = ($Keywords | ForEach-Object { [regex]::Escape($_) }) -join '|'
    foreach ($p in Get-Process -ErrorAction SilentlyContinue) {
        if ($protectedNames -contains $p.ProcessName -or $p.SessionId -eq 0) { continue }  # services run in session 0
        $info = $null
        try { $info = $p.MainModule.FileVersionInfo } catch { continue }  # no access: a system or elevated process
        if ($info.FileName -like "$env:windir\*") { continue }  # Windows itself
        $text = @($p.ProcessName, $info.ProductName, $info.CompanyName, $info.FileDescription) -join ' '
        if ($text -match $pattern -and -not $names.Contains($p.ProcessName)) { $names.Add($p.ProcessName) }
    }
}

foreach ($name in $names) {
    $procs = @(Get-Process -Name $name -ErrorAction SilentlyContinue | Where-Object { -not $protected.ContainsKey($_.Id) })
    if ($procs.Count -eq 0) {
        Write-Host "[skip] $name is not running"
        continue
    }
    $mb = [math]::Round(($procs | Measure-Object WorkingSet64 -Sum).Sum / 1MB)
    $totalMb += $mb
    if ($DryRun) {
        Write-Host "[dry-run] would close $name ($($procs.Count) processes, about $mb MB)"
        continue
    }
    Write-Host "[close] $name ($($procs.Count) processes, about $mb MB)"
    foreach ($p in $procs) {
        if ($p.MainWindowHandle -ne 0) { [void]$p.CloseMainWindow() }
    }
    $deadline = (Get-Date).AddSeconds($GraceSeconds)
    while ((Get-Date) -lt $deadline -and (Get-Process -Name $name -ErrorAction SilentlyContinue | Where-Object { -not $protected.ContainsKey($_.Id) })) {
        Start-Sleep -Milliseconds 500
    }
    $left = @(Get-Process -Name $name -ErrorAction SilentlyContinue | Where-Object { -not $protected.ContainsKey($_.Id) })
    if ($left.Count -gt 0) {
        Write-Host "[kill] $name still alive after $GraceSeconds s"
        # taskkill /T also ends the helper processes of the app (Chrome and Edge start dozens).
        foreach ($p in $left) { & taskkill.exe /PID $p.Id /T /F 2>&1 | Out-Null }
    }
}

Write-Host "[done] apps: about $totalMb MB were held$(if ($DryRun) { ' (dry run, nothing closed)' })"
