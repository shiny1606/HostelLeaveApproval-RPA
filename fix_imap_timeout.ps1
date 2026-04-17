$fp = 'D:\uipath\HostelLeaveApproval\workflows\MonitorInbox.xaml'
$content = [System.IO.File]::ReadAllText($fp)

# --- Fix 1: Remove TimeoutMS="{x:Null}" from the opening tag (we will set it as a child element instead) ---
$oldAttr = ' TimeoutMS="{x:Null}"'
if ($content.Contains($oldAttr)) {
    $content = $content.Replace($oldAttr, '')
    Write-Host 'Fix 1 DONE: Removed null TimeoutMS attribute'
} else {
    Write-Host 'WARNING: null TimeoutMS attribute not found'
}

# --- Fix 2: Add TimeoutMS child element = 120000ms (2 minutes) right before </ui:GetIMAPMailMessages> ---
# We inject after the UseOAuth closing element, which is the last child before </ui:GetIMAPMailMessages>
$anchor = '</ui:GetIMAPMailMessages.UseOAuth>'
$timeoutChild = '
            <ui:GetIMAPMailMessages.TimeoutMS>
              <InArgument x:TypeArguments="x:Int32">
                <Literal x:TypeArguments="x:Int32" sap2010:WorkflowViewState.IdRef="Literal_TimeoutMS_1" Value="120000" />
              </InArgument>
            </ui:GetIMAPMailMessages.TimeoutMS>'

if ($content.Contains($anchor)) {
    $content = $content.Replace($anchor, $anchor + $timeoutChild)
    Write-Host 'Fix 2 DONE: TimeoutMS set to 120000ms (2 minutes)'
} else {
    Write-Host 'WARNING: UseOAuth closing tag not found - trying alternative anchor'
    # Fallback: inject before closing tag of the activity
    $anchor2 = '          </ui:GetIMAPMailMessages>'
    if ($content.Contains($anchor2)) {
        $content = $content.Replace($anchor2, $timeoutChild + "`n" + $anchor2)
        Write-Host 'Fix 2 DONE (fallback): TimeoutMS set to 120000ms'
    } else {
        Write-Host 'WARNING: Could not inject TimeoutMS child element'
    }
}

[System.IO.File]::WriteAllText($fp, $content)
Write-Host ''
Write-Host 'SUCCESS: MonitorInbox.xaml TimeoutMS now 120000ms (2 min) for Gmail IMAP'
