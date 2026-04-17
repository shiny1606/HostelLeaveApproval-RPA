
$decFolder = "D:\uipath\HostelLeaveApproval\decisions"
foreach ($id in @("S001", "S002", "S003", "S004")) {
    $fp = "$decFolder\$id.txt"
    if (Test-Path $fp) {
        $val = (Get-Content $fp -Raw).Trim()
        Write-Output "$id = $val"
    } else {
        Write-Output "$id = FILE MISSING"
    }
}
