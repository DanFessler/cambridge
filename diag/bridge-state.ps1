$ErrorActionPreference = 'Continue'

Write-Host '=== Device Parameters under Enum for camera interface MI_02 ==='
$key = 'HKLM:\SYSTEM\CurrentControlSet\Enum\USB\VID_054C&PID_0EE8&MI_02'
Get-ChildItem $key | ForEach-Object {
    $dp = Join-Path $_.PSPath 'Device Parameters'
    Write-Host "--- Instance: $($_.PSChildName)"
    if (Test-Path $dp) {
        $p = Get-ItemProperty $dp
        $p.PSObject.Properties | Where-Object { $_.Name -notmatch '^PS' } | ForEach-Object {
            Write-Host "    $($_.Name) = $($_.Value)"
        }
    } else {
        Write-Host '    (no Device Parameters key)'
    }
}

Write-Host ''
Write-Host '=== WMF Platform key values (64-bit) ==='
$plat = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows Media Foundation\Platform' -ErrorAction SilentlyContinue
if ($plat) { $plat.PSObject.Properties | Where-Object { $_.Name -notmatch '^PS' } | ForEach-Object { Write-Host "  $($_.Name) = $($_.Value)" } } else { Write-Host '  (key missing)' }

Write-Host '=== WMF Platform key values (WOW6432Node) ==='
$plat32 = Get-ItemProperty 'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows Media Foundation\Platform' -ErrorAction SilentlyContinue
if ($plat32) { $plat32.PSObject.Properties | Where-Object { $_.Name -notmatch '^PS' } | ForEach-Object { Write-Host "  $($_.Name) = $($_.Value)" } } else { Write-Host '  (key missing)' }
