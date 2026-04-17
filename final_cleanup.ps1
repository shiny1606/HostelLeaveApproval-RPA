# Fix 1: Remove ManualTrigger + UiPath event properties from SendNotifications.xaml
$notif = "D:\uipath\HostelLeaveApproval\workflows\SendNotifications.xaml"
$c = [System.IO.File]::ReadAllText($notif, [System.Text.Encoding]::UTF8)

# Remove ManualTrigger
$c = [System.Text.RegularExpressions.Regex]::Replace($c, '\s*<ui:ManualTrigger\s[^>]*/>', '')

# Remove UiPath event x:Members properties
$c = [System.Text.RegularExpressions.Regex]::Replace($c, '\s*<x:Property Name="UiPath[^"]*"[^/]*/>', '')

# Remove UiPath event this:* property blocks
$c = [System.Text.RegularExpressions.Regex]::Replace($c, '\s*<this:SendNotifications\.UiPath[^>]*>[\s\S]*?</this:SendNotifications\.UiPath[^>]*>', '', [System.Text.RegularExpressions.RegexOptions]::Singleline)

# Remove UiPath event variables from Sequence.Variables
$c = [System.Text.RegularExpressions.Regex]::Replace($c, '\s*<Variable x:TypeArguments="x:String" Name="UiPath[^"]*"\s*/>', '')

[System.IO.File]::WriteAllText($notif, $c, [System.Text.Encoding]::UTF8)

$check = [System.IO.File]::ReadAllText($notif, [System.Text.Encoding]::UTF8)
if ($check -match "ManualTrigger") { Write-Host "WARNING: ManualTrigger still in SendNotifications" }
else { Write-Host "OK: ManualTrigger removed from SendNotifications" }

# Fix 2: Verify parentEmail removed from Main.xaml SendNotifications invoke
$main = "D:\uipath\HostelLeaveApproval\Main.xaml"
$m = [System.IO.File]::ReadAllText($main, [System.Text.Encoding]::UTF8)
$count = ([regex]::Matches($m, 'x:Key="parentEmail"')).Count
Write-Host "parentEmail keys remaining in Main.xaml: $count (should be 0)"
Write-Host "ALL FIXES COMPLETE"
