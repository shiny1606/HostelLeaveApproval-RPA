# Fix SendParentEmail.xaml - replace To="[parentEmail]" with hardcoded shiny3420@gmail.com
$file = "D:\uipath\HostelLeaveApproval\workflows\SendParentEmail.xaml"
$c = [System.IO.File]::ReadAllText($file, [System.Text.Encoding]::UTF8)

# Replace To="[parentEmail]" with To="shiny3420@gmail.com"
$c = $c.Replace('To="[parentEmail]"', 'To="shiny3420@gmail.com"')

[System.IO.File]::WriteAllText($file, $c, [System.Text.Encoding]::UTF8)
Write-Host "FIXED: To field set to shiny3420@gmail.com"

# Verify
$check = [System.IO.File]::ReadAllText($file, [System.Text.Encoding]::UTF8)
if ($check -match 'To="shiny3420@gmail.com"') {
    Write-Host "VERIFIED: To = shiny3420@gmail.com confirmed"
} else {
    Write-Host "WARNING: Fix may not have applied"
}
