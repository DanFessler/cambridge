# Disables the Canon EOS Webcam Utility virtual camera device (reversible).
# Run elevated. Re-enable with enable-eos.ps1.
$ErrorActionPreference = 'Continue'
$log = Join-Path $PSScriptRoot 'disable-eos.log'
"--- disable-eos run $(Get-Date -Format o) ---" | Tee-Object -FilePath $log

$targets = @('ROOT\EOSWEBCAMSOURCE\0000')
foreach ($id in $targets) {
    $d = Get-PnpDevice -InstanceId $id -ErrorAction SilentlyContinue
    if ($null -eq $d) {
        "not found: $id" | Tee-Object -FilePath $log -Append
        continue
    }
    "before: $($d.FriendlyName) = $($d.Status)" | Tee-Object -FilePath $log -Append
    Disable-PnpDevice -InstanceId $id -Confirm:$false -ErrorAction SilentlyContinue
    Start-Sleep -Milliseconds 800
    $d2 = Get-PnpDevice -InstanceId $id -ErrorAction SilentlyContinue
    "after:  $($d2.FriendlyName) = $($d2.Status)" | Tee-Object -FilePath $log -Append
}
"done" | Tee-Object -FilePath $log -Append
