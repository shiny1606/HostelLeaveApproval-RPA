$fp = 'D:\uipath\HostelLeaveApproval\workflows\MonitorInbox.xaml'
$content = [System.IO.File]::ReadAllText($fp)

# -----------------------------------------------------------------------
# Fix A: Remove the child-element TimeoutMS we added previously (wrong approach)
#        and put TimeoutMS="120000" as a direct attribute on the opening tag
# -----------------------------------------------------------------------
$oldTimeoutChild = '
            <ui:GetIMAPMailMessages.TimeoutMS>
              <InArgument x:TypeArguments="x:Int32">
                <Literal x:TypeArguments="x:Int32" sap2010:WorkflowViewState.IdRef="Literal_TimeoutMS_1" Value="120000" />
              </InArgument>
            </ui:GetIMAPMailMessages.TimeoutMS>'

if ($content.Contains($oldTimeoutChild)) {
    $content = $content.Replace($oldTimeoutChild, '')
    Write-Host 'Removed old child TimeoutMS element'
} else {
    Write-Host 'Child TimeoutMS element not found - skipping removal'
}

# Add TimeoutMS="120000" as a direct attribute on the GetIMAPMailMessages opening tag
$anchor = 'sap2010:WorkflowViewState.IdRef="GetIMAPMailMessages_1"'
if ($content.Contains($anchor)) {
    $content = $content.Replace($anchor, $anchor + ' TimeoutMS="120000"')
    Write-Host 'Fix A DONE: TimeoutMS="120000" added as direct attribute'
} else {
    Write-Host 'WARNING: GetIMAPMailMessages_1 anchor not found'
}

# -----------------------------------------------------------------------
# Fix B: Wrap GetIMAPMailMessages in TryCatch so IMAP failure is caught,
#        logged with the REAL error message, and emailList set to empty list
#        so the While loop simply finds 0 emails and continues gracefully.
# -----------------------------------------------------------------------

# Find the exact start and end of the GetIMAPMailMessages element
$gmailOpen = $content.IndexOf('<ui:GetIMAPMailMessages ')
$gmailClose = $content.IndexOf('</ui:GetIMAPMailMessages>') + '</ui:GetIMAPMailMessages>'.Length

if ($gmailOpen -ge 0 -and $gmailClose -gt $gmailOpen) {

    $imapBlock = $content.Substring($gmailOpen, $gmailClose - $gmailOpen)

    # Build the TryCatch wrapper (indented to match surrounding context)
    $tryCatchBlock = @"
<TryCatch DisplayName="Try IMAP - handle timeout/auth errors gracefully" sap2010:WorkflowViewState.IdRef="TryCatch_IMAP_1" xmlns="http://schemas.microsoft.com/netfx/2009/xaml/activities" xmlns:s="clr-namespace:System;assembly=System.Private.CoreLib" xmlns:sap2010="http://schemas.microsoft.com/netfx/2010/xaml/activities/presentation" xmlns:scg="clr-namespace:System.Collections.Generic;assembly=System.Private.CoreLib" xmlns:snm="clr-namespace:System.Net.Mail;assembly=System.Net.Mail" xmlns:ui="http://schemas.uipath.com/workflow/activities">
              <TryCatch.Try>
                <Sequence>
                  $imapBlock
                </Sequence>
              </TryCatch.Try>
              <TryCatch.Catches>
                <Catch x:TypeArguments="s:Exception" sap2010:WorkflowViewState.IdRef="Catch_IMAP_1" xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml">
                  <ActivityAction x:TypeArguments="s:Exception">
                    <ActivityAction.Argument>
                      <DelegateInArgument x:TypeArguments="s:Exception" Name="imapEx" />
                    </ActivityAction.Argument>
                    <Sequence>
                      <ui:LogMessage DisplayName="Log IMAP error details" sap2010:WorkflowViewState.IdRef="LogMessage_IMAP_ERR">
                        <ui:LogMessage.Level>
                          <InArgument x:TypeArguments="ui:LogLevel">
                            <Literal x:TypeArguments="ui:LogLevel" sap2010:WorkflowViewState.IdRef="Literal_IMAP_ERR_LVL" Value="Warn" />
                          </InArgument>
                        </ui:LogMessage.Level>
                        <ui:LogMessage.Message>
                          <InArgument x:TypeArguments="x:Object" xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml">
                            <VisualBasicValue x:TypeArguments="x:Object" ExpressionText="&quot;IMAP Error: &quot; &amp; imapEx.Message" sap2010:WorkflowViewState.IdRef="VBV_IMAP_ERR" />
                          </InArgument>
                        </ui:LogMessage.Message>
                      </ui:LogMessage>
                      <Assign DisplayName="Set emailList to empty on IMAP failure" sap2010:WorkflowViewState.IdRef="Assign_IMAP_EMPTY">
                        <Assign.To>
                          <OutArgument x:TypeArguments="scg:List(snm:MailMessage)" xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml">
                            <VisualBasicReference x:TypeArguments="scg:List(snm:MailMessage)" ExpressionText="emailList" sap2010:WorkflowViewState.IdRef="VBR_IMAP_EMPTY" />
                          </OutArgument>
                        </Assign.To>
                        <Assign.Value>
                          <InArgument x:TypeArguments="scg:List(snm:MailMessage)" xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml">
                            <VisualBasicValue x:TypeArguments="scg:List(snm:MailMessage)" ExpressionText="New List(Of System.Net.Mail.MailMessage)()" sap2010:WorkflowViewState.IdRef="VBV_IMAP_EMPTY" />
                          </InArgument>
                        </Assign.Value>
                      </Assign>
                    </Sequence>
                  </ActivityAction>
                </Catch>
              </TryCatch.Catches>
            </TryCatch>
"@

    $content = $content.Substring(0, $gmailOpen) + $tryCatchBlock + $content.Substring($gmailClose)
    Write-Host 'Fix B DONE: GetIMAPMailMessages wrapped in TryCatch'
} else {
    Write-Host 'WARNING: Could not find GetIMAPMailMessages block for TryCatch wrapping'
}

[System.IO.File]::WriteAllText($fp, $content)
Write-Host ''
Write-Host 'SUCCESS: MonitorInbox.xaml updated - IMAP errors now caught and logged!'
