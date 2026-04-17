
$file = "D:\uipath\HostelLeaveApproval\workflows\UpdateDatabase.xaml"
$existing = [System.IO.File]::ReadAllText($file)
$marker = "</TextExpression.ReferencesForImplementation>"
$idx = $existing.IndexOf($marker)
$header = $existing.Substring(0, $idx + $marker.Length)

$body = @'

  <Sequence sap2010:WorkflowViewState.IdRef="Seq_UDB_Root">
    <Sequence.Variables>
      <Variable x:TypeArguments="x:Boolean" Name="rowFound" />
    </Sequence.Variables>
    <ueab:ExcelApplicationCard DisplayName="Use Excel File to update student records"
      ResizeWindow="None" SensitivityOperation="None"
      sap2010:WorkflowViewState.IdRef="EAC_UpdateDB"
      WorkbookPath="D:\\uipath\\HostelLeaveApproval\\HostelDB.xlsx">
      <ueab:ExcelApplicationCard.Body>
        <ActivityAction x:TypeArguments="ue:IWorkbookQuickHandle">
          <ActivityAction.Argument>
            <DelegateInArgument x:TypeArguments="ue:IWorkbookQuickHandle" Name="Excel" />
          </ActivityAction.Argument>
          <Sequence sap2010:WorkflowViewState.IdRef="Seq_UDB_EAC">
            <ueab:ExcelForEachRowX DisplayName="For each row in LeaveRequests"
              EmptyRowBehavior="Stop" HasHeaders="True"
              sap2010:WorkflowViewState.IdRef="ForEach_UDB"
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
                  <Sequence sap2010:WorkflowViewState.IdRef="Seq_UDB_Loop">
                    <If DisplayName="If StudentID matches and not yet updated"
                      sap2010:WorkflowViewState.IdRef="If_UDB_Match"
                      Condition="[CurrentRow(&quot;StudentID&quot;).ToString().Trim() = studentID AndAlso Not rowFound]">
                      <If.Then>
                        <Sequence sap2010:WorkflowViewState.IdRef="Seq_UDB_Then">
                          <ueab:WriteCellX DisplayName="Write Status to Excel"
                            sap2010:WorkflowViewState.IdRef="WriteCellX_Status">
                            <ueab:WriteCellX.Cell>
                              <InArgument x:TypeArguments="ue:IReadWriteCellRef">
                                <VisualBasicValue x:TypeArguments="ue:IReadWriteCellRef"
                                  ExpressionText="CurrentRow.ByField(&quot;Status&quot;)"
                                  sap2010:WorkflowViewState.IdRef="VBV_Status_Cell" />
                              </InArgument>
                            </ueab:WriteCellX.Cell>
                            <ueab:WriteCellX.Value>
                              <InArgument x:TypeArguments="x:Object">
                                <VisualBasicValue x:TypeArguments="x:Object"
                                  ExpressionText="parentDecision"
                                  sap2010:WorkflowViewState.IdRef="VBV_Status_Val" />
                              </InArgument>
                            </ueab:WriteCellX.Value>
                          </ueab:WriteCellX>
                          <ueab:WriteCellX DisplayName="Write Timestamp to Excel"
                            sap2010:WorkflowViewState.IdRef="WriteCellX_Timestamp">
                            <ueab:WriteCellX.Cell>
                              <InArgument x:TypeArguments="ue:IReadWriteCellRef">
                                <VisualBasicValue x:TypeArguments="ue:IReadWriteCellRef"
                                  ExpressionText="CurrentRow.ByField(&quot;Timestamp&quot;)"
                                  sap2010:WorkflowViewState.IdRef="VBV_TS_Cell" />
                              </InArgument>
                            </ueab:WriteCellX.Cell>
                            <ueab:WriteCellX.Value>
                              <InArgument x:TypeArguments="x:Object">
                                <VisualBasicValue x:TypeArguments="x:Object"
                                  ExpressionText="DateTime.Now.ToString(&quot;dd/MM/yyyy HH:mm:ss&quot;)"
                                  sap2010:WorkflowViewState.IdRef="VBV_TS_Val" />
                              </InArgument>
                            </ueab:WriteCellX.Value>
                          </ueab:WriteCellX>
                          <Assign DisplayName="Set rowFound = True"
                            sap2010:WorkflowViewState.IdRef="Assign_RowFound">
                            <Assign.To>
                              <OutArgument x:TypeArguments="x:Boolean">[rowFound]</OutArgument>
                            </Assign.To>
                            <Assign.Value>
                              <InArgument x:TypeArguments="x:Boolean">[True]</InArgument>
                            </Assign.Value>
                          </Assign>
                          <ui:LogMessage DisplayName="Log: Updated Excel successfully"
                            sap2010:WorkflowViewState.IdRef="Log_UDB_Updated"
                            Level="Info"
                            Message="[&quot;Updated Excel for &quot; &amp; studentID &amp; &quot; - Status: &quot; &amp; parentDecision]" />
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
    <If DisplayName="If studentID was not found in Excel"
      sap2010:WorkflowViewState.IdRef="If_UDB_NotFound"
      Condition="[Not rowFound]">
      <If.Then>
        <Sequence sap2010:WorkflowViewState.IdRef="Seq_UDB_NotFound">
          <ui:LogMessage DisplayName="Log: StudentID not found warning"
            sap2010:WorkflowViewState.IdRef="Log_UDB_NotFound"
            Level="Warn"
            Message="[&quot;WARNING: StudentID &quot; &amp; studentID &amp; &quot; not found in Excel.&quot;]" />
        </Sequence>
      </If.Then>
    </If>
  </Sequence>
</Activity>
'@

$newContent = $header + $body
[System.IO.File]::WriteAllText($file, $newContent, [System.Text.UTF8Encoding]::new($false))
Write-Output "UpdateDatabase.xaml rebuilt with WriteCellX activities. Length: $($newContent.Length) chars"
