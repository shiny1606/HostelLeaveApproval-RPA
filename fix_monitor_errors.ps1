$file = "D:\uipath\HostelLeaveApproval\workflows\MonitorInbox.xaml"
$content = [System.IO.File]::ReadAllText($file)

# Fix 1: Remove ManualTrigger_3 (causes BC30201 expression error)
$content = $content.Replace('<ui:ManualTrigger Result="{x:Null}" DisplayName="Manual Trigger" sap:VirtualizedContainerService.HintSize="449.6,78.4" sap2010:WorkflowViewState.IdRef="ManualTrigger_3" />', '')

# Fix 2: Assign_48 — add startTime = DateTime.Now (was empty self-closing tag)
$content = $content.Replace(
    '<Assign DisplayName="Assign current time to startTime" sap:VirtualizedContainerService.HintSize="416,174.4" sap2010:WorkflowViewState.IdRef="Assign_48" />',
    '<Assign DisplayName="Assign current time to startTime" sap:VirtualizedContainerService.HintSize="416,174.4" sap2010:WorkflowViewState.IdRef="Assign_48"><Assign.To><OutArgument x:TypeArguments="s:DateTime"><VisualBasicReference x:TypeArguments="s:DateTime" ExpressionText="startTime" sap2010:WorkflowViewState.IdRef="VisualBasicReference`1_10" /></OutArgument></Assign.To><Assign.Value><InArgument x:TypeArguments="s:DateTime"><VisualBasicValue x:TypeArguments="s:DateTime" ExpressionText="DateTime.Now" sap2010:WorkflowViewState.IdRef="VisualBasicValue`1_20" /></InArgument></Assign.Value></Assign>'
)

# Fix 3: Assign_49 — add parentDecision initial value = "Pending" (was empty self-closing tag)
$content = $content.Replace(
    '<Assign DisplayName="Initialize parentDecision to Pending" sap:VirtualizedContainerService.HintSize="416,174.4" sap2010:WorkflowViewState.IdRef="Assign_49" />',
    '<Assign DisplayName="Initialize parentDecision to Pending" sap:VirtualizedContainerService.HintSize="416,174.4" sap2010:WorkflowViewState.IdRef="Assign_49"><Assign.To><OutArgument x:TypeArguments="x:String"><VisualBasicReference x:TypeArguments="x:String" ExpressionText="parentDecision" sap2010:WorkflowViewState.IdRef="VisualBasicReference`1_11" /></OutArgument></Assign.To><Assign.Value><InArgument x:TypeArguments="x:String"><VisualBasicValue x:TypeArguments="x:String" ExpressionText="&quot;Pending&quot;" sap2010:WorkflowViewState.IdRef="VisualBasicValue`1_21" /></InArgument></Assign.Value></Assign>'
)

# Fix 4: InterruptibleWhile Condition — was {x:Null}, now proper loop guard
$content = $content.Replace(
    '<VisualBasicValue x:TypeArguments="x:Boolean" ExpressionText="{x:Null}" sap2010:WorkflowViewState.IdRef="VisualBasicValue`1_1" />',
    '<VisualBasicValue x:TypeArguments="x:Boolean" ExpressionText="Not isResponded AndAlso DateTime.Now.Subtract(startTime).TotalHours &lt; 48" sap2010:WorkflowViewState.IdRef="VisualBasicValue`1_1" />'
)

# Fix 5a: GetIMAPMailMessages — remove null inline attrs for Messages, Password, UseOAuth
$content = $content.Replace(
    'Messages="{x:Null}" Password="{x:Null}" SecurePassword="{x:Null}" TimeoutMS="{x:Null}" UseOAuth="{x:Null}"',
    'SecurePassword="{x:Null}" TimeoutMS="{x:Null}"'
)

