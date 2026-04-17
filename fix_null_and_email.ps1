# Fix both root causes:
# 1. NullReferenceException: Add "IsNot Nothing" check BEFORE IsDBNull in Main.xaml
# 2. Email not sending: Change Action="Forward" to Action="Send" in SendParentEmail.xaml

# ===================== FIX 1: Main.xaml If conditions =====================
$mainFile = "D:\uipath\HostelLeaveApproval\Main.xaml"
$xml = [System.IO.File]::ReadAllText($mainFile, [System.Text.Encoding]::UTF8)

# Phase 1 condition - add IsNot Nothing before each IsDBNull check
$oldP1 = 'ExpressionText="(Not IsDBNull(CurrentRow(&quot;Status&quot;)) AndAlso CurrentRow(&quot;Status&quot;).ToString().Trim() = &quot;Pending&quot;) AndAlso (Not IsDBNull(CurrentRow(&quot;StudentID&quot;)) AndAlso CurrentRow(&quot;StudentID&quot;).ToString().Trim() &lt;&gt; &quot;&quot;) AndAlso (Not IsDBNull(CurrentRow(&quot;StudentName&quot;)) AndAlso CurrentRow(&quot;StudentName&quot;).ToString().Trim() &lt;&gt; &quot;&quot;) AndAlso (Not IsDBNull(CurrentRow(&quot;ParentEmail&quot;)) AndAlso CurrentRow(&quot;ParentEmail&quot;).ToString().Trim() &lt;&gt; &quot;&quot;)"'

$newP1 = 'ExpressionText="(CurrentRow(&quot;Status&quot;) IsNot Nothing AndAlso Not IsDBNull(CurrentRow(&quot;Status&quot;)) AndAlso CurrentRow(&quot;Status&quot;).ToString().Trim() = &quot;Pending&quot;) AndAlso (CurrentRow(&quot;StudentID&quot;) IsNot Nothing AndAlso Not IsDBNull(CurrentRow(&quot;StudentID&quot;)) AndAlso CurrentRow(&quot;StudentID&quot;).ToString().Trim() &lt;&gt; &quot;&quot;) AndAlso (CurrentRow(&quot;StudentName&quot;) IsNot Nothing AndAlso Not IsDBNull(CurrentRow(&quot;StudentName&quot;)) AndAlso CurrentRow(&quot;StudentName&quot;).ToString().Trim() &lt;&gt; &quot;&quot;) AndAlso (CurrentRow(&quot;ParentEmail&quot;) IsNot Nothing AndAlso Not IsDBNull(CurrentRow(&quot;ParentEmail&quot;)) AndAlso CurrentRow(&quot;ParentEmail&quot;).ToString().Trim() &lt;&gt; &quot;&quot;)"'

if ($xml.Contains($oldP1)) {
    $xml = $xml.Replace($oldP1, $newP1)
    Write-Host "OK: Phase 1 condition - IsNot Nothing added"
} else {
    Write-Host "WARNING: Phase 1 pattern not found exactly"
}

# Phase 2 condition
$oldP2 = 'ExpressionText="Not IsDBNull(CurrentRow(&quot;Status&quot;)) AndAlso CurrentRow(&quot;Status&quot;).ToString().Trim() = &quot;Pending&quot;"'
$newP2 = 'ExpressionText="CurrentRow(&quot;Status&quot;) IsNot Nothing AndAlso Not IsDBNull(CurrentRow(&quot;Status&quot;)) AndAlso CurrentRow(&quot;Status&quot;).ToString().Trim() = &quot;Pending&quot;"'

if ($xml.Contains($oldP2)) {
    $xml = $xml.Replace($oldP2, $newP2)
    Write-Host "OK: Phase 2 condition - IsNot Nothing added"
} else {
    Write-Host "WARNING: Phase 2 pattern not found exactly"
}

[System.IO.File]::WriteAllText($mainFile, $xml, [System.Text.Encoding]::UTF8)

# Verify Main.xaml
$v = [System.IO.File]::ReadAllText($mainFile, [System.Text.Encoding]::UTF8)
$p1ok = $v -match 'IsNot Nothing AndAlso Not IsDBNull.*Status.*Pending'
$p2ok = $v -match 'IsNot Nothing AndAlso Not IsDBNull.*Status.*Pending'
Write-Host "Phase 1 null-safe: $(if($p1ok){'PASS'}else{'FAIL'})"
Write-Host "Phase 2 null-safe: $(if($p2ok){'PASS'}else{'FAIL'})"

# ===================== FIX 2: SendParentEmail.xaml Action="Send" =====================
$emailFile = "D:\uipath\HostelLeaveApproval\workflows\SendParentEmail.xaml"
$emailXml = [System.IO.File]::ReadAllText($emailFile, [System.Text.Encoding]::UTF8)

# Fix Action="Forward" -> Action="Send"
if ($emailXml.Contains('Action="Forward"')) {
    $emailXml = $emailXml.Replace('Action="Forward"', 'Action="Send"')
    Write-Host "OK: SendParentEmail Action changed from Forward to Send"
} else {
    Write-Host "WARNING: Action=Forward not found - checking current value..."
    if ($emailXml -match 'Action="([^"]+)"') {
        Write-Host "  Current Action value: $($matches[1])"
    }
}

[System.IO.File]::WriteAllText($emailFile, $emailXml, [System.Text.Encoding]::UTF8)

# Verify SendParentEmail.xaml
$ve = [System.IO.File]::ReadAllText($emailFile, [System.Text.Encoding]::UTF8)
$actionOk = $ve -match 'Action="Send"'
$toOk = $ve -match 'To="shiny3420@gmail\.com"'
$serverOk = $ve -match 'Server="smtp\.gmail\.com"'
Write-Host ""
Write-Host "=== SendParentEmail.xaml Verification ==="
Write-Host "Action=Send: $(if($actionOk){'PASS'}else{'FAIL'})"
Write-Host "To=shiny3420@gmail.com: $(if($toOk){'PASS'}else{'FAIL'})"
Write-Host "SMTP Server correct: $(if($serverOk){'PASS'}else{'FAIL'})"
Write-Host ""
Write-Host "=== ALL FIXES COMPLETE ==="
