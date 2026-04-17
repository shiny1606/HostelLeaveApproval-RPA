
$decisionsDir = "D:\uipath\HostelLeaveApproval\decisions"
New-Item -ItemType Directory -Path $decisionsDir -Force | Out-Null

Set-Content -Path "$decisionsDir\S001.txt" -Value "APPROVE" -Encoding UTF8
Set-Content -Path "$decisionsDir\S002.txt" -Value "APPROVE" -Encoding UTF8
Set-Content -Path "$decisionsDir\S004.txt" -Value "REJECT"  -Encoding UTF8

Write-Host "Created decision files:"
Get-ChildItem $decisionsDir | ForEach-Object {
    Write-Host ("  " + $_.Name + " -> " + (Get-Content $_.FullName))
}
Write-Host "S003.txt intentionally NOT created (no reply from Shanmathi parent)"
