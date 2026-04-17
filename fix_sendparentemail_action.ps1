
$file = "D:\uipath\HostelLeaveApproval\workflows\SendParentEmail.xaml"
$content = Get-Content $file -Raw -Encoding UTF8

# Fix Action=Forward -> Action=SendNew
$content = $content -replace 'Action="Forward"', 'Action="SendNew"'

# Fix UseOAuth="{x:Null}" -> UseOAuth set inline (remove null override)
$content = $content -replace 'UseOAuth="\{x:Null\}"', 'UseOAuth="True"'

Set-Content $file -Value $content -Encoding UTF8
Write-Host "Fixed: Action=SendNew, UseOAuth=True in SendParentEmail.xaml"
