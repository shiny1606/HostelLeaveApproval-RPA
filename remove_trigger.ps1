$f = "D:\uipath\HostelLeaveApproval\Main.xaml"
$txt = [System.IO.File]::ReadAllText($f)
$pattern = '\s*<ui:ManualTrigger[^>]*/>'
$txt2 = [System.Text.RegularExpressions.Regex]::Replace($txt, $pattern, '')
[System.IO.File]::WriteAllText($f, $txt2, [System.Text.UTF8Encoding]::new($false))
Write-Output "ManualTrigger removed. Lines now: $(($txt2 -split "`n").Count)"
