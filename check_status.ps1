
Add-Type -AssemblyName Microsoft.Office.Interop.Excel
$excel = New-Object -ComObject Excel.Application
$excel.Visible = $false
$wb = $excel.Workbooks.Open("D:\uipath\HostelLeaveApproval\HostelDB.xlsx")
$ws = $wb.Sheets.Item("LeaveRequests")

Write-Host "Current Excel Status:"
Write-Host "-----------------------------"
for ($r = 2; $r -le 5; $r++) {
    $sid    = $ws.Cells.Item($r, 1).Text
    $sname  = $ws.Cells.Item($r, 2).Text
    $status = $ws.Cells.Item($r, 8).Text
    Write-Host "$sid | $sname | $status"
}
Write-Host "-----------------------------"

$wb.Close($false)
$excel.Quit()
[System.Runtime.Interopservices.Marshal]::ReleaseComObject($excel) | Out-Null
