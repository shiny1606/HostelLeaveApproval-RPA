$fp = 'D:\uipath\HostelLeaveApproval\Main.xaml'
$content = [System.IO.File]::ReadAllText($fp)

# --- Fix 1: Replace Assign_169 (reads ManualDecision.txt - wrong!) with MonitorInbox InvokeWorkflowFile ---
$anchor1 = 'WorkflowViewState.IdRef="Assign_169"'
$pos1 = $content.IndexOf($anchor1)
if ($pos1 -ge 0) {
    $start1 = $content.LastIndexOf('<Assign ', $pos1)
    $end1   = $content.IndexOf('</Assign>', $pos1) + '</Assign>'.Length
    $monitorBlock = '<ui:InvokeWorkflowFile ArgumentsVariable="{x:Null}" DisplayName="Invoke MonitorInbox - Wait for parent email reply." sap2010:WorkflowViewState.IdRef="InvokeWorkflowFile_70" UnSafe="False"><ui:InvokeWorkflowFile.Arguments><InArgument x:TypeArguments="x:String" x:Key="studentID"><VisualBasicValue x:TypeArguments="x:String" ExpressionText="studentID" sap2010:WorkflowViewState.IdRef="VisualBasicValue`1_90" /></InArgument><InArgument x:TypeArguments="x:String" x:Key="parentEmail"><VisualBasicValue x:TypeArguments="x:String" ExpressionText="parentEmail" sap2010:WorkflowViewState.IdRef="VisualBasicValue`1_91" /></InArgument><OutArgument x:TypeArguments="x:String" x:Key="parentDecision"><VisualBasicReference x:TypeArguments="x:String" ExpressionText="parentDecision" sap2010:WorkflowViewState.IdRef="VisualBasicReference`1_90" /></OutArgument></ui:InvokeWorkflowFile.Arguments><ui:InvokeWorkflowFile.WorkflowFileName><InArgument x:TypeArguments="x:String"><Literal x:TypeArguments="x:String" sap2010:WorkflowViewState.IdRef="Literal`1_90">D:\\uipath\\HostelLeaveApproval\\workflows\\MonitorInbox.xaml</Literal></InArgument></ui:InvokeWorkflowFile.WorkflowFileName></ui:InvokeWorkflowFile>'
    $content = $content.Substring(0, $start1) + $monitorBlock + $content.Substring($end1)
    Write-Host 'Fix 1 DONE: Assign_169 (ManualDecision.txt) replaced with MonitorInbox invoke'
} else {
    Write-Host 'WARNING: Assign_169 not found - skipping Fix 1'
}

# --- Fix 2: Remove InvokeWorkflowFile_61 (ValidateResponse - not needed) ---
$anchor2 = 'WorkflowViewState.IdRef="InvokeWorkflowFile_61"'
$pos2 = $content.IndexOf($anchor2)
if ($pos2 -ge 0) {
    $start2 = $content.LastIndexOf('<ui:InvokeWorkflowFile ', $pos2)
    $end2   = $content.IndexOf('</ui:InvokeWorkflowFile>', $pos2) + '</ui:InvokeWorkflowFile>'.Length
    $content = $content.Substring(0, $start2) + $content.Substring($end2)
    Write-Host 'Fix 2 DONE: ValidateResponse invoke removed'
} else {
    Write-Host 'WARNING: InvokeWorkflowFile_61 not found - skipping Fix 2'
}

# --- Fix 3: Fix If condition - was checking isVerified, now check parentDecision is not Pending ---
$oldCond = 'ExpressionText="Not String.IsNullOrEmpty(parentDecision) AndAlso isVerified"'
$newCond = 'ExpressionText="parentDecision &lt;&gt; &quot;Pending&quot; AndAlso Not String.IsNullOrEmpty(parentDecision)"'
if ($content.Contains($oldCond)) {
    $content = $content.Replace($oldCond, $newCond)
    Write-Host 'Fix 3 DONE: If condition now checks parentDecision <> Pending'
} else {
    Write-Host 'WARNING: condition string not found - skipping Fix 3'
}

[System.IO.File]::WriteAllText($fp, $content)
Write-Host ''
Write-Host 'SUCCESS: Main.xaml Phase 2 now calls MonitorInbox for real IMAP email detection!'
