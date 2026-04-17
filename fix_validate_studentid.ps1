# Fix Main.xaml - remove studentID argument from ValidateResponse invocation using regex
$file = "D:\uipath\HostelLeaveApproval\Main.xaml"
$c = [System.IO.File]::ReadAllText($file, [System.Text.Encoding]::UTF8)

# Use regex to remove the studentID InArgument block inside InvokeWorkflowFile_29
$pattern = '\s*<InArgument x:TypeArguments="x:String" x:Key="studentID">\s*<VisualBasicValue x:TypeArguments="x:String" ExpressionText="studentID" sap2010:WorkflowViewState\.IdRef="VisualBasicValue`1_87" />\s*</InArgument>'

$c = [System.Text.RegularExpressions.Regex]::Replace($c, $pattern, '')

[System.IO.File]::WriteAllText($file, $c, [System.Text.Encoding]::UTF8)

# Verify
$check = [System.IO.File]::ReadAllText($file, [System.Text.Encoding]::UTF8)
$remaining = [regex]::Matches($check, 'VisualBasicValue`1_87')
Write-Host "Remaining _87 refs: $($remaining.Count)  (should be 0)"
Write-Host "DONE"
