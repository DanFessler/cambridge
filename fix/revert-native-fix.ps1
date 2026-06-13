# Reverts native-fix registry keys if capture is broken before reboot.
$ErrorActionPreference = 'Stop'
$log = Join-Path $PSScriptRoot 'revert-result.txt'
$out = @()

try {
    $enumKey = 'HKLM:\SYSTEM\CurrentControlSet\Enum\USB\VID_054C&PID_0EE8&MI_02'
    Get-ChildItem $enumKey | ForEach-Object {
        $dp = Join-Path $_.PSPath 'Device Parameters'
        if (Test-Path $dp) {
            Remove-ItemProperty -Path $dp -Name 'EnableDshowRedirection' -ErrorAction SilentlyContinue
            $out += "REMOVED EnableDshowRedirection from $($_.PSChildName)"
        }
    }

    foreach ($p in @(
        'HKLM:\SOFTWARE\Microsoft\Windows Media Foundation\Platform',
        'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows Media Foundation\Platform'
    )) {
        if (Test-Path $p) {
            Remove-ItemProperty -Path $p -Name 'EnableFrameServerMode' -ErrorAction SilentlyContinue
            $out += "REMOVED EnableFrameServerMode from $p"
        }
    }

    pnputil /restart-device 'USB\VID_054C&PID_0EE8&MI_02\7&32F62D0C&0&0002' 2>&1 | ForEach-Object { $out += "pnputil: $_" }
    $out += 'SUCCESS'
} catch {
    $out += "ERROR: $($_.Exception.Message)"
}

$out | Out-File -FilePath $log -Encoding utf8
