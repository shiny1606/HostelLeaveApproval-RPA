Add-Type -AssemblyName Microsoft.Office.Interop.Excel

$path = "D:\uipath\HostelLeaveApproval\HostelDB.xlsx"

$excel = New-Object -ComObject Excel.Application
$excel.Visible = $false
$excel.DisplayAlerts = $false

$wb = $excel.Workbooks.Open($path)
$ws = $wb.Sheets.Item("LeaveRequests")

# Find header row to detect column positions dynamically
$headerRow = 1
$lastCol = $ws.UsedRange.Columns.Count
$lastRow = $ws.UsedRange.Rows.Count

Write-Host "=== HEADERS ==="
$colMap = @{}
for ($c = 1; $c -le $lastCol; $c++) {
    $hdr = $ws.Cells.Item($headerRow, $c).Value2
    Write-Host "  Col $c : $hdr"
    if ($hdr -ne $null) { $colMap[$hdr.Trim()] = $c }
}

$statusCol = $colMap["Status"]
Write-Host ""
Write-Host "Status column index: $statusCol"
Write-Host "Total data rows: $($lastRow - 1)"
Write-Host ""
Write-Host "=== DATA ROWS ==="

for ($r = 2; $r -le $lastRow; $r++) {
    $sid    = $ws.Cells.Item($r, $colMap["StudentID"]).Value2
    $sname  = $ws.Cells.Item($r, $colMap["StudentName"]).Value2
    $pemail = $ws.Cells.Item($r, $colMap["ParentEmail"]).Value2
    $status = $ws.Cells.Item($r, $statusCol).Value2
    Write-Host "Row $r | StudentID='$sid' | Name='$sname' | Email='$pemail' | Status='$status'"
}

Write-Host ""
Write-Host "=== RESETTING Status TO Pending ==="
for ($r = 2; $r -le $lastRow; $r++) {
    $sid = $ws.Cells.Item($r, $colMap["StudentID"]).Value2
    if ($sid -ne $null -and $sid.ToString().Trim() -ne "") {
        $ws.Cells.Item($r, $statusCol).Value2 = "Pending"
        Write-Host "  Row $r reset to Pending"
    }
}

$wb.Save()
$wb.Close($true)
$excel.Quit()
[System.Runtime.Interopservices.Marshal]::ReleaseComObject($excel) | Out-Null

Write-Host ""
Write-Host "DONE - Excel saved with Status=Pending"
