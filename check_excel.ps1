$excel = New-Object -ComObject Excel.Application
$excel.Visible = $false
$wb = $excel.Workbooks.Open("D:\uipath\HostelLeaveApproval\HostelDB.xlsx")
$ws = $wb.Sheets.Item("LeaveRequests")
$lastRow = $ws.UsedRange.Rows.Count
Write-Host "Total rows (including header): $lastRow"
for ($i = 2; $i -le $lastRow; $i++) {
    $studentID   = $ws.Cells.Item($i, 1).Value2
    $studentName = $ws.Cells.Item($i, 2).Value2
    $parentEmail = $ws.Cells.Item($i, 3).Value2
    $status      = $ws.Cells.Item($i, 9).Value2
    Write-Host "Row $i | StudentID: $studentID | StudentName: $studentName | ParentEmail: $parentEmail | Status: $status"
}
$wb.Close($false)
$excel.Quit()
[System.Runtime.Interopservices.Marshal]::ReleaseComObject($excel) | Out-Null
Write-Host "Done."
