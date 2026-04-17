# ---- FIX 1: Remove ManualTrigger from Main.xaml ----
$mainFile = "D:\uipath\HostelLeaveApproval\Main.xaml"
$mainContent = [System.IO.File]::ReadAllText($mainFile, [System.Text.Encoding]::UTF8)

# Remove ManualTrigger line
$mainFixed = [System.Text.RegularExpressions.Regex]::Replace(
    $mainContent,
    '\s*<ui:ManualTrigger[^/]*/>\s*',
    "`r`n    "
)

[System.IO.File]::WriteAllText($mainFile, $mainFixed, [System.Text.Encoding]::UTF8)
Write-Host "FIX 1 DONE: ManualTrigger removed from Main.xaml"

# ---- FIX 2: Fix Student Email To field in SendNotifications.xaml ----
$notifFile = "D:\uipath\HostelLeaveApproval\workflows\SendNotifications.xaml"
$notifContent = [System.IO.File]::ReadAllText($notifFile, [System.Text.Encoding]::UTF8)

# Replace the VisualBasicValue for student email with a Literal
$oldStudentTo = '<VisualBasicValue x:TypeArguments="x:String" ExpressionText="studentID &amp; &quot;@panimalar.ac.in&quot;"'
$newStudentTo = '<Literal x:TypeArguments="x:String"'

# Find the exact block and replace
$pattern = [System.Text.RegularExpressions.Regex]::Escape('<VisualBasicValue x:TypeArguments="x:String" ExpressionText="studentID &amp; &quot;@panimalar.ac.in&quot;"')
$notifFixed = [System.Text.RegularExpressions.Regex]::Replace(
    $notifContent,
    $pattern + '[^/]*/\s*>',
    '<Literal x:TypeArguments="x:String" sap2010:WorkflowViewState.IdRef="VisualBasicValue`1_1">shiny3420@gmail.com</Literal>'
)

[System.IO.File]::WriteAllText($notifFile, $notifFixed, [System.Text.Encoding]::UTF8)
Write-Host "FIX 2 DONE: Student email To field fixed to shiny3420@gmail.com"

# ---- FIX 3: Reset Excel Status to Pending ----
$excel = New-Object -ComObject Excel.Application
$excel.Visible = $false
$wb = $excel.Workbooks.Open("D:\uipath\HostelLeaveApproval\HostelDB.xlsx")
$ws = $wb.Sheets.Item("LeaveRequests")
$lastRow = $ws.UsedRange.Rows.Count

# Find Status column
$statusCol = 0
$timestampCol = 0
for ($c = 1; $c -le $ws.UsedRange.Columns.Count; $c++) {
    $header = $ws.Cells.Item(1, $c).Value2
    if ($header -eq "Status") { $statusCol = $c }
    if ($header -eq "Timestamp") { $timestampCol = $c }
}

Write-Host "Status col: $statusCol, Timestamp col: $timestampCol, Total rows: $lastRow"

for ($r = 2; $r -le $lastRow; $r++) {
    $ws.Cells.Item($r, $statusCol).Value2 = "Pending"
    if ($timestampCol -gt 0) { $ws.Cells.Item($r, $timestampCol).Value2 = "" }
    Write-Host "Row $r reset to Pending"
}

$wb.Save()
$wb.Close($true)
$excel.Quit()
[System.Runtime.InteropServices.Marshal]::ReleaseComObject($excel) | Out-Null
Write-Host "FIX 3 DONE: Excel reset to Pending for all rows"
Write-Host "ALL FIXES COMPLETE!"
