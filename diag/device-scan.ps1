$ErrorActionPreference = 'Continue'

Write-Host '=== PnP devices matching Sony/ZV/E10 ==='
Get-PnpDevice -PresentOnly | Where-Object { $_.FriendlyName -match 'ZV|Sony|E10' } |
    Format-List FriendlyName, Status, Class, InstanceId, Problem

Write-Host '=== All Camera/Image class devices ==='
Get-PnpDevice -Class Camera, Image -PresentOnly -ErrorAction SilentlyContinue |
    Format-List FriendlyName, Status, Class, InstanceId, Problem

Write-Host '=== Driver info for camera devices ==='
Get-CimInstance Win32_PnPSignedDriver | Where-Object { $_.DeviceName -match 'ZV|Sony|E10|camera|webcam' } |
    Format-List DeviceName, DriverVersion, DriverProviderName, InfName, DriverDate

Write-Host '=== Installed software matching Sony/Imaging ==='
$paths = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*',
         'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*',
         'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*'
Get-ItemProperty $paths -ErrorAction SilentlyContinue |
    Where-Object { $_.DisplayName -match 'Sony|Imaging Edge|OBS|Zoom' } |
    Select-Object DisplayName, DisplayVersion, InstallLocation | Format-Table -AutoSize

Write-Host '=== Frame server / camera privacy settings ==='
Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows Media Foundation\Platform' -ErrorAction SilentlyContinue | Format-List EnableFrameServerMode
Get-ItemProperty 'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\webcam' -ErrorAction SilentlyContinue | Format-List Value
Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\webcam' -ErrorAction SilentlyContinue | Format-List Value

Write-Host '=== ffmpeg availability ==='
Get-Command ffmpeg -ErrorAction SilentlyContinue | Format-List Source
Write-Host '=== winget availability ==='
Get-Command winget -ErrorAction SilentlyContinue | Format-List Source
