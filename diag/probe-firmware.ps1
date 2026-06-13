$ErrorActionPreference = 'Continue'

Write-Host '=== Composite device hardware IDs (bcdDevice / REV) ==='
$root = 'HKLM:\SYSTEM\CurrentControlSet\Enum\USB'
Get-ChildItem $root | Where-Object { $_.PSChildName -eq 'VID_054C&PID_0EE8' } | ForEach-Object {
    Get-ChildItem $_.PSPath | ForEach-Object {
        $p = Get-ItemProperty $_.PSPath
        Write-Host "Instance: $($_.PSChildName)"
        Write-Host "  HardwareID:    $($p.HardwareID -join ' | ')"
        Write-Host "  Mfg:           $($p.Mfg)"
        Write-Host "  ContainerID:   $($p.ContainerID)"
    }
}

Write-Host ''
Write-Host '=== USB string descriptors (iManufacturer / iProduct / iSerial) ==='
$node = Get-PnpDevice -PresentOnly | Where-Object { $_.InstanceId -like 'USB\VID_054C&PID_0EE8*' }
foreach ($d in $node) {
    Write-Host "--- $($d.FriendlyName) [$($d.InstanceId)]"
    $keys = @(
        'DEVPKEY_Device_BusReportedDeviceDesc',
        'DEVPKEY_Device_DriverVersion',
        'DEVPKEY_Device_DriverDate',
        'DEVPKEY_Device_Manufacturer',
        'DEVPKEY_Device_FirmwareVersion',
        'DEVPKEY_Device_FirmwareDate',
        'DEVPKEY_Device_FirmwareRevision',
        'DEVPKEY_Device_Model',
        'DEVPKEY_Device_HardwareIds',
        'DEVPKEY_Device_LocationInfo'
    )
    foreach ($k in $keys) {
        $v = (Get-PnpDeviceProperty -InstanceId $d.InstanceId -KeyName $k -ErrorAction SilentlyContinue).Data
        if ($null -ne $v -and "$v" -ne '') { Write-Host ("  {0,-40} = {1}" -f $k, ($v -join ', ')) }
    }
}

Write-Host ''
Write-Host '=== Parent USB hub / serial number node ==='
$ser = Get-ChildItem $root -ErrorAction SilentlyContinue | Where-Object { $_.PSChildName -eq 'VID_054C&PID_0EE8' } | ForEach-Object { Get-ChildItem $_.PSPath | Select-Object -ExpandProperty PSChildName }
Write-Host "  Enumerated instance node names (serial if not '&'): $($ser -join ', ')"
