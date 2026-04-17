
# Direct line-by-line removal approach - more reliable than XML DOM
$file = "D:\uipath\HostelLeaveApproval\workflows\UpdateDatabase.xaml"
$lines = Get-Content $file -Encoding UTF8

# Patterns to remove (exact variable lines we want gone)
$removePatterns = @(
    'Name="UiPathEventConnector"',
    'Name="UiPathEvent"',
    'Name="UiPathEventObjectType"',
    'Name="UiPathEventObjectId"',
    'Name="UiPathAdditionalEventData"',
    'Name="currentRow"',
    'Name="CurrentIndex"',
    'Name="studentName"',
    'Name="parentEmail"',
    'Name="leaveFrom"',
    'Name="leaveTo"',
    'Name="reason"',
    'Name="destination"',
    'Name="isVerified"'
)

$kept = 0
$removed = 0
$newLines = foreach ($line in $lines) {
    $shouldRemove = $false
    foreach ($pattern in $removePatterns) {
        if ($line -match [regex]::Escape($pattern)) {
            $shouldRemove = $true
            break
        }
    }
    if ($shouldRemove) {
        $removed++
    } else {
        $kept++
        $line
    }
}

$newLines | Set-Content $file -Encoding UTF8
Write-Host "UpdateDatabase.xaml: kept $kept lines, removed $removed variable lines"

# Repeat for Main.xaml - only remove UiPath event variables there
$mainFile = "D:\uipath\HostelLeaveApproval\Main.xaml"
$mainLines = Get-Content $mainFile -Encoding UTF8
$uiPathPatterns = @(
    'Name="UiPathEventConnector"',
    'Name="UiPathEvent"',
    'Name="UiPathEventObjectType"',
    'Name="UiPathEventObjectId"',
    'Name="UiPathAdditionalEventData"'
)
$removedMain = 0
$newMainLines = foreach ($line in $mainLines) {
    $shouldRemove = $false
    foreach ($pattern in $uiPathPatterns) {
        if ($line -match [regex]::Escape($pattern)) { $shouldRemove = $true; break }
    }
    if ($shouldRemove) { $removedMain++ } else { $line }
}
$newMainLines | Set-Content $mainFile -Encoding UTF8
Write-Host "Main.xaml: removed $removedMain UiPath event variable lines"
Write-Host "All done!"
