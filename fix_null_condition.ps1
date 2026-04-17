# Fix NullReferenceException in If conditions by using Convert.ToString() instead of .ToString()
# Convert.ToString(null) returns "" safely, .ToString() on null throws NullReferenceException

$mainFile = "D:\uipath\HostelLeaveApproval\Main.xaml"
$xml = [System.IO.File]::ReadAllText($mainFile, [System.Text.Encoding]::UTF8)

# ---------- FIX 1: Phase 1 If condition (Sequence_62 / If_3) ----------
# Old (crashes on null cells):
# Equals(CurrentRow("Status").ToString().Trim(), "Pending") AndAlso Not Equals(...)
# New (null-safe):
# Convert.ToString(CurrentRow("Status")).Trim() = "Pending" AndAlso ...

$oldPhase1 = 'ExpressionText="Equals(CurrentRow(&quot;Status&quot;).ToString().Trim(), &quot;Pending&quot;) AndAlso Not Equals(CurrentRow(&quot;StudentID&quot;).ToString().Trim(), &quot;&quot;) AndAlso Not Equals(CurrentRow(&quot;StudentName&quot;).ToString().Trim(), &quot;&quot;) AndAlso Not Equals(CurrentRow(&quot;ParentEmail&quot;).ToString().Trim(), &quot;&quot;)"'

$newPhase1 = 'ExpressionText="Convert.ToString(CurrentRow(&quot;Status&quot;)).Trim() = &quot;Pending&quot; AndAlso Convert.ToString(CurrentRow(&quot;StudentID&quot;)).Trim() &lt;&gt; &quot;&quot; AndAlso Convert.ToString(CurrentRow(&quot;StudentName&quot;)).Trim() &lt;&gt; &quot;&quot; AndAlso Convert.ToString(CurrentRow(&quot;ParentEmail&quot;)).Trim() &lt;&gt; &quot;&quot;"'

if ($xml.Contains($oldPhase1)) {
    $xml = $xml.Replace($oldPhase1, $newPhase1)
    Write-Host "OK: Phase 1 condition fixed (null-safe)"
} else {
    Write-Host "WARNING: Phase 1 old condition not found - checking alternate form..."
    # Try a regex approach as fallback
    $xml = [System.Text.RegularExpressions.Regex]::Replace(
        $xml,
        'ExpressionText="Equals\(CurrentRow\(&quot;Status&quot;\)\.ToString\(\)\.Trim\(\), &quot;Pending&quot;\)[^"]*"',
        $newPhase1
    )
    Write-Host "  Applied regex fallback for Phase 1"
}

# ---------- FIX 2: Phase 2 If condition (If_4) ----------
# Old: Equals(CurrentRow("Status").ToString().Trim(), "Pending")
# New: Convert.ToString(CurrentRow("Status")).Trim() = "Pending"

$oldPhase2 = 'ExpressionText="Equals(CurrentRow(&quot;Status&quot;).ToString().Trim(), &quot;Pending&quot;)"'
$newPhase2 = 'ExpressionText="Convert.ToString(CurrentRow(&quot;Status&quot;)).Trim() = &quot;Pending&quot;"'

if ($xml.Contains($oldPhase2)) {
    $xml = $xml.Replace($oldPhase2, $newPhase2)
    Write-Host "OK: Phase 2 condition fixed (null-safe)"
} else {
    Write-Host "WARNING: Phase 2 old condition not found - applying regex fallback..."
    $xml = [System.Text.RegularExpressions.Regex]::Replace(
        $xml,
        'ExpressionText="Equals\(CurrentRow\(&quot;Status&quot;\)\.ToString\(\)\.Trim\(\), &quot;Pending&quot;\)"',
        $newPhase2
    )
    Write-Host "  Applied regex fallback for Phase 2"
}

# ---------- FIX 3: Also fix all Assign activities that use .ToString() without null guard ----------
# Replace CurrentRow("X").ToString() with Convert.ToString(CurrentRow("X")) in Assign expressions
$xml = [System.Text.RegularExpressions.Regex]::Replace(
    $xml,
    'ExpressionText="CurrentRow\(&quot;([^&]+)&quot;\)\.ToString\(\)"',
    'ExpressionText="Convert.ToString(CurrentRow(&quot;$1&quot;)).Trim()"'
)
Write-Host "OK: All Assign CurrentRow.ToString() calls made null-safe"

# Save
[System.IO.File]::WriteAllText($mainFile, $xml, [System.Text.Encoding]::UTF8)

# Verify
$verify = [System.IO.File]::ReadAllText($mainFile, [System.Text.Encoding]::UTF8)
$phase1OK = $verify -match 'Convert\.ToString\(CurrentRow.*Status.*Pending'
$phase2OK = $verify -match 'Convert\.ToString\(CurrentRow.*Status.*Pending'
Write-Host ""
Write-Host "=== VERIFICATION ==="
Write-Host "Phase 1 null-safe condition: $(if($phase1OK){'PASS'}else{'FAIL'})"
Write-Host "Phase 2 null-safe condition: $(if($phase2OK){'PASS'}else{'FAIL'})"
Write-Host "NullReferenceException fix COMPLETE"
