
$file = "D:\uipath\HostelLeaveApproval\workflows\SendParentEmail.xaml"
$content = Get-Content $file -Raw -Encoding UTF8

# Remove ManualTrigger line
$content = $content -replace '\s*<ui:ManualTrigger[^/]*/>', ''
$content = $content -replace '\s*<ui:ManualTrigger[^>]*>.*?</ui:ManualTrigger>', ''

# Remove UiPath event x:Members
$uiPathMembers = @(
    'UiPathEventConnector','UiPathEvent','UiPathEventObjectType',
    'UiPathEventObjectId','UiPathAdditionalEventData'
)
foreach ($m in $uiPathMembers) {
    $content = $content -replace "(?s)\s*<x:Property Name=""$m""[^/]*/>\s*", "`n"
}

# Remove UiPath event default value elements
foreach ($m in $uiPathMembers) {
    $content = $content -replace "(?s)\s*<this:SendParentEmail\.$m>.*?</this:SendParentEmail\.$m>\s*", "`n"
}

Set-Content $file -Value $content -Encoding UTF8
Write-Host "SendParentEmail.xaml cleaned."
