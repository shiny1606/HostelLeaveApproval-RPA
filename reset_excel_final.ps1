
# Reset all student rows to Pending and clear Timestamp
$xlFile = "D:\uipath\HostelLeaveApproval\HostelDB.xlsx"

$excel = New-Object -ComObject Excel.Application
$excel.Visible = $false
$excel.DisplayAlerts = $false

$wb = $excel.Workbooks.Open($xlFile)
$ws = $wb.Sheets.Item("LeaveRequests")

$statusCol = 0
$tsCol = 0
for ($c = 1; $c -le 15; $c++) {
    $hdr = $ws.Cells.Item(1, $c).Text.Trim()
    if ($hdr -eq "Status")    { $statusCol = $c }
    if ($hdr -eq "Timestamp") { $tsCol = $c }
}

for ($r = 2; $r -le 10; $r++) {
    $sid = $ws.Cells.Item($r, 1).Text.Trim()
    if ($sid -eq "") { break }
    if ($statusCol -gt 0) { $ws.Cells.Item($r, $statusCol).Value2 = "Pending" }
    if ($tsCol -gt 0)     { $ws.Cells.Item($r, $tsCol).Value2 = "" }
    Write-Host "Reset $sid to Pending"
}

$wb.Save()
$wb.Close($false)
$excel.Quit()
[System.Runtime.Interopservices.Marshal]::ReleaseComObject($excel) | Out-Null
Write-Host "Excel reset complete."
