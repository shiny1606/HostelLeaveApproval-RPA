
$decisionsDir = "D:\uipath\HostelLeaveApproval\decisions"

Set-Content "$decisionsDir\S001.txt" "APPROVE" -Encoding UTF8
Set-Content "$decisionsDir\S002.txt" "REJECT"  -Encoding UTF8
Set-Content "$decisionsDir\S003.txt" "APPROVE" -Encoding UTF8
Set-Content "$decisionsDir\S004.txt" "REJECT"  -Encoding UTF8

Write-Host "Decision files set:"
Get-ChildItem $decisionsDir -Filter "*.txt" | ForEach-Object {
    Write-Host ("  " + $_.Name + " = " + (Get-Content $_.FullName -Raw).Trim())
}

$xlFile = "D:\uipath\HostelLeaveApproval\HostelDB.xlsx"
$excel  = New-Object -ComObject Excel.Application
$excel.Visible = $false
$excel.DisplayAlerts = $false
$wb = $excel.Workbooks.Open($xlFile)
$ws = $wb.Sheets.Item("LeaveRequests")

$statusCol = 0
$tsCol = 0
for ($c = 1; $c -le 15; $c++) {
    $h = $ws.Cells.Item(1,$c).Text.Trim()
    if ($h -eq "Status")    { $statusCol = $c }
    if ($h -eq "Timestamp") { $tsCol = $c }
}

for ($r = 2; $r -le 10; $r++) {
    $sid = $ws.Cells.Item($r,1).Text.Trim()
    if ($sid -eq "") { break }
    if ($statusCol -gt 0) { $ws.Cells.Item($r,$statusCol).Value2 = "Pending" }
    if ($tsCol -gt 0)     { $ws.Cells.Item($r,$tsCol).Value2    = "" }
    Write-Host ("Reset " + $sid + " to Pending")
}

$wb.Save()
$wb.Close($false)
$excel.Quit()
Write-Host "Excel reset done."
