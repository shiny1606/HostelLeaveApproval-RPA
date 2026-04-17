# Remove parentEmail from SendNotifications invocation in Main.xaml
$file = "D:\uipath\HostelLeaveApproval\Main.xaml"
$c = [System.IO.File]::ReadAllText($file, [System.Text.Encoding]::UTF8)

# Remove the parentEmail InArgument block with IdRef _35 from SendNotifications invoke
$pattern = '\s*<InArgument x:TypeArguments="x:String" x:Key="parentEmail">\s*<VisualBasicValue x:TypeArguments="x:String" ExpressionText="parentEmail" sap2010:WorkflowViewState\.IdRef="VisualBasicValue`1_35"\s*/>\s*</InArgument>'
$c = [System.Text.RegularExpressions.Regex]::Replace($c, $pattern, '')

# Also try a broader pattern in case IdRef changed
$pattern2 = '\s*<InArgument x:TypeArguments="x:String" x:Key="parentEmail">\s*<VisualBasicValue x:TypeArguments="x:String" ExpressionText="parentEmail"[^/]*/>\s*</InArgument>'
# Only apply if _35 ref still exists (check first)
$still35 = ([regex]::Matches($c, 'VisualBasicValue`1_35')).Count
if ($still35 -gt 0) {
    Write-Host "Still found _35, trying broader pattern"
    $c = [System.Text.RegularExpressions.Regex]::Replace($c, $pattern2, '')
}

[System.IO.File]::WriteAllText($file, $c, [System.Text.Encoding]::UTF8)

$check = [System.IO.File]::ReadAllText($file, [System.Text.Encoding]::UTF8)
$remaining = ([regex]::Matches($check, 'x:Key="parentEmail"')).Count
Write-Host "Remaining parentEmail keys in Main.xaml: $remaining"
Write-Host "DONE"
