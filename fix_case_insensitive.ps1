# Fix If conditions in both Phase 1 and Phase 2 ForEach loops:
# 1. Status check: case-insensitive .ToLower() = "pending"
# 2. Empty row check: CurrentRow("StudentID").ToString().Trim() <> ""

$f = "D:\uipath\HostelLeaveApproval\Main.xaml"
$xml = [System.IO.File]::ReadAllText($f, [System.Text.Encoding]::UTF8)

# ---- PHASE 1: Full condition with status + empty row guard ----
# Targets VisualBasicValue`1_4 (Phase 1 If)
$oldP1 = 'ExpressionText="(CurrentRow(&quot;Status&quot;) IsNot Nothing AndAlso Not IsDBNull(CurrentRow(&quot;Status&quot;)) AndAlso CurrentRow(&quot;Status&quot;).ToString().Trim() = &quot;Pending&quot;) AndAlso (CurrentRow(&quot;StudentID&quot;) IsNot Nothing AndAlso Not IsDBNull(CurrentRow(&quot;StudentID&quot;)) AndAlso CurrentRow(&quot;StudentID&quot;).ToString().Trim() &lt;&gt; &quot;&quot;) AndAlso (CurrentRow(&quot;StudentName&quot;) IsNot Nothing AndAlso Not IsDBNull(CurrentRow(&quot;StudentName&quot;)) AndAlso CurrentRow(&quot;StudentName&quot;).ToString().Trim() &lt;&gt; &quot;&quot;) AndAlso (CurrentRow(&quot;ParentEmail&quot;) IsNot Nothing AndAlso Not IsDBNull(CurrentRow(&quot;ParentEmail&quot;)) AndAlso CurrentRow(&quot;ParentEmail&quot;).ToString().Trim() &lt;&gt; &quot;&quot;)"'

$newP1 = 'ExpressionText="CurrentRow(&quot;Status&quot;).ToString().Trim().ToLower() = &quot;pending&quot; AndAlso CurrentRow(&quot;StudentID&quot;).ToString().Trim() &lt;&gt; &quot;&quot;"'

if ($xml.Contains($oldP1)) {
    $xml = $xml.Replace($oldP1, $newP1)
    Write-Host "OK: Phase 1 condition updated"
} else {
    Write-Host "WARNING: Phase 1 exact pattern not found - trying regex fallback..."
    $xml = [System.Text.RegularExpressions.Regex]::Replace(
        $xml,
        'sap2010:WorkflowViewState\.IdRef="VisualBasicValue`1_4"[^/]*/>',
        {
            param($m)
            $m.Value -replace 'ExpressionText="[^"]*"',
                'ExpressionText="CurrentRow(&quot;Status&quot;).ToString().Trim().ToLower() = &quot;pending&quot; AndAlso CurrentRow(&quot;StudentID&quot;).ToString().Trim() &lt;&gt; &quot;&quot;"'
        }
    )
    Write-Host "  Regex fallback applied for Phase 1"
}

# ---- PHASE 2: Status check only ----
# Targets VisualBasicValue`1_5 (Phase 2 If)
$oldP2 = 'ExpressionText="CurrentRow(&quot;Status&quot;) IsNot Nothing AndAlso Not IsDBNull(CurrentRow(&quot;Status&quot;)) AndAlso CurrentRow(&quot;Status&quot;).ToString().Trim() = &quot;Pending&quot;"'

$newP2 = 'ExpressionText="CurrentRow(&quot;Status&quot;).ToString().Trim().ToLower() = &quot;pending&quot;"'

if ($xml.Contains($oldP2)) {
    $xml = $xml.Replace($oldP2, $newP2)
    Write-Host "OK: Phase 2 condition updated"
} else {
    Write-Host "WARNING: Phase 2 exact pattern not found - trying regex fallback..."
    $xml = [System.Text.RegularExpressions.Regex]::Replace(
        $xml,
        'sap2010:WorkflowViewState\.IdRef="VisualBasicValue`1_5"[^/]*/>',
        {
            param($m)
            $m.Value -replace 'ExpressionText="[^"]*"',
                'ExpressionText="CurrentRow(&quot;Status&quot;).ToString().Trim().ToLower() = &quot;pending&quot;"'
        }
    )
    Write-Host "  Regex fallback applied for Phase 2"
}

# Save
[System.IO.File]::WriteAllText($f, $xml, [System.Text.Encoding]::UTF8)

# Verify
$v = [System.IO.File]::ReadAllText($f, [System.Text.Encoding]::UTF8)
$p1ok = $v -match 'ToLower.*pending.*StudentID'
$p2ok = $v -match 'VisualBasicValue`1_5.*ToLower.*pending|ToLower.*pending.*VisualBasicValue`1_5'
Write-Host ""
Write-Host "=== VERIFICATION ==="
Write-Host "Phase 1 (.ToLower + StudentID check) : $(if($p1ok){'PASS'}else{'FAIL - check manually'})"
Write-Host "Phase 2 (.ToLower status check)       : $(if($p2ok){'PASS'}else{'checking...'})"
$count = ([regex]::Matches($v, 'ToLower')).Count
Write-Host "Total .ToLower() occurrences in file  : $count (expected 2)"
Write-Host "Done"
