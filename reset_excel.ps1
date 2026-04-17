$excel = New-Object -ComObject Excel.Application
$excel.Visible = $false
$wb = $excel.Workbooks.Open("D:\uipath\HostelLeaveApproval\HostelDB.xlsx")
$ws = $wb.Sheets.Item("LeaveRequests")
$lastRow = $ws.UsedRange.Rows.Count
Write-Host "Total rows including header: $lastRow"

$statusCol = 0
for ($c = 1; $c -le $ws.UsedRange.Columns.Count; $c++) {
    $header = $ws.Cells.Item(1, $c).Value2
    Write-Host "Col $c = $header"
    if ($header -eq "Status") {
        $statusCol = $c
    }
}

Write-Host "Status column index: $statusCol"

for ($r = 2; $r -le $lastRow; $r++) {
    $ws.Cells.Item($r, $statusCol).Value2 = "Pending"
    Write-Host "Row $r reset to Pending"
}

$wb.Save()
$wb.Close($true)
$excel.Quit()
[System.Runtime.InteropServices.Marshal]::ReleaseComObject($excel) | Out-Null
Write-Host "ALL DONE - Excel reset to Pending"
