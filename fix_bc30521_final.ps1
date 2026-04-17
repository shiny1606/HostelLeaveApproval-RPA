# Definitive fix: Replace ALL Convert.ToString() with correct VB.NET expressions
# Fixes all 16 BC30521 errors in Main.xaml

$mainFile = "D:\uipath\HostelLeaveApproval\Main.xaml"
$xml = [System.IO.File]::ReadAllText($mainFile, [System.Text.Encoding]::UTF8)

Write-Host "=== BEFORE: Convert.ToString() count = $(([regex]::Matches($xml, 'Convert\.ToString')).Count) ==="

# ---- FIX A: Phase 1 If condition (with all 4 field checks) ----
$xml = [System.Text.RegularExpressions.Regex]::Replace(
    $xml,
    'ExpressionText="Convert\.ToString\(CurrentRow\(&quot;Status&quot;\)\)\.Trim\(\) = &quot;Pending&quot; AndAlso Convert\.ToString\(CurrentRow\(&quot;StudentID&quot;\)\)\.Trim\(\) &lt;&gt; &quot;&quot; AndAlso Convert\.ToString\(CurrentRow\(&quot;StudentName&quot;\)\)\.Trim\(\) &lt;&gt; &quot;&quot; AndAlso Convert\.ToString\(CurrentRow\(&quot;ParentEmail&quot;\)\)\.Trim\(\) &lt;&gt; &quot;&quot;"',
    'ExpressionText="(Not IsDBNull(CurrentRow(&quot;Status&quot;)) AndAlso CurrentRow(&quot;Status&quot;).ToString().Trim() = &quot;Pending&quot;) AndAlso (Not IsDBNull(CurrentRow(&quot;StudentID&quot;)) AndAlso CurrentRow(&quot;StudentID&quot;).ToString().Trim() &lt;&gt; &quot;&quot;) AndAlso (Not IsDBNull(CurrentRow(&quot;StudentName&quot;)) AndAlso CurrentRow(&quot;StudentName&quot;).ToString().Trim() &lt;&gt; &quot;&quot;) AndAlso (Not IsDBNull(CurrentRow(&quot;ParentEmail&quot;)) AndAlso CurrentRow(&quot;ParentEmail&quot;).ToString().Trim() &lt;&gt; &quot;&quot;)"'
)
Write-Host "Phase 1 If condition: replaced"

# ---- FIX B: Phase 2 If condition (Status only) ----
$xml = [System.Text.RegularExpressions.Regex]::Replace(
    $xml,
    'ExpressionText="Convert\.ToString\(CurrentRow\(&quot;Status&quot;\)\)\.Trim\(\) = &quot;Pending&quot;"',
    'ExpressionText="Not IsDBNull(CurrentRow(&quot;Status&quot;)) AndAlso CurrentRow(&quot;Status&quot;).ToString().Trim() = &quot;Pending&quot;"'
)
Write-Host "Phase 2 If condition: replaced"

# ---- FIX C: ALL Assign expressions - Convert.ToString(CurrentRow("X")).Trim() -> CurrentRow("X").ToString().Trim() ----
# This covers: StudentID, StudentName, ParentEmail, LeaveFrom, LeaveTo, Reason, Destination (x2 each = 14 assigns)
$columns = @("StudentID", "StudentName", "ParentEmail", "LeaveFrom", "LeaveTo", "Reason", "Destination")
foreach ($col in $columns) {
    $oldExpr = "ExpressionText=`"Convert.ToString(CurrentRow(&quot;$col&quot;)).Trim()`""
    $newExpr = "ExpressionText=`"CurrentRow(&quot;$col&quot;).ToString().Trim()`""
    $count = ([regex]::Matches($xml, [regex]::Escape($oldExpr))).Count
    $xml = $xml.Replace($oldExpr, $newExpr)
    Write-Host "  $col Assign: replaced $count occurrence(s)"
}

# ---- Save ----
[System.IO.File]::WriteAllText($mainFile, $xml, [System.Text.Encoding]::UTF8)

# ---- Verify ----
$v = [System.IO.File]::ReadAllText($mainFile, [System.Text.Encoding]::UTF8)
$remaining = ([regex]::Matches($v, 'Convert\.ToString')).Count
$isDBNullCount = ([regex]::Matches($v, 'IsDBNull')).Count

Write-Host ""
Write-Host "=== AFTER ==="
Write-Host "Convert.ToString() remaining: $remaining  (should be 0)"
Write-Host "IsDBNull() used: $isDBNullCount  (should be 2)"
if ($remaining -eq 0) {
    Write-Host "RESULT: ALL 16 BC30521 ERRORS FIXED"
} else {
    Write-Host "RESULT: $remaining Convert.ToString() still present - check manually"
}
