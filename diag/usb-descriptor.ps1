$ErrorActionPreference = 'Continue'

Write-Host '=== USB device registry info (bcdUVC / descriptors) ==='
$base = 'HKLM:\SYSTEM\CurrentControlSet\Enum\USB'
Get-ChildItem $base | Where-Object { $_.PSChildName -match 'VID_054C&PID_0EE8' } | ForEach-Object {
    Write-Host "--- Key: $($_.PSChildName)"
    Get-ChildItem $_.PSPath | ForEach-Object {
        $p = Get-ItemProperty $_.PSPath
        Write-Host "  Instance: $($_.PSChildName)"
        Write-Host "  DeviceDesc: $($p.DeviceDesc)"
        Write-Host "  CompatibleIDs: $($p.CompatibleIDs -join ' | ')"
        Write-Host "  HardwareID: $($p.HardwareID -join ' | ')"
        Write-Host "  Service: $($p.Service)"
        Write-Host "  Driver: $($p.Driver)"
    }
}

Write-Host ''
Write-Host '=== DeviceClasses video capture interfaces for the Sony cam ==='
$dc = 'HKLM:\SYSTEM\CurrentControlSet\Control\DeviceClasses\{e5323777-f976-4f5b-9b55-b94699c46e44}'
Get-ChildItem $dc -ErrorAction SilentlyContinue | Where-Object { $_.PSChildName -match '054C&PID_0EE8' } | ForEach-Object {
    Write-Host $_.PSChildName
}

Write-Host ''
Write-Host '=== Existing Media Foundation Platform values ==='
Get-Item 'HKLM:\SOFTWARE\Microsoft\Windows Media Foundation\Platform' -ErrorAction SilentlyContinue |
    Select-Object -ExpandProperty Property

Write-Host ''
Write-Host '=== Check admin rights ==='
$id = [Security.Principal.WindowsIdentity]::GetCurrent()
$admin = (New-Object Security.Principal.WindowsPrincipal($id)).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
Write-Host "IsAdmin: $admin"

Write-Host ''
Write-Host '=== OBS logs dir ==='
$obsLogs = Join-Path $env:APPDATA 'obs-studio\logs'
Write-Host "Path: $obsLogs Exists: $(Test-Path $obsLogs)"
if (Test-Path $obsLogs) {
    Get-ChildItem $obsLogs | Sort-Object LastWriteTime -Descending | Select-Object -First 5 Name, LastWriteTime
}
