# Remove parentEmail from SendNotifications invocation in Main.xaml
$file = "D:\uipath\HostelLeaveApproval\Main.xaml"
$c = [System.IO.File]::ReadAllText($file, [System.Text.Encoding]::UTF8)

# Target the exact parentEmail InArgument block in SendNotifications (IdRef _35)
$pattern = '\s*<InArgument x:TypeArguments="x:String" x:Key="parentEmail">\s*<VisualBasicValue x:TypeArguments="x:String" ExpressionText="parentEmail" sap2010:WorkflowViewState\.IdRef="VisualBasicValue`1_35"\s*/>\s*</InArgument>'

$newContent = [System.Text.RegularExpressions.Regex]::Replace($c, $pattern, '')

# Also remove parentEmail from ValidateResponse block if still present (IdRef _31)
$pattern2 = '\s*<InArgument x:TypeArguments="x:String" x:Key="parentEmail">\s*<VisualBasicValue x:TypeArguments="x:String" ExpressionText="parentEmail" sap2010:WorkflowViewState\.IdRef="VisualBasicValue`1_31"\s*/>\s*</InArgument>'

$newContent = [System.Text.RegularExpressions.Regex]::Replace($newContent, $pattern2, '')

[System.IO.File]::WriteAllText($file, $newContent, [System.Text.Encoding]::UTF8)

# Verify
$check = [System.IO.File]::ReadAllText($file, [System.Text.Encoding]::UTF8)
$count35 = ([regex]::Matches($check, 'VisualBasicValue`1_35')).Count
Write-Host "Remaining _35 refs (should be 0): $count35"
Write-Host "DONE - parentEmail removed from SendNotifications invocation"
