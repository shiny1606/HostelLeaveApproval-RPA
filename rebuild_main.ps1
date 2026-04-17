
$file = "D:\uipath\HostelLeaveApproval\Main.xaml"
$existing = [System.IO.File]::ReadAllText($file)

# Keep everything up to and including the references block (namespaces, assemblies)
$marker = "</TextExpression.ReferencesForImplementation>"
$idx = $existing.IndexOf($marker)
if ($idx -lt 0) { Write-Output "ERROR: marker not found"; exit 1 }
$header = $existing.Substring(0, $idx + $marker.Length)

$body = @'

  <Sequence sap2010:WorkflowViewState.IdRef="Seq_Main">
    <Sequence.Variables>
      <Variable x:TypeArguments="x:String" Name="studentID" />
      <Variable x:TypeArguments="x:String" Name="studentName" />
      <Variable x:TypeArguments="x:String" Name="parentEmail" />
      <Variable x:TypeArguments="x:String" Name="leaveFrom" />
      <Variable x:TypeArguments="x:String" Name="leaveTo" />
      <Variable x:TypeArguments="x:String" Name="reason" />
      <Variable x:TypeArguments="x:String" Name="destination" />
      <Variable x:TypeArguments="x:String" Name="parentDecision" />
    </Sequence.Variables>

    <!-- PHASE 1: Send ALL parent emails at once -->
    <ueab:ExcelApplicationCard DisplayName="Phase 1 - Use Excel File HostelDB.xlsx"
      ResizeWindow="None" SensitivityOperation="None"
      sap2010:WorkflowViewState.IdRef="EAC_Phase1"
      WorkbookPath="D:\\uipath\\HostelLeaveApproval\\HostelDB.xlsx">
      <ueab:ExcelApplicationCard.Body>
        <ActivityAction x:TypeArguments="ue:IWorkbookQuickHandle">
          <ActivityAction.Argument>
            <DelegateInArgument x:TypeArguments="ue:IWorkbookQuickHandle" Name="Excel" />
          </ActivityAction.Argument>
          <Sequence sap2010:WorkflowViewState.IdRef="Seq_Phase1">
            <ueab:ExcelForEachRowX DisplayName="For Each Row in LeaveRequests"
              EmptyRowBehavior="Stop" HasHeaders="True"
              sap2010:WorkflowViewState.IdRef="ForEach_Phase1"
              Range="[Excel.Sheet(&quot;LeaveRequests&quot;)]"
              SaveAfterEachRow="False">
              <ueab:ExcelForEachRowX.Body>
                <ActivityAction x:TypeArguments="ue:CurrentRowQuickHandle, x:Int32">
                  <ActivityAction.Argument1>
                    <DelegateInArgument x:TypeArguments="ue:CurrentRowQuickHandle" Name="CurrentRow" />
                  </ActivityAction.Argument1>
                  <ActivityAction.Argument2>
                    <DelegateInArgument x:TypeArguments="x:Int32" Name="CurrentIndex" />
                  </ActivityAction.Argument2>
                  <Sequence sap2010:WorkflowViewState.IdRef="Seq_Phase1_Loop">
                    <If DisplayName="If Status=Pending AND StudentID not empty AND ParentEmail not empty"
                      sap2010:WorkflowViewState.IdRef="If_Phase1"
                      Condition="[CurrentRow(&quot;Status&quot;).ToString().Trim().ToLower() = &quot;pending&quot; AndAlso CurrentRow(&quot;StudentID&quot;).ToString().Trim() &lt;&gt; &quot;&quot; AndAlso CurrentRow(&quot;ParentEmail&quot;).ToString().Trim() &lt;&gt; &quot;&quot;]">
                      <If.Then>
                        <Sequence sap2010:WorkflowViewState.IdRef="Seq_Phase1_Then">
                          <ui:InvokeWorkflowFile DisplayName="Invoke ExtractData.xaml"
                            sap2010:WorkflowViewState.IdRef="IWF_ExtractData_P1"
                            WorkflowFileName="D:\\uipath\\HostelLeaveApproval\\workflows\\ExtractData.xaml"
                            UnSafe="False">
                            <ui:InvokeWorkflowFile.Arguments>
                              <InArgument x:TypeArguments="sd:DataRow" x:Key="currentRow">[CurrentRow.Row]</InArgument>
                              <OutArgument x:TypeArguments="x:String" x:Key="studentID">[studentID]</OutArgument>
                              <OutArgument x:TypeArguments="x:String" x:Key="studentName">[studentName]</OutArgument>
                              <OutArgument x:TypeArguments="x:String" x:Key="parentEmail">[parentEmail]</OutArgument>
                              <OutArgument x:TypeArguments="x:String" x:Key="leaveFrom">[leaveFrom]</OutArgument>
                              <OutArgument x:TypeArguments="x:String" x:Key="leaveTo">[leaveTo]</OutArgument>
                              <OutArgument x:TypeArguments="x:String" x:Key="reason">[reason]</OutArgument>
                              <OutArgument x:TypeArguments="x:String" x:Key="destination">[destination]</OutArgument>
                            </ui:InvokeWorkflowFile.Arguments>
                          </ui:InvokeWorkflowFile>
                          <ui:InvokeWorkflowFile DisplayName="Invoke SendParentEmail.xaml"
                            sap2010:WorkflowViewState.IdRef="IWF_SendParentEmail_P1"
                            WorkflowFileName="D:\\uipath\\HostelLeaveApproval\\workflows\\SendParentEmail.xaml"
                            UnSafe="False">
                            <ui:InvokeWorkflowFile.Arguments>
                              <InArgument x:TypeArguments="x:String" x:Key="studentID">[studentID]</InArgument>
                              <InArgument x:TypeArguments="x:String" x:Key="studentName">[studentName]</InArgument>
                              <InArgument x:TypeArguments="x:String" x:Key="parentEmail">[parentEmail]</InArgument>
                              <InArgument x:TypeArguments="x:String" x:Key="leaveFrom">[leaveFrom]</InArgument>
                              <InArgument x:TypeArguments="x:String" x:Key="leaveTo">[leaveTo]</InArgument>
                              <InArgument x:TypeArguments="x:String" x:Key="reason">[reason]</InArgument>
                              <InArgument x:TypeArguments="x:String" x:Key="destination">[destination]</InArgument>
                            </ui:InvokeWorkflowFile.Arguments>
                          </ui:InvokeWorkflowFile>
                          <ui:LogMessage DisplayName="Log: Email sent to parent of studentName"
                            sap2010:WorkflowViewState.IdRef="Log_Phase1_EmailSent"
                            Level="Info"
                            Message="[&quot;Email sent to parent of: &quot; &amp; studentName]" />
                        </Sequence>
                      </If.Then>
                    </If>
                  </Sequence>
                </ActivityAction>
              </ueab:ExcelForEachRowX.Body>
            </ueab:ExcelForEachRowX>
          </Sequence>
        </ActivityAction>
      </ueab:ExcelApplicationCard.Body>
    </ueab:ExcelApplicationCard>

    <!-- PHASE 2: Wait for replies -->
    <Delay DisplayName="Wait 10 minutes for parent replies"
      sap2010:WorkflowViewState.IdRef="Delay_Phase2"
      Duration="[TimeSpan.FromMinutes(10)]" />
    <ui:LogMessage DisplayName="Log: Waiting for parent replies"
      sap2010:WorkflowViewState.IdRef="Log_Phase2_Wait"
      Level="Info"
      Message="[&quot;Waiting for parent replies...&quot;]" />

    <!-- PHASE 3: Check ALL replies ONE TIME -->
    <ueab:ExcelApplicationCard DisplayName="Phase 3 - Use Excel File HostelDB.xlsx"
      ResizeWindow="None" SensitivityOperation="None"
      sap2010:WorkflowViewState.IdRef="EAC_Phase3"
      WorkbookPath="D:\\uipath\\HostelLeaveApproval\\HostelDB.xlsx">
      <ueab:ExcelApplicationCard.Body>
        <ActivityAction x:TypeArguments="ue:IWorkbookQuickHandle">
          <ActivityAction.Argument>
            <DelegateInArgument x:TypeArguments="ue:IWorkbookQuickHandle" Name="Excel3" />
          </ActivityAction.Argument>
          <Sequence sap2010:WorkflowViewState.IdRef="Seq_Phase3">
            <ueab:ExcelForEachRowX DisplayName="For Each Row in LeaveRequests"
              EmptyRowBehavior="Stop" HasHeaders="True"
              sap2010:WorkflowViewState.IdRef="ForEach_Phase3"
              Range="[Excel3.Sheet(&quot;LeaveRequests&quot;)]"
              SaveAfterEachRow="False">
              <ueab:ExcelForEachRowX.Body>
                <ActivityAction x:TypeArguments="ue:CurrentRowQuickHandle, x:Int32">
                  <ActivityAction.Argument1>
                    <DelegateInArgument x:TypeArguments="ue:CurrentRowQuickHandle" Name="CurrentRow3" />
                  </ActivityAction.Argument1>
                  <ActivityAction.Argument2>
                    <DelegateInArgument x:TypeArguments="x:Int32" Name="CurrentIndex3" />
                  </ActivityAction.Argument2>
                  <Sequence sap2010:WorkflowViewState.IdRef="Seq_Phase3_Loop">
                    <If DisplayName="If Status=Pending AND StudentID not empty AND ParentEmail not empty"
                      sap2010:WorkflowViewState.IdRef="If_Phase3"
                      Condition="[CurrentRow3(&quot;Status&quot;).ToString().Trim().ToLower() = &quot;pending&quot; AndAlso CurrentRow3(&quot;StudentID&quot;).ToString().Trim() &lt;&gt; &quot;&quot; AndAlso CurrentRow3(&quot;ParentEmail&quot;).ToString().Trim() &lt;&gt; &quot;&quot;]">
                      <If.Then>
                        <Sequence sap2010:WorkflowViewState.IdRef="Seq_Phase3_Then">
                          <ui:InvokeWorkflowFile DisplayName="Invoke ExtractData.xaml"
                            sap2010:WorkflowViewState.IdRef="IWF_ExtractData_P3"
                            WorkflowFileName="D:\\uipath\\HostelLeaveApproval\\workflows\\ExtractData.xaml"
                            UnSafe="False">
                            <ui:InvokeWorkflowFile.Arguments>
                              <InArgument x:TypeArguments="sd:DataRow" x:Key="currentRow">[CurrentRow3.Row]</InArgument>
                              <OutArgument x:TypeArguments="x:String" x:Key="studentID">[studentID]</OutArgument>
                              <OutArgument x:TypeArguments="x:String" x:Key="studentName">[studentName]</OutArgument>
                              <OutArgument x:TypeArguments="x:String" x:Key="parentEmail">[parentEmail]</OutArgument>
                              <OutArgument x:TypeArguments="x:String" x:Key="leaveFrom">[leaveFrom]</OutArgument>
                              <OutArgument x:TypeArguments="x:String" x:Key="leaveTo">[leaveTo]</OutArgument>
                              <OutArgument x:TypeArguments="x:String" x:Key="reason">[reason]</OutArgument>
                              <OutArgument x:TypeArguments="x:String" x:Key="destination">[destination]</OutArgument>
                            </ui:InvokeWorkflowFile.Arguments>
                          </ui:InvokeWorkflowFile>
                          <ui:InvokeWorkflowFile DisplayName="Invoke MonitorInbox.xaml"
                            sap2010:WorkflowViewState.IdRef="IWF_MonitorInbox_P3"
                            WorkflowFileName="D:\\uipath\\HostelLeaveApproval\\workflows\\MonitorInbox.xaml"
                            UnSafe="False">
                            <ui:InvokeWorkflowFile.Arguments>
                              <InArgument x:TypeArguments="x:String" x:Key="studentID">[studentID]</InArgument>
                              <InArgument x:TypeArguments="x:String" x:Key="parentEmail">[parentEmail]</InArgument>
                              <OutArgument x:TypeArguments="x:String" x:Key="parentDecision">[parentDecision]</OutArgument>
                            </ui:InvokeWorkflowFile.Arguments>
                          </ui:InvokeWorkflowFile>
                          <If DisplayName="If parentDecision is Approved or Rejected"
                            sap2010:WorkflowViewState.IdRef="If_Decision_P3"
                            Condition="[parentDecision = &quot;Approved&quot; OrElse parentDecision = &quot;Rejected&quot;]">
                            <If.Then>
                              <Sequence sap2010:WorkflowViewState.IdRef="Seq_Decision_Then">
                                <ui:InvokeWorkflowFile DisplayName="Invoke UpdateDatabase.xaml"
                                  sap2010:WorkflowViewState.IdRef="IWF_UpdateDatabase_P3"
                                  WorkflowFileName="D:\\uipath\\HostelLeaveApproval\\workflows\\UpdateDatabase.xaml"
                                  UnSafe="False">
                                  <ui:InvokeWorkflowFile.Arguments>
                                    <InArgument x:TypeArguments="x:String" x:Key="studentID">[studentID]</InArgument>
                                    <InArgument x:TypeArguments="x:String" x:Key="parentDecision">[parentDecision]</InArgument>
                                  </ui:InvokeWorkflowFile.Arguments>
                                </ui:InvokeWorkflowFile>
                                <ui:InvokeWorkflowFile DisplayName="Invoke SendNotifications.xaml"
                                  sap2010:WorkflowViewState.IdRef="IWF_SendNotifications_P3"
                                  WorkflowFileName="D:\\uipath\\HostelLeaveApproval\\workflows\\SendNotifications.xaml"
                                  UnSafe="False">
                                  <ui:InvokeWorkflowFile.Arguments>
                                    <InArgument x:TypeArguments="x:String" x:Key="studentID">[studentID]</InArgument>
                                    <InArgument x:TypeArguments="x:String" x:Key="studentName">[studentName]</InArgument>
                                    <InArgument x:TypeArguments="x:String" x:Key="parentEmail">[parentEmail]</InArgument>
                                    <InArgument x:TypeArguments="x:String" x:Key="parentDecision">[parentDecision]</InArgument>
                                    <InArgument x:TypeArguments="x:String" x:Key="leaveFrom">[leaveFrom]</InArgument>
                                    <InArgument x:TypeArguments="x:String" x:Key="leaveTo">[leaveTo]</InArgument>
                                  </ui:InvokeWorkflowFile.Arguments>
                                </ui:InvokeWorkflowFile>
                                <ui:LogMessage DisplayName="Log: Decision for student"
                                  sap2010:WorkflowViewState.IdRef="Log_Decision_P3"
                                  Level="Info"
                                  Message="[&quot;Decision for &quot; &amp; studentName &amp; &quot;: &quot; &amp; parentDecision]" />
                              </Sequence>
                            </If.Then>
                            <If.Else>
                              <Sequence sap2010:WorkflowViewState.IdRef="Seq_Decision_Else">
                                <ui:LogMessage DisplayName="Log: No reply from parent"
                                  sap2010:WorkflowViewState.IdRef="Log_NoReply_P3"
                                  Level="Warn"
                                  Message="[&quot;No reply from parent of: &quot; &amp; studentName &amp; &quot; - Status remains Pending&quot;]" />
                              </Sequence>
                            </If.Else>
                          </If>
                        </Sequence>
                      </If.Then>
                    </If>
                  </Sequence>
                </ActivityAction>
              </ueab:ExcelForEachRowX.Body>
            </ueab:ExcelForEachRowX>
          </Sequence>
        </ActivityAction>
      </ueab:ExcelApplicationCard.Body>
    </ueab:ExcelApplicationCard>

    <!-- FINAL LOG -->
    <ui:LogMessage DisplayName="Log: All students processed"
      sap2010:WorkflowViewState.IdRef="Log_AllProcessed"
      Level="Info"
      Message="[&quot;All students processed!&quot;]" />

  </Sequence>
</Activity>
'@

$newContent = $header + $body
[System.IO.File]::WriteAllText($file, $newContent, [System.Text.UTF8Encoding]::new($false))
Write-Output "Main.xaml rebuilt successfully. Length: $($newContent.Length) chars"
