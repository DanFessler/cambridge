$ErrorActionPreference = 'Continue'

Write-Host '=== Installed capture/streaming software (broad match) ==='
$paths = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*',
         'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*',
         'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*'
Get-ItemProperty $paths -ErrorAction SilentlyContinue |
    Where-Object { $_.DisplayName -match 'AVer|RECentral|Elgato|Canon|EOS|XSplit|Streamlabs|NVIDIA Broadcast|Snap Camera|ManyCam|SplitCam|Magewell|virtual' } |
    Select-Object DisplayName, DisplayVersion, Publisher | Sort-Object DisplayName | Format-Table -AutoSize

Write-Host '=== Registered DirectShow Video Capture Sources (CLSID category 860BB310) ==='
$cat = 'HKLM:\SOFTWARE\Classes\CLSID\{860BB310-5D01-11D0-BD3B-00A0C911CE86}\Instance'
if (Test-Path $cat) {
    Get-ChildItem $cat | ForEach-Object {
        $p = Get-ItemProperty $_.PSPath -ErrorAction SilentlyContinue
        Write-Host ("  {0}" -f $p.FriendlyName)
    }
}

Write-Host ''
Write-Host '=== Legacy DirectShow filters (category 083863F1 - filters that join graphs) ==='
$fcat = 'HKLM:\SOFTWARE\Classes\CLSID\{083863F1-70DE-11D0-BD40-00A0C911CE86}\Instance'
if (Test-Path $fcat) {
    Get-ChildItem $fcat | ForEach-Object {
        $p = Get-ItemProperty $_.PSPath -ErrorAction SilentlyContinue
        if ($p.FriendlyName -match 'AVer|Elgato|Canon|EOS|tonemap|HDR|RECentral|virtual|Magewell|XSplit|color|proc') {
            Write-Host ("  {0}" -f $p.FriendlyName)
        }
    }
}

Write-Host ''
Write-Host '=== AVerMedia services / drivers present? ==='
Get-Service -ErrorAction SilentlyContinue | Where-Object { $_.Name -match 'AVer' -or $_.DisplayName -match 'AVer' } | Format-Table Name, Status, DisplayName -AutoSize
Get-CimInstance Win32_PnPSignedDriver -ErrorAction SilentlyContinue |
    Where-Object { $_.DeviceName -match 'AVer' -or $_.DriverProviderName -match 'AVer' } |
    Select-Object DeviceName, DriverProviderName, DriverVersion | Format-Table -AutoSize
