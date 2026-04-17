# Fix ConnectionMode="Undefined" -> "LegacyConfiguration" in SendParentEmail.xaml
# LegacyConfiguration is required for manual SMTP server/port/credentials to work

$file = "D:\uipath\HostelLeaveApproval\workflows\SendParentEmail.xaml"
$xml = [System.IO.File]::ReadAllText($file, [System.Text.Encoding]::UTF8)

if ($xml.Contains('ConnectionMode="Undefined"')) {
    $xml = $xml.Replace('ConnectionMode="Undefined"', 'ConnectionMode="LegacyConfiguration"')
    Write-Host "OK: ConnectionMode set to LegacyConfiguration"
} else {
    $m = [regex]::Match($xml, 'ConnectionMode="([^"]*)"')
    Write-Host "INFO: ConnectionMode is already: $($m.Groups[1].Value)"
}

# Also ensure UseOAuth is explicitly True (not x:Null)
$xml = $xml.Replace('UseOAuth="{x:Null}"', 'UseOAuth="True"')
Write-Host "OK: UseOAuth set to True"

[System.IO.File]::WriteAllText($file, $xml, [System.Text.Encoding]::UTF8)

# Final full verification
$v = [System.IO.File]::ReadAllText($file, [System.Text.Encoding]::UTF8)
Write-Host ""
Write-Host "======== FINAL SENDPARENTEMAIL.XAML STATUS ========"
Write-Host "7 clean arguments     : $($v -match 'x:Property Name=""studentID""")"
Write-Host "No UiPath event args  : $(-not ($v -match 'UiPathEvent'))"
Write-Host "No ManualTrigger      : $(-not ($v -match 'ManualTrigger'))"
Write-Host "No junk Variables     : $(-not ($v -match 'Sequence\.Variables'))"
Write-Host "TryCatch present      : $($v -match 'TryCatch')"
Write-Host "Action=SendNew        : $($v -match 'Action=""SendNew""")"
Write-Host "ConnectionMode=Legacy : $($v -match 'LegacyConfiguration')"
Write-Host "Server=smtp.gmail.com : $($v -match 'smtp\.gmail\.com')"
Write-Host "Port=587              : $($v -match 'Port=""587""")"
Write-Host "To=[parentEmail]      : $($v -match 'To=.*parentEmail')"
Write-Host "UseOAuth=True         : $($v -match 'UseOAuth=""True""")"
Write-Host "Success Log Message   : $($v -match 'Email sent to')"
Write-Host "ERROR Catch Log       : $($v -match 'EMAIL ERROR')"
Write-Host "==================================================="
