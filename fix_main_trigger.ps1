
$filePath = "D:\uipath\HostelLeaveApproval\Main.xaml"
$content = [System.IO.File]::ReadAllText($filePath)
$fixed = [System.Text.RegularExpressions.Regex]::Replace($content, '(?s)<triggers:ManualTrigger[^/]*/>', '')
$fixed2 = [System.Text.RegularExpressions.Regex]::Replace($fixed, '(?s)<triggers:ManualTrigger[^>]*>.*?</triggers:ManualTrigger>', '')
[System.IO.File]::WriteAllText($filePath, $fixed2, [System.Text.Encoding]::UTF8)
Write-Output "ManualTrigger removed from Main.xaml"
