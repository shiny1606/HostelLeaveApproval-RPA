
$file = "D:\uipath\HostelLeaveApproval\workflows\UpdateDatabase.xaml"
$txt = [System.IO.File]::ReadAllText($file)
$fixed = [System.Text.RegularExpressions.Regex]::Replace($txt, '\s*<[^>]*ManualTrigger[^/]*/>', '')
$fixed2 = [System.Text.RegularExpressions.Regex]::Replace($fixed, '(?s)\s*<[^>]*ManualTrigger[^>]*>.*?</[^>]*ManualTrigger>', '')
[System.IO.File]::WriteAllText($file, $fixed2, [System.Text.UTF8Encoding]::new($false))
Write-Output "ManualTrigger removed from UpdateDatabase.xaml"
