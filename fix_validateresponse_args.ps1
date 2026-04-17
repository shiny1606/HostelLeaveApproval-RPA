# Fix Main.xaml - remove studentID from ValidateResponse invocation
$file = "D:\uipath\HostelLeaveApproval\Main.xaml"
$c = [System.IO.File]::ReadAllText($file, [System.Text.Encoding]::UTF8)

# Remove the studentID InArgument from the ValidateResponse InvokeWorkflowFile block
$oldBlock = '<InArgument x:TypeArguments="x:String" x:Key="studentID">
                                <VisualBasicValue x:TypeArguments="x:String" ExpressionText="studentID" sap2010:WorkflowViewState.IdRef="VisualBasicValue`1_87" />
                              </InArgument>'

$c = $c.Replace($oldBlock, '')

[System.IO.File]::WriteAllText($file, $c, [System.Text.Encoding]::UTF8)

# Verify
$check = [System.IO.File]::ReadAllText($file, [System.Text.Encoding]::UTF8)
# Count studentID keys in ValidateResponse block area
if ($check -match 'InvokeWorkflowFile_29[\s\S]{0,2000}x:Key="studentID"') {
    Write-Host "WARNING: studentID key still present near ValidateResponse"
} else {
    Write-Host "FIXED: studentID removed from ValidateResponse invocation"
}
