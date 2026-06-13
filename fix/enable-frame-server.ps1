# Ensure Windows Camera Frame Server is enabled (required for DShow Bridge routing).
$ErrorActionPreference = 'Stop'
$log = Join-Path $PSScriptRoot 'frame-server-result.txt'
$out = @()

try {
    $paths = @(
        'HKLM:\SOFTWARE\Microsoft\Windows Media Foundation\Platform',
        'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows Media Foundation\Platform'
    )
    foreach ($p in $paths) {
        if (-not (Test-Path $p)) { New-Item -Path $p -Force | Out-Null }
        Set-ItemProperty -Path $p -Name 'EnableFrameServerMode' -Value 1 -Type DWord
        $val = (Get-ItemProperty -Path $p -Name 'EnableFrameServerMode').EnableFrameServerMode
        $out += "SET $p EnableFrameServerMode=$val"
    }

    foreach ($svc in 'FrameServer', 'FrameServerMonitor') {
        $s = Get-Service $svc -ErrorAction SilentlyContinue
        if ($s) {
            if ($s.Status -ne 'Running') { Start-Service $svc -ErrorAction SilentlyContinue }
            $out += "$svc status: $((Get-Service $svc).Status)"
        }
    }

    pnputil /restart-device 'USB\VID_054C&PID_0EE8&MI_02\7&32F62D0C&0&0002' 2>&1 | ForEach-Object { $out += "pnputil: $_" }
    $out += 'SUCCESS'
} catch {
    $out += "ERROR: $($_.Exception.Message)"
}

$out | Out-File -FilePath $log -Encoding utf8
