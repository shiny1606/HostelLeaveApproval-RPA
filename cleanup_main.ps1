# Full cleanup of Main.xaml - remove ManualTrigger + all UiPath event properties/variables
$file = "D:\uipath\HostelLeaveApproval\Main.xaml"
$c = [System.IO.File]::ReadAllText($file, [System.Text.Encoding]::UTF8)

# 1. Remove x:Members block (if still present)
$c = [System.Text.RegularExpressions.Regex]::Replace($c, '\s*<x:Members>[\s\S]*?</x:Members>', '', [System.Text.RegularExpressions.RegexOptions]::Singleline)

# 2. Remove all this:Main.UiPath* property blocks
$c = [System.Text.RegularExpressions.Regex]::Replace($c, '\s*<this:Main\.UiPath[^>]*>[\s\S]*?</this:Main\.UiPath[^>]*>', '', [System.Text.RegularExpressions.RegexOptions]::Singleline)

# 3. Remove ManualTrigger activity line (handles any attribute variations)
$c = [System.Text.RegularExpressions.Regex]::Replace($c, '\s*<ui:ManualTrigger\s[^>]*/>', '')

# 4. Remove UiPath event String variables from Sequence.Variables
$c = [System.Text.RegularExpressions.Regex]::Replace($c, '\s*<Variable x:TypeArguments="x:String" Name="UiPath[^"]*"\s*/>', '')

[System.IO.File]::WriteAllText($file, $c, [System.Text.Encoding]::UTF8)
Write-Host "CLEANUP DONE - Main.xaml is clean"

# Verify
$verify = [System.IO.File]::ReadAllText($file, [System.Text.Encoding]::UTF8)
if ($verify -match "ManualTrigger") {
    Write-Host "WARNING: ManualTrigger still present"
} else {
    Write-Host "OK: No ManualTrigger found"
}
if ($verify -match "UiPathEvent") {
    Write-Host "WARNING: UiPathEvent properties still present"
} else {
    Write-Host "OK: No UiPathEvent properties found"
}
