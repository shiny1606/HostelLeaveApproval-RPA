$fp = 'D:\uipath\HostelLeaveApproval\Main.xaml'
$content = [System.IO.File]::ReadAllText($fp)

# Remove the CurrentRow InArgument block from the UpdateDatabase invocation
# UpdateDatabase.xaml only accepts: studentID + parentDecision (no CurrentRow)
$anchor = 'WorkflowViewState.IdRef="InvokeWorkflowFile_63"'
$pos = $content.IndexOf($anchor)

if ($pos -ge 0) {
    $oldArg = '<InArgument x:TypeArguments="ue:CurrentRowQuickHandle" x:Key="CurrentRow">'
    $argPos = $content.IndexOf($oldArg, $pos)

    if ($argPos -ge 0) {
        # Find the closing </InArgument> for this specific block
        $closeTag = '</InArgument>'
        $closePos = $content.IndexOf($closeTag, $argPos) + $closeTag.Length
        # Remove from opening tag to closing tag (inclusive), including trailing newline
        $toRemove = $content.Substring($argPos, $closePos - $argPos)
        # Also eat the newline after it
        $contentAfter = $content.Substring($closePos)
        if ($contentAfter.StartsWith("`r`n")) { $closePos += 2 }
        elseif ($contentAfter.StartsWith("`n")) { $closePos += 1 }
        $content = $content.Substring(0, $argPos) + $content.Substring($closePos)
        Write-Host 'DONE: Removed CurrentRow argument from UpdateDatabase invocation'
    } else {
        Write-Host 'WARNING: CurrentRow InArgument not found near InvokeWorkflowFile_63'
    }
} else {
    Write-Host 'WARNING: InvokeWorkflowFile_63 anchor not found'
}

[System.IO.File]::WriteAllText($fp, $content)
Write-Host 'SUCCESS: Main.xaml updated - UpdateDatabase now called with studentID + parentDecision only'
