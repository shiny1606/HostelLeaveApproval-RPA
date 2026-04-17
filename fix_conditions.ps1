$file = "D:\uipath\HostelLeaveApproval\Main.xaml"
$c = [System.IO.File]::ReadAllText($file, [System.Text.Encoding]::UTF8)

# Fix: Replace Equals(...) with proper VB.NET = operator
$c = $c.Replace(
    'ExpressionText="Equals(CurrentRow(&quot;Status&quot;).ToString().Trim(), &quot;Pending&quot;)"',
    'ExpressionText="CurrentRow(&quot;Status&quot;).ToString().Trim() = &quot;Pending&quot;"'
)

[System.IO.File]::WriteAllText($file, $c, [System.Text.Encoding]::UTF8)
Write-Host "FIXED: Equals() replaced with = operator in both IF conditions"

# Verify
$check = [System.IO.File]::ReadAllText($file, [System.Text.Encoding]::UTF8)
$count = ([regex]::Matches($check, 'Equals\(CurrentRow')).Count
Write-Host "Remaining Equals() calls: $count"
