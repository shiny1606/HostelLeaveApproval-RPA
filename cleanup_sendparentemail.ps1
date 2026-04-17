# Clean SendParentEmail.xaml: remove ManualTrigger + UiPath event x:Members + verify Catch block
$file = "D:\uipath\HostelLeaveApproval\workflows\SendParentEmail.xaml"
$xml = [System.IO.File]::ReadAllText($file, [System.Text.Encoding]::UTF8)

# 1. Remove ManualTrigger activity
$xml = [System.Text.RegularExpressions.Regex]::Replace($xml, '\s*<ui:ManualTrigger[^/]*/>', '')
Write-Host "ManualTrigger removed"

# 2. Remove UiPath event x:Property declarations
foreach ($prop in @("UiPathEventConnector","UiPathEvent","UiPathEventObjectType","UiPathEventObjectId","UiPathAdditionalEventData")) {
    $xml = [System.Text.RegularExpressions.Regex]::Replace($xml, "\s*<x:Property Name=`"$prop`"[^/]*/>" , '')
    # Also remove their InArgument default-value blocks
    $xml = [System.Text.RegularExpressions.Regex]::Replace(
        $xml,
        "(?s)\s*<this:SendParentEmail\.$prop>\s*<InArgument[^/]*/>\s*</this:SendParentEmail\.$prop>",
        ''
    )
}
Write-Host "UiPath event arguments removed"

# 3. Save
[System.IO.File]::WriteAllText($file, $xml, [System.Text.Encoding]::UTF8)

# 4. Verify
$v = [System.IO.File]::ReadAllText($file, [System.Text.Encoding]::UTF8)
Write-Host ""
Write-Host "=== VERIFICATION ==="
Write-Host "ManualTrigger present : $($v -match 'ManualTrigger')"
Write-Host "UiPathEvent args present: $($v -match 'UiPathEvent')"
Write-Host "TryCatch present : $($v -match 'TryCatch')"
Write-Host "SmtpServer/Server present: $($v -match 'smtp\.gmail\.com')"
Write-Host "To=parentEmail present : $($v -match 'parentEmail')"
Write-Host "EMAIL ERROR catch present: $($v -match 'EMAIL ERROR')"
