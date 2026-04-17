# Fix MailAction: "Send" is not valid, correct value is "SendNew"
$emailFile = "D:\uipath\HostelLeaveApproval\workflows\SendParentEmail.xaml"
$xml = [System.IO.File]::ReadAllText($emailFile, [System.Text.Encoding]::UTF8)

if ($xml.Contains('Action="Send"')) {
    $xml = $xml.Replace('Action="Send"', 'Action="SendNew"')
    [System.IO.File]::WriteAllText($emailFile, $xml, [System.Text.Encoding]::UTF8)
    Write-Host "OK: Action changed from Send to SendNew"
} else {
    Write-Host "WARNING: Action=Send not found, checking current value..."
    $match = [System.Text.RegularExpressions.Regex]::Match($xml, 'Action="([^"]+)"')
    if ($match.Success) { Write-Host "  Current Action: $($match.Groups[1].Value)" }
}

# Verify
$v = [System.IO.File]::ReadAllText($emailFile, [System.Text.Encoding]::UTF8)
if ($v -match 'Action="SendNew"') { Write-Host "VERIFIED: Action=SendNew confirmed" }
else { Write-Host "FAIL: Action not set correctly" }
