# Re-enables the Canon EOS Webcam Utility virtual camera device.
# Run elevated.
$ErrorActionPreference = 'Continue'
$log = Join-Path $PSScriptRoot 'enable-eos.log'
"--- enable-eos run $(Get-Date -Format o) ---" | Tee-Object -FilePath $log

$targets = @('ROOT\EOSWEBCAMSOURCE\0000')
foreach ($id in $targets) {
    $d = Get-PnpDevice -InstanceId $id -ErrorAction SilentlyContinue
    if ($null -eq $d) {
        "not found: $id" | Tee-Object -FilePath $log -Append
        continue
    }
    Enable-PnpDevice -InstanceId $id -Confirm:$false -ErrorAction SilentlyContinue
    Start-Sleep -Milliseconds 800
    $d2 = Get-PnpDevice -InstanceId $id -ErrorAction SilentlyContinue
    "after: $($d2.FriendlyName) = $($d2.Status)" | Tee-Object -FilePath $log -Append
}
"done" | Tee-Object -FilePath $log -Append
