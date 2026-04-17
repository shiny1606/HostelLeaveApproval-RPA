
$file = "D:\uipath\HostelLeaveApproval\workflows\UpdateDatabase.xaml"
$content = Get-Content $file -Raw -Encoding UTF8

$before = ($content | Select-String -Pattern ' xmlns=""' -AllMatches).Matches.Count
$content = $content -replace ' xmlns=""', ''
$after   = ($content | Select-String -Pattern ' xmlns=""' -AllMatches).Matches.Count

Set-Content $file -Value $content -Encoding UTF8
Write-Host "Removed $before xmlns= occurrences. Remaining: $after"
Write-Host "Done - UpdateDatabase.xaml fixed."
