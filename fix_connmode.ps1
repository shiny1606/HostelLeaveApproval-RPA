$f = "D:\uipath\HostelLeaveApproval\workflows\SendParentEmail.xaml"
$x = [System.IO.File]::ReadAllText($f, [System.Text.Encoding]::UTF8)
$x = $x.Replace('ConnectionMode="Undefined"', 'ConnectionMode="LegacyConfiguration"')
$x = $x.Replace('UseOAuth="{x:Null}"', 'UseOAuth="True"')
$x = $x.Replace('UseRichTextEditor="{x:Null}"', 'UseRichTextEditor="True"')
[System.IO.File]::WriteAllText($f, $x, [System.Text.Encoding]::UTF8)
$v = [System.IO.File]::ReadAllText($f, [System.Text.Encoding]::UTF8)
if ($v.Contains('LegacyConfiguration')) { Write-Host "OK: ConnectionMode=LegacyConfiguration" } else { Write-Host "FAIL: ConnectionMode not fixed" }
if ($v.Contains('UseOAuth="True"')) { Write-Host "OK: UseOAuth=True" } else { Write-Host "FAIL: UseOAuth not fixed" }
Write-Host "Done"