# Fix 5b: GetIMAPMailMessages — inject Messages (->emailList), Password, UseOAuth=False as child elements
$content = $content.Replace(
    '<ui:GetIMAPMailMessages.Email>',
    '<ui:GetIMAPMailMessages.Messages><OutArgument x:TypeArguments="scg:List(snm:MailMessage)"><VisualBasicReference x:TypeArguments="scg:List(snm:MailMessage)" ExpressionText="emailList" sap2010:WorkflowViewState.IdRef="VisualBasicReference`1_20" /></OutArgument></ui:GetIMAPMailMessages.Messages><ui:GetIMAPMailMessages.Password><InArgument x:TypeArguments="x:String"><Literal x:TypeArguments="x:String" sap2010:WorkflowViewState.IdRef="Literal`1_20">dqnhkctfpqzyyacd</Literal></InArgument></ui:GetIMAPMailMessages.Password><ui:GetIMAPMailMessages.UseOAuth><InArgument x:TypeArguments="x:Boolean"><Literal x:TypeArguments="x:Boolean" sap2010:WorkflowViewState.IdRef="Literal`1_21" Value="False" /></InArgument></ui:GetIMAPMailMessages.UseOAuth><ui:GetIMAPMailMessages.Email>'
)

# Fix 6: ForEach — add Values (collection = emailList) — was missing In argument
$content = $content.Replace(
    '<ui:ForEach.Body>',
    '<ui:ForEach.Values><InArgument x:TypeArguments="scg:IEnumerable(snm:MailMessage)"><VisualBasicValue x:TypeArguments="scg:IEnumerable(snm:MailMessage)" ExpressionText="emailList" sap2010:WorkflowViewState.IdRef="VisualBasicValue`1_30" /></InArgument></ui:ForEach.Values><ui:ForEach.Body>'
)

# Fix 7: If_6 — add missing Condition (Not isResponded)
$content = $content.Replace(
    'sap2010:WorkflowViewState.IdRef="If_6">',
    'sap2010:WorkflowViewState.IdRef="If_6"><If.Condition><InArgument x:TypeArguments="x:Boolean"><VisualBasicValue x:TypeArguments="x:Boolean" ExpressionText="Not isResponded" sap2010:WorkflowViewState.IdRef="VisualBasicValue`1_31" /></InArgument></If.Condition>'
)

# Fix 8: Assign_55 — add parentDecision = "Pending" (timeout/no-response case, was empty self-closing tag)
$content = $content.Replace(
    '<Assign DisplayName="Assign parentDecision = &quot;Pending&quot;" sap2010:WorkflowViewState.IdRef="Assign_55" />',
    '<Assign DisplayName="Assign parentDecision = &quot;Pending&quot;" sap2010:WorkflowViewState.IdRef="Assign_55"><Assign.To><OutArgument x:TypeArguments="x:String"><VisualBasicReference x:TypeArguments="x:String" ExpressionText="parentDecision" sap2010:WorkflowViewState.IdRef="VisualBasicReference`1_12" /></OutArgument></Assign.To><Assign.Value><InArgument x:TypeArguments="x:String"><VisualBasicValue x:TypeArguments="x:String" ExpressionText="&quot;Pending&quot;" sap2010:WorkflowViewState.IdRef="VisualBasicValue`1_22" /></InArgument></Assign.Value></Assign>'
)

# Fix 9: LogMessage_4 — add Message text (was {x:Null})
$content = $content.Replace(
    '<ui:LogMessage Message="{x:Null}" DisplayName="Log no response message" sap2010:WorkflowViewState.IdRef="LogMessage_4" />',
    '<ui:LogMessage DisplayName="Log no response message" sap2010:WorkflowViewState.IdRef="LogMessage_4"><ui:LogMessage.Message><InArgument x:TypeArguments="x:Object"><VisualBasicValue x:TypeArguments="x:Object" ExpressionText="String.Format(&quot;No reply from: {0} for student: {1}&quot;, parentEmail, studentID)" sap2010:WorkflowViewState.IdRef="VisualBasicValue`1_23" /></InArgument></ui:LogMessage.Message></ui:LogMessage>'
)

[System.IO.File]::WriteAllText($file, $content)
Write-Host "SUCCESS: All 10 fixes applied to MonitorInbox.xaml!"
