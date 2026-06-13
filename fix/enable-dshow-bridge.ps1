# Enables Windows DShow Bridge for the Sony ZV-E10M2 (USB\VID_054C&PID_0EE8&MI_02).
# EnableDshowRedirection = 3  ->  bit 0: opt into DShow Bridge (DirectShow apps get
# redirected through the Media Foundation Frame Server), bit 1: decode MJPEG once in
# FrameServer and expose uncompressed YUY2 to clients.
# Must run elevated. Restarts the camera device so the change takes effect.

$ErrorActionPreference = 'Stop'
$log = Join-Path $PSScriptRoot 'fix-result.txt'
$out = @()

try {
    $enumKey = 'HKLM:\SYSTEM\CurrentControlSet\Enum\USB\VID_054C&PID_0EE8&MI_02'
    Get-ChildItem $enumKey | ForEach-Object {
        $dp = Join-Path $_.PSPath 'Device Parameters'
        if (-not (Test-Path $dp)) { New-Item -Path $dp -Force | Out-Null }
        Set-ItemProperty -Path $dp -Name 'EnableDshowRedirection' -Value 3 -Type DWord
        $val = (Get-ItemProperty -Path $dp -Name 'EnableDshowRedirection').EnableDshowRedirection
        $out += "SET $($_.PSChildName) EnableDshowRedirection=$val"
    }

    # Restart the active camera interface so the new setting is picked up.
    $restart = pnputil /restart-device 'USB\VID_054C&PID_0EE8&MI_02\7&32F62D0C&0&0002' 2>&1
    $out += "pnputil: $($restart -join ' | ')"
    $out += 'SUCCESS'
} catch {
    $out += "ERROR: $($_.Exception.Message)"
}

$out | Out-File -FilePath $log -Encoding utf8
