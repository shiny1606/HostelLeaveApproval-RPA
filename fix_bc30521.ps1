# Fix BC30521: Replace Convert.ToString() with IsDBNull() + .ToString() pattern
# Convert.ToString() has multiple overloads -> BC30521 in VB.NET
# IsDBNull() correctly handles DBNull/null Excel cells with short-circuit AndAlso

$mainFile = "D:\uipath\HostelLeaveApproval\Main.xaml"
$xml = [System.IO.File]::ReadAllText($mainFile, [System.Text.Encoding]::UTF8)

# ---- FIX 1: Phase 1 If condition ----
$oldPhase1 = 'ExpressionText="Convert.ToString(CurrentRow(&quot;Status&quot;)).Trim() = &quot;Pending&quot; AndAlso Convert.ToString(CurrentRow(&quot;StudentID&quot;)).Trim() &lt;&gt; &quot;&quot; AndAlso Convert.ToString(CurrentRow(&quot;StudentName&quot;)).Trim() &lt;&gt; &quot;&quot; AndAlso Convert.ToString(CurrentRow(&quot;ParentEmail&quot;)).Trim() &lt;&gt; &quot;&quot;"'

$newPhase1 = 'ExpressionText="(Not IsDBNull(CurrentRow(&quot;Status&quot;)) AndAlso CurrentRow(&quot;Status&quot;).ToString().Trim() = &quot;Pending&quot;) AndAlso (Not IsDBNull(CurrentRow(&quot;StudentID&quot;)) AndAlso CurrentRow(&quot;StudentID&quot;).ToString().Trim() &lt;&gt; &quot;&quot;) AndAlso (Not IsDBNull(CurrentRow(&quot;StudentName&quot;)) AndAlso CurrentRow(&quot;StudentName&quot;).ToString().Trim() &lt;&gt; &quot;&quot;) AndAlso (Not IsDBNull(CurrentRow(&quot;ParentEmail&quot;)) AndAlso CurrentRow(&quot;ParentEmail&quot;).ToString().Trim() &lt;&gt; &quot;&quot;)"'

if ($xml.Contains($oldPhase1)) {
    $xml = $xml.Replace($oldPhase1, $newPhase1)
    Write-Host "OK: Phase 1 condition fixed"
} else {
    Write-Host "WARNING: Phase 1 pattern not found, trying regex..."
    $xml = [System.Text.RegularExpressions.Regex]::Replace(
        $xml,
        'ExpressionText="Convert\.ToString\(CurrentRow\([^)]+\)\)\.Trim\(\) = [^"]*Pending[^"]*"',
        $newPhase1
    )
    Write-Host "  Regex fallback applied for Phase 1"
}

# ---- FIX 2: Phase 2 If condition ----
$oldPhase2 = 'ExpressionText="Convert.ToString(CurrentRow(&quot;Status&quot;)).Trim() = &quot;Pending&quot;"'
$newPhase2 = 'ExpressionText="Not IsDBNull(CurrentRow(&quot;Status&quot;)) AndAlso CurrentRow(&quot;Status&quot;).ToString().Trim() = &quot;Pending&quot;"'

if ($xml.Contains($oldPhase2)) {
    $xml = $xml.Replace($oldPhase2, $newPhase2)
    Write-Host "OK: Phase 2 condition fixed"
} else {
    Write-Host "WARNING: Phase 2 pattern not found"
}

# ---- FIX 3: Undo the Convert.ToString().Trim() added to Assign activities ----
# We accidentally added .Trim() to Assign expressions - revert to plain .ToString()
$xml = [System.Text.RegularExpressions.Regex]::Replace(
    $xml,
    'ExpressionText="Convert\.ToString\(CurrentRow\(&quot;([^&]+)&quot;\)\)\.Trim\(\)"',
    'ExpressionText="CurrentRow(&quot;$1&quot;).ToString().Trim()"'
)
Write-Host "OK: Assign expressions restored to clean .ToString().Trim()"

# ---- Save ----
[System.IO.File]::WriteAllText($mainFile, $xml, [System.Text.Encoding]::UTF8)

# ---- Verify ----
$v = [System.IO.File]::ReadAllText($mainFile, [System.Text.Encoding]::UTF8)
$stillHasConvert = ($v -match "Convert\.ToString")
$hasIsDBNull     = ($v -match "IsDBNull")
$hasBC30521Risk  = $stillHasConvert

Write-Host ""
Write-Host "=== VERIFICATION ==="
Write-Host "Convert.ToString() still present (BC30521 risk): $stillHasConvert"
Write-Host "IsDBNull() applied (null-safe): $hasIsDBNull"
if (-not $stillHasConvert -and $hasIsDBNull) {
    Write-Host "RESULT: ALL CLEAR - BC30521 errors should be gone"
} else {
    Write-Host "RESULT: Review needed"
}
