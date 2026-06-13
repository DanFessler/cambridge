Get-PnpDevice -PresentOnly |
    Where-Object { $_.FriendlyName -match 'EOS|Elgato Virtual|Webcam Utility' } |
    Select-Object Status, Class, FriendlyName, InstanceId |
    Format-List
