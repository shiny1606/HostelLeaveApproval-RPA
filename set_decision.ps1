# =====================================================
# Hostel Leave Approval - Set Student Decision
# =====================================================
# Usage: Run this script, then type Student ID and Decision

$decFolder = "D:\uipath\HostelLeaveApproval\decisions"

Write-Host ""
Write-Host "=====================================" -ForegroundColor Cyan
Write-Host "  HOSTEL LEAVE - SET DECISION" -ForegroundColor Cyan
Write-Host "=====================================" -ForegroundColor Cyan
Write-Host ""

# Show current decisions
Write-Host "Current Decisions:" -ForegroundColor Yellow
foreach ($id in @("S001", "S002", "S003", "S004")) {
    $fp = "$decFolder\$id.txt"
    if (Test-Path $fp) {
        $val = (Get-Content $fp -Raw).Trim()
        $color = if ($val -eq "APPROVE") { "Green" } else { "Red" }
        Write-Host "  $id  =>  $val" -ForegroundColor $color
    } else {
        Write-Host "  $id  =>  (no file)" -ForegroundColor Gray
    }
}

Write-Host ""
$studentID = Read-Host "Enter Student ID (e.g. S001, S002, S003, S004) or ALL to reset all"
$decision  = Read-Host "Enter Decision (APPROVE or REJECT)"

$decision = $decision.Trim().ToUpper()
if ($decision -ne "APPROVE" -and $decision -ne "REJECT") {
    Write-Host "Invalid decision! Use APPROVE or REJECT only." -ForegroundColor Red
    exit
}

if ($studentID.ToUpper() -eq "ALL") {
    foreach ($id in @("S001", "S002", "S003", "S004")) {
        $fp = "$decFolder\$id.txt"
        Set-Content -Path $fp -Value $decision -NoNewline
        Write-Host "  $id set to $decision" -ForegroundColor Green
    }
} else {
    $fp = "$decFolder\$studentID.txt"
    Set-Content -Path $fp -Value $decision -NoNewline
    Write-Host ""
    Write-Host "  $studentID is now set to: $decision" -ForegroundColor Green
}

Write-Host ""
Write-Host "Done! Now press F5 in UiPath Studio to run." -ForegroundColor Cyan
Write-Host ""
