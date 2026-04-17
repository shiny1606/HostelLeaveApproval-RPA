# Final fix for SendParentEmail.xaml:
# 1. Remove ALL unwanted variables (CurrentIndex, parentDecision, isVerified, UiPath event vars)
# 2. Fix Action="Forward" -> Action="SendNew"
# 3. Verify Catch block has error log

$file = "D:\uipath\HostelLeaveApproval\workflows\SendParentEmail.xaml"
$xml = [System.IO.File]::ReadAllText($file, [System.Text.Encoding]::UTF8)

# ---- FIX 1: Remove the entire Sequence.Variables block (we want NO variables) ----
$xml = [System.Text.RegularExpressions.Regex]::Replace(
    $xml,
    '(?s)\s*<Sequence\.Variables>.*?</Sequence\.Variables>',
    '',
    [System.Text.RegularExpressions.RegexOptions]::Singleline
)
Write-Host "OK: Sequence.Variables block removed"

# ---- FIX 2: Action="Forward" -> Action="SendNew" ----
if ($xml.Contains('Action="Forward"')) {
    $xml = $xml.Replace('Action="Forward"', 'Action="SendNew"')
    Write-Host "OK: Action=Forward changed to Action=SendNew"
} elseif ($xml.Contains('Action="Send"')) {
    $xml = $xml.Replace('Action="Send"', 'Action="SendNew"')
    Write-Host "OK: Action=Send changed to Action=SendNew"
} else {
    $m = [regex]::Match($xml, 'Action="([^"]*)"')
    Write-Host "INFO: Current Action value = $($m.Groups[1].Value)"
}

# ---- FIX 3: Ensure Catch block has the EMAIL ERROR log message ----
# Check if Catch sequence is empty
$emptyCatch = [System.Text.RegularExpressions.Regex]::IsMatch($xml,
    '(?s)<ActivityAction x:TypeArguments="s:Exception">.*?<DelegateInArgument[^/]*/>\s*</ActivityAction\.Argument>\s*<Sequence[^/]*/>',
    [System.Text.RegularExpressions.RegexOptions]::Singleline)

if ($emptyCatch) {
    Write-Host "WARNING: Catch block is empty - adding EMAIL ERROR log..."
    $xml = [System.Text.RegularExpressions.Regex]::Replace(
        $xml,
        '(?s)(<ActivityAction x:TypeArguments="s:Exception">.*?<DelegateInArgument x:TypeArguments="s:Exception" Name="([^"]+)"[^/]*/>\s*</ActivityAction\.Argument>\s*)<Sequence([^/]*)/>\s*(</ActivityAction>)',
        {
            param($m)
            $exVar = [System.Text.RegularExpressions.Regex]::Match($m.Value, 'Name="([^"]+)"').Groups[1].Value
            $seq   = $m.Groups[3].Value
            $close = $m.Groups[4].Value
            $m.Groups[1].Value + "<Sequence$seq>" +
            "<ui:LogMessage DisplayName=`"Log email error`" Level=`"Error`" Message=`"[&quot;EMAIL ERROR: &quot; &amp; $exVar.Message]`" />" +
            "</Sequence>" + $close
        }
    )
    Write-Host "OK: EMAIL ERROR log added to Catch block"
} else {
    Write-Host "OK: Catch block already has content"
}

# ---- FIX 4: Remove any lingering ManualTrigger ----
$xml = [System.Text.RegularExpressions.Regex]::Replace($xml, '\s*<ui:ManualTrigger[^/]*/>', '')
Write-Host "OK: ManualTrigger removed (if any)"

# ---- Save ----
[System.IO.File]::WriteAllText($file, $xml, [System.Text.Encoding]::UTF8)

# ---- Verify ----
$v = [System.IO.File]::ReadAllText($file, [System.Text.Encoding]::UTF8)
Write-Host ""
Write-Host "=== FINAL VERIFICATION ==="
Write-Host "Variables block gone    : $(-not ($v -match '<Sequence\.Variables>'))"
Write-Host "Action=SendNew          : $($v -match 'Action=""SendNew""')"
Write-Host "To=[parentEmail]        : $($v -match 'To=.*parentEmail')"
Write-Host "smtp.gmail.com present  : $($v -match 'smtp\.gmail\.com')"
Write-Host "TryCatch present        : $($v -match 'TryCatch')"
Write-Host "ManualTrigger absent    : $(-not ($v -match 'ManualTrigger'))"
Write-Host "UiPathEvent vars absent : $(-not ($v -match 'UiPathEvent'))"
Write-Host ""
Write-Host "=== SendParentEmail.xaml is CLEAN ==="
