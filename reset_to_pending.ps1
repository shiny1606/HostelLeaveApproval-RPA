
# Close any Excel processes holding the file, then reset Status to Pending
Get-Process -Name "EXCEL" -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
Start-Sleep -Seconds 2

$xlFile = "D:\uipath\HostelLeaveApproval\HostelDB.xlsx"
$sheetName = "LeaveRequests"

$excel = New-Object -ComObject Excel.Application
$excel.Visible = $false
$excel.DisplayAlerts = $false
$wb = $excel.Workbooks.Open($xlFile)
$ws = $wb.Sheets.Item($sheetName)

# Find header row to locate Status and Timestamp columns
$statusCol = 0
$tsCol = 0
for ($c = 1; $c -le 10; $c++) {
    $hdr = $ws.Cells.Item(1, $c).Text.Trim().ToLower()
    if ($hdr -eq "status")    { $statusCol = $c }
    if ($hdr -eq "timestamp") { $tsCol = $c }
}

Write-Host "Status col: $statusCol | Timestamp col: $tsCol"

# Reset rows 2-10 (stops at empty StudentID)
for ($r = 2; $r -le 10; $r++) {
    $sid = $ws.Cells.Item($r, 1).Text.Trim()
    if ($sid -eq "") { break }
    if ($statusCol -gt 0) { $ws.Cells.Item($r, $statusCol).Value2 = "Pending" }
    if ($tsCol -gt 0)     { $ws.Cells.Item($r, $tsCol).Value2 = "" }
    Write-Host "Reset $sid -> Pending"
}

$wb.Save()
$wb.Close($false)
$excel.Quit()
[System.Runtime.Interopservices.Marshal]::ReleaseComObject($ws)   | Out-Null
[System.Runtime.Interopservices.Marshal]::ReleaseComObject($wb)   | Out-Null
[System.Runtime.Interopservices.Marshal]::ReleaseComObject($excel)| Out-Null
[System.GC]::Collect()
[System.GC]::WaitForPendingFinalizers()
Write-Host "Done! All rows reset to Pending."
