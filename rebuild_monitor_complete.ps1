$fp = 'D:\uipath\HostelLeaveApproval\workflows\MonitorInbox.xaml'
$xaml = @'
<Activity mc:Ignorable="sap sap2010" x:Class="MonitorInbox" xmlns="http://schemas.microsoft.com/netfx/2009/xaml/activities" xmlns:mc="http://schemas.openxmlformats.org/markup-compatibility/2006" xmlns:s="clr-namespace:System;assembly=System.Private.CoreLib" xmlns:sap="http://schemas.microsoft.com/netfx/2009/xaml/activities/presentation" xmlns:sap2010="http://schemas.microsoft.com/netfx/2010/xaml/activities/presentation" xmlns:scg="clr-namespace:System.Collections.Generic;assembly=System.Private.CoreLib" xmlns:sco="clr-namespace:System.Collections.ObjectModel;assembly=System.Private.CoreLib" xmlns:sd="clr-namespace:System.Data;assembly=System.Data.Common" xmlns:snm="clr-namespace:System.Net.Mail;assembly=System.Net.Mail" xmlns:this="clr-namespace:" xmlns:ui="http://schemas.uipath.com/workflow/activities" xmlns:umae="clr-namespace:UiPath.Mail.Activities.Enums;assembly=UiPath.Mail.Activities" xmlns:usau="clr-namespace:UiPath.Shared.Activities.Utils;assembly=UiPath.Mail.Activities" xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml">
  <x:Members>
    <x:Property Name="UiPathEventConnector" Type="InArgument(x:String)" />
    <x:Property Name="UiPathEvent" Type="InArgument(x:String)" />
    <x:Property Name="UiPathEventObjectType" Type="InArgument(x:String)" />
    <x:Property Name="UiPathEventObjectId" Type="InArgument(x:String)" />
    <x:Property Name="UiPathAdditionalEventData" Type="InArgument(x:String)" />
    <x:Property Name="studentID" Type="InArgument(x:String)" />
    <x:Property Name="parentEmail" Type="InArgument(x:String)" />
    <x:Property Name="parentDecision" Type="OutArgument(x:String)" />
  </x:Members>
  <this:MonitorInbox.UiPathEventConnector>
    <InArgument x:TypeArguments="x:String" />
  </this:MonitorInbox.UiPathEventConnector>
  <this:MonitorInbox.UiPathEvent>
    <InArgument x:TypeArguments="x:String" />
  </this:MonitorInbox.UiPathEvent>
  <this:MonitorInbox.UiPathEventObjectType>
    <InArgument x:TypeArguments="x:String" />
  </this:MonitorInbox.UiPathEventObjectType>
  <this:MonitorInbox.UiPathEventObjectId>
    <InArgument x:TypeArguments="x:String" />
  </this:MonitorInbox.UiPathEventObjectId>
  <this:MonitorInbox.UiPathAdditionalEventData>
    <InArgument x:TypeArguments="x:String" />
  </this:MonitorInbox.UiPathAdditionalEventData>
  <this:MonitorInbox.studentID>
    <InArgument x:TypeArguments="x:String" />
  </this:MonitorInbox.studentID>
  <this:MonitorInbox.parentEmail>
    <InArgument x:TypeArguments="x:String" />
  </this:MonitorInbox.parentEmail>
  <this:MonitorInbox.parentDecision>
    <OutArgument x:TypeArguments="x:String" />
  </this:MonitorInbox.parentDecision>
  <VisualBasic.Settings>
    <x:Null />
  </VisualBasic.Settings>
  <sap2010:WorkflowViewState.IdRef>MonitorInbox_1</sap2010:WorkflowViewState.IdRef>
  <TextExpression.NamespacesForImplementation>
    <sco:Collection x:TypeArguments="x:String">
      <x:String>System.Activities</x:String>
      <x:String>System.Activities.Statements</x:String>
      <x:String>System.Activities.Expressions</x:String>
      <x:String>Microsoft.VisualBasic</x:String>
      <x:String>Microsoft.VisualBasic.Activities</x:String>
      <x:String>System</x:String>
      <x:String>System.Collections</x:String>
      <x:String>System.Collections.Generic</x:String>
      <x:String>System.Collections.ObjectModel</x:String>
      <x:String>System.Data</x:String>
      <x:String>System.IO</x:String>
      <x:String>System.Linq</x:String>
      <x:String>System.Net.Mail</x:String>
      <x:String>System.Text</x:String>
      <x:String>UiPath.Core</x:String>
      <x:String>UiPath.Core.Activities</x:String>
      <x:String>UiPath.Mail</x:String>
      <x:String>UiPath.Mail.Activities</x:String>
      <x:String>UiPath.Mail.IMAP.Activities</x:String>
      <x:String>UiPath.Mail.Activities.Enums</x:String>
      <x:String>UiPath.Shared.Activities</x:String>
      <x:String>UiPath.Shared.Activities.Utils</x:String>
      <x:String>GlobalVariablesNamespace</x:String>
      <x:String>GlobalConstantsNamespace</x:String>
    </sco:Collection>
  </TextExpression.NamespacesForImplementation>
  <TextExpression.ReferencesForImplementation>
    <sco:Collection x:TypeArguments="AssemblyReference">
      <AssemblyReference>Microsoft.VisualBasic</AssemblyReference>
      <AssemblyReference>mscorlib</AssemblyReference>
      <AssemblyReference>System</AssemblyReference>
      <AssemblyReference>System.Activities</AssemblyReference>
      <AssemblyReference>System.Core</AssemblyReference>
      <AssemblyReference>System.Data</AssemblyReference>
      <AssemblyReference>System.Data.Common</AssemblyReference>
      <AssemblyReference>System.Linq</AssemblyReference>
      <AssemblyReference>System.Net.Mail</AssemblyReference>
      <AssemblyReference>System.ObjectModel</AssemblyReference>
      <AssemblyReference>System.Private.CoreLib</AssemblyReference>
      <AssemblyReference>System.Xml</AssemblyReference>
      <AssemblyReference>System.Xml.Linq</AssemblyReference>
      <AssemblyReference>UiPath.System.Activities</AssemblyReference>
      <AssemblyReference>UiPath.Studio.Constants</AssemblyReference>
      <AssemblyReference>UiPath.Mail</AssemblyReference>
      <AssemblyReference>UiPath.Mail.Activities</AssemblyReference>
      <AssemblyReference>UiPath.Mail.Activities.Design</AssemblyReference>
    </sco:Collection>
  </TextExpression.ReferencesForImplementation>
  <Sequence sap:VirtualizedContainerService.HintSize="449.6,853.6" sap2010:WorkflowViewState.IdRef="Sequence_133">
    <Sequence.Variables>
      <Variable x:TypeArguments="x:Boolean" Name="isResponded" />
      <Variable x:TypeArguments="s:DateTime" Name="startTime" />
      <Variable x:TypeArguments="scg:List(snm:MailMessage)" Name="emailList" />
      <Variable x:TypeArguments="x:String" Name="emailBody" />
      <Variable x:TypeArguments="x:Int32" Name="CurrentIndex" />
      <Variable x:TypeArguments="snm:MailMessage" Name="currentMail" />
    </Sequence.Variables>
    <Sequence DisplayName="Monitor Inbox - Detect Parent Decision" sap2010:WorkflowViewState.IdRef="Sequence_132">
      <Assign DisplayName="Record start time" sap2010:WorkflowViewState.IdRef="Assign_48">
        <Assign.To>
          <OutArgument x:TypeArguments="s:DateTime">
            <VisualBasicReference x:TypeArguments="s:DateTime" ExpressionText="startTime" sap2010:WorkflowViewState.IdRef="VisualBasicReference`1_10" />
          </OutArgument>
        </Assign.To>
        <Assign.Value>
          <InArgument x:TypeArguments="s:DateTime">
            <VisualBasicValue x:TypeArguments="s:DateTime" ExpressionText="DateTime.Now" sap2010:WorkflowViewState.IdRef="VisualBasicValue`1_10" />
          </InArgument>
        </Assign.Value>
      </Assign>
      <Assign DisplayName="Initialize parentDecision to Pending" sap2010:WorkflowViewState.IdRef="Assign_49">
        <Assign.To>
          <OutArgument x:TypeArguments="x:String">
            <VisualBasicReference x:TypeArguments="x:String" ExpressionText="parentDecision" sap2010:WorkflowViewState.IdRef="VisualBasicReference`1_11" />
          </OutArgument>
        </Assign.To>
        <Assign.Value>
          <InArgument x:TypeArguments="x:String">
            <VisualBasicValue x:TypeArguments="x:String" ExpressionText="&quot;Pending&quot;" sap2010:WorkflowViewState.IdRef="VisualBasicValue`1_11" />
          </InArgument>
        </Assign.Value>
      </Assign>
      <While DisplayName="Poll inbox until responded or 48h elapsed" sap2010:WorkflowViewState.IdRef="While_1">
        <While.Condition>
          <VisualBasicValue x:TypeArguments="x:Boolean" ExpressionText="Not isResponded AndAlso DateTime.Now.Subtract(startTime).TotalHours &lt; 48" sap2010:WorkflowViewState.IdRef="VisualBasicValue`1_1" />
        </While.Condition>
        <While.Body>
          <Sequence DisplayName="Check inbox cycle" sap2010:WorkflowViewState.IdRef="Sequence_129">
            <ui:GetIMAPMailMessages SecurePassword="{x:Null}" TimeoutMS="{x:Null}" ClientName="{x:Null}" ClientVersion="{x:Null}" DeleteMessages="{x:Null}" FilterExpression="{x:Null}" ConnectionMode="LegacyConfiguration" DisplayName="Get IMAP Mail Messages" EnableSSL="True" sap2010:WorkflowViewState.IdRef="GetIMAPMailMessages_1" OrderByDate="NewestFirst" SecureConnection="SslOnConnect" UseISConnection="False">
              <ui:GetIMAPMailMessages.ConnectionDetailsBackupSlot>
                <usau:BackupSlot x:TypeArguments="umae:ConnectionDetails" StoredValue="LegacyConfiguration">
                  <usau:BackupSlot.BackupValues>
                    <scg:Dictionary x:TypeArguments="umae:ConnectionDetails, scg:List(x:Object)" />
                  </usau:BackupSlot.BackupValues>
                </usau:BackupSlot>
              </ui:GetIMAPMailMessages.ConnectionDetailsBackupSlot>
              <ui:GetIMAPMailMessages.Messages>
                <OutArgument x:TypeArguments="scg:List(snm:MailMessage)">
                  <VisualBasicReference x:TypeArguments="scg:List(snm:MailMessage)" ExpressionText="emailList" sap2010:WorkflowViewState.IdRef="VisualBasicReference`1_20" />
                </OutArgument>
              </ui:GetIMAPMailMessages.Messages>
              <ui:GetIMAPMailMessages.Password>
                <InArgument x:TypeArguments="x:String">
                  <Literal x:TypeArguments="x:String" sap2010:WorkflowViewState.IdRef="Literal`1_20">dqnhkctfpqzyyacd</Literal>
                </InArgument>
              </ui:GetIMAPMailMessages.Password>
              <ui:GetIMAPMailMessages.UseOAuth>
                <InArgument x:TypeArguments="x:Boolean">
                  <Literal x:TypeArguments="x:Boolean" sap2010:WorkflowViewState.IdRef="Literal`1_21" Value="False" />
                </InArgument>
              </ui:GetIMAPMailMessages.UseOAuth>
              <ui:GetIMAPMailMessages.Email>
                <InArgument x:TypeArguments="x:String">
                  <Literal x:TypeArguments="x:String" sap2010:WorkflowViewState.IdRef="Literal`1_1">shiny3420@gmail.com</Literal>
                </InArgument>
              </ui:GetIMAPMailMessages.Email>
              <ui:GetIMAPMailMessages.MailFolder>
                <InArgument x:TypeArguments="x:String">
                  <Literal x:TypeArguments="x:String" sap2010:WorkflowViewState.IdRef="Literal`1_4">Inbox</Literal>
                </InArgument>
              </ui:GetIMAPMailMessages.MailFolder>
              <ui:GetIMAPMailMessages.Port>
                <InArgument x:TypeArguments="x:Int32">
                  <Literal x:TypeArguments="x:Int32" sap2010:WorkflowViewState.IdRef="Literal`1_3" Value="993" />
                </InArgument>
              </ui:GetIMAPMailMessages.Port>
              <ui:GetIMAPMailMessages.Server>
                <InArgument x:TypeArguments="x:String">
                  <Literal x:TypeArguments="x:String" sap2010:WorkflowViewState.IdRef="Literal`1_2">imap.gmail.com</Literal>
                </InArgument>
              </ui:GetIMAPMailMessages.Server>
              <ui:GetIMAPMailMessages.Top>
                <InArgument x:TypeArguments="x:Int32">
                  <Literal x:TypeArguments="x:Int32" sap2010:WorkflowViewState.IdRef="Literal`1_9" Value="50" />
                </InArgument>
              </ui:GetIMAPMailMessages.Top>
              <ui:GetIMAPMailMessages.OnlyUnreadMessages>
                <InArgument x:TypeArguments="x:Boolean">
                  <Literal x:TypeArguments="x:Boolean" sap2010:WorkflowViewState.IdRef="Literal`1_6" Value="True" />
                </InArgument>
              </ui:GetIMAPMailMessages.OnlyUnreadMessages>
              <ui:GetIMAPMailMessages.MarkAsRead>
                <InArgument x:TypeArguments="x:Boolean">
                  <Literal x:TypeArguments="x:Boolean" sap2010:WorkflowViewState.IdRef="Literal`1_7" Value="True" />
                </InArgument>
              </ui:GetIMAPMailMessages.MarkAsRead>
              <ui:GetIMAPMailMessages.FilterExpressionCharacterSet>
                <InArgument x:TypeArguments="x:String">
                  <Literal x:TypeArguments="x:String" sap2010:WorkflowViewState.IdRef="Literal`1_5">US-ASCII</Literal>
                </InArgument>
              </ui:GetIMAPMailMessages.FilterExpressionCharacterSet>
            </ui:GetIMAPMailMessages>
            <Assign DisplayName="Reset email loop index" sap2010:WorkflowViewState.IdRef="Assign_60">
              <Assign.To>
                <OutArgument x:TypeArguments="x:Int32">
                  <VisualBasicReference x:TypeArguments="x:Int32" ExpressionText="CurrentIndex" sap2010:WorkflowViewState.IdRef="VisualBasicReference`1_60" />
                </OutArgument>
              </Assign.To>
              <Assign.Value>
                <InArgument x:TypeArguments="x:Int32">
                  <Literal x:TypeArguments="x:Int32" sap2010:WorkflowViewState.IdRef="Literal`1_60" Value="0" />
                </InArgument>
              </Assign.Value>
            </Assign>
            <While DisplayName="Loop through fetched emails" sap2010:WorkflowViewState.IdRef="While_2">
              <While.Condition>
                <VisualBasicValue x:TypeArguments="x:Boolean" ExpressionText="CurrentIndex &lt; emailList.Count AndAlso Not isResponded" sap2010:WorkflowViewState.IdRef="VisualBasicValue`1_40" />
              </While.Condition>
              <While.Body>
                <Sequence DisplayName="Process one email" sap2010:WorkflowViewState.IdRef="Sequence_200">
                  <Assign DisplayName="Get email at CurrentIndex" sap2010:WorkflowViewState.IdRef="Assign_61">
                    <Assign.To>
                      <OutArgument x:TypeArguments="snm:MailMessage">
                        <VisualBasicReference x:TypeArguments="snm:MailMessage" ExpressionText="currentMail" sap2010:WorkflowViewState.IdRef="VisualBasicReference`1_61" />
                      </OutArgument>
                    </Assign.To>
                    <Assign.Value>
                      <InArgument x:TypeArguments="snm:MailMessage">
                        <VisualBasicValue x:TypeArguments="snm:MailMessage" ExpressionText="emailList(CurrentIndex)" sap2010:WorkflowViewState.IdRef="VisualBasicValue`1_61" />
                      </InArgument>
                    </Assign.Value>
                  </Assign>
                  <If DisplayName="Is email from parent for this student?" sap2010:WorkflowViewState.IdRef="If_5">
                    <If.Condition>
                      <InArgument x:TypeArguments="x:Boolean">
                        <VisualBasicValue x:TypeArguments="x:Boolean" ExpressionText="currentMail.Subject.Contains(studentID) AndAlso currentMail.From.Address.Contains(parentEmail)" sap2010:WorkflowViewState.IdRef="VisualBasicValue`1_2" />
                      </InArgument>
                    </If.Condition>
                    <If.Then>
                      <Sequence sap2010:WorkflowViewState.IdRef="Sequence_126">
                        <Assign DisplayName="Read email body" sap2010:WorkflowViewState.IdRef="Assign_50">
                          <Assign.To>
                            <OutArgument x:TypeArguments="x:String">
                              <VisualBasicReference x:TypeArguments="x:String" ExpressionText="emailBody" sap2010:WorkflowViewState.IdRef="VisualBasicReference`1_1" />
                            </OutArgument>
                          </Assign.To>
                          <Assign.Value>
                            <InArgument x:TypeArguments="x:String">
                              <VisualBasicValue x:TypeArguments="x:String" ExpressionText="currentMail.Body.ToUpper().Trim()" sap2010:WorkflowViewState.IdRef="VisualBasicValue`1_3" />
                            </InArgument>
                          </Assign.Value>
                        </Assign>
                        <If DisplayName="Did parent reply APPROVE?" sap2010:WorkflowViewState.IdRef="If_4">
                          <If.Condition>
                            <InArgument x:TypeArguments="x:Boolean">
                              <VisualBasicValue x:TypeArguments="x:Boolean" ExpressionText="emailBody.Contains(&quot;APPROVE&quot;)" sap2010:WorkflowViewState.IdRef="VisualBasicValue`1_4" />
                            </InArgument>
                          </If.Condition>
                          <If.Then>
                            <Sequence sap2010:WorkflowViewState.IdRef="Sequence_122">
                              <Assign DisplayName="Set parentDecision = Approved" sap2010:WorkflowViewState.IdRef="Assign_51">
                                <Assign.To>
                                  <OutArgument x:TypeArguments="x:String">
                                    <VisualBasicReference x:TypeArguments="x:String" ExpressionText="parentDecision" sap2010:WorkflowViewState.IdRef="VisualBasicReference`1_2" />
                                  </OutArgument>
                                </Assign.To>
                                <Assign.Value>
                                  <InArgument x:TypeArguments="x:String">
                                    <VisualBasicValue x:TypeArguments="x:String" ExpressionText="&quot;Approved&quot;" sap2010:WorkflowViewState.IdRef="VisualBasicValue`1_5" />
                                  </InArgument>
                                </Assign.Value>
                              </Assign>
                              <Assign DisplayName="Mark responded = True" sap2010:WorkflowViewState.IdRef="Assign_52">
                                <Assign.To>
                                  <OutArgument x:TypeArguments="x:Boolean">
                                    <VisualBasicReference x:TypeArguments="x:Boolean" ExpressionText="isResponded" sap2010:WorkflowViewState.IdRef="VisualBasicReference`1_3" />
                                  </OutArgument>
                                </Assign.To>
                                <Assign.Value>
                                  <InArgument x:TypeArguments="x:Boolean">
                                    <VisualBasicValue x:TypeArguments="x:Boolean" ExpressionText="True" sap2010:WorkflowViewState.IdRef="VisualBasicValue`1_6" />
                                  </InArgument>
                                </Assign.Value>
                              </Assign>
                            </Sequence>
                          </If.Then>
                          <If.Else>
                            <Sequence sap2010:WorkflowViewState.IdRef="Sequence_125">
                              <If DisplayName="Did parent reply REJECT?" sap2010:WorkflowViewState.IdRef="If_3">
                                <If.Condition>
                                  <InArgument x:TypeArguments="x:Boolean">
                                    <VisualBasicValue x:TypeArguments="x:Boolean" ExpressionText="emailBody.Contains(&quot;REJECT&quot;)" sap2010:WorkflowViewState.IdRef="VisualBasicValue`1_7" />
                                  </InArgument>
                                </If.Condition>
                                <If.Then>
                                  <Sequence sap2010:WorkflowViewState.IdRef="Sequence_123">
                                    <Assign DisplayName="Set parentDecision = Rejected" sap2010:WorkflowViewState.IdRef="Assign_53">
                                      <Assign.To>
                                        <OutArgument x:TypeArguments="x:String">
                                          <VisualBasicReference x:TypeArguments="x:String" ExpressionText="parentDecision" sap2010:WorkflowViewState.IdRef="VisualBasicReference`1_4" />
                                        </OutArgument>
                                      </Assign.To>
                                      <Assign.Value>
                                        <InArgument x:TypeArguments="x:String">
                                          <VisualBasicValue x:TypeArguments="x:String" ExpressionText="&quot;Rejected&quot;" sap2010:WorkflowViewState.IdRef="VisualBasicValue`1_8" />
                                        </InArgument>
                                      </Assign.Value>
                                    </Assign>
                                    <Assign DisplayName="Mark responded = True" sap2010:WorkflowViewState.IdRef="Assign_54">
                                      <Assign.To>
                                        <OutArgument x:TypeArguments="x:Boolean">
                                          <VisualBasicReference x:TypeArguments="x:Boolean" ExpressionText="isResponded" sap2010:WorkflowViewState.IdRef="VisualBasicReference`1_5" />
                                        </OutArgument>
                                      </Assign.To>
                                      <Assign.Value>
                                        <InArgument x:TypeArguments="x:Boolean">
                                          <VisualBasicValue x:TypeArguments="x:Boolean" ExpressionText="True" sap2010:WorkflowViewState.IdRef="VisualBasicValue`1_9" />
                                        </InArgument>
                                      </Assign.Value>
                                    </Assign>
                                  </Sequence>
                                </If.Then>
                                <If.Else>
                                  <Sequence sap2010:WorkflowViewState.IdRef="Sequence_124">
                                    <ui:LogMessage DisplayName="Log unclear reply" sap2010:WorkflowViewState.IdRef="LogMessage_3">
                                      <ui:LogMessage.Level>
                                        <InArgument x:TypeArguments="ui:LogLevel">
                                          <Literal x:TypeArguments="ui:LogLevel" sap2010:WorkflowViewState.IdRef="Literal`1_11" Value="Warn" />
                                        </InArgument>
                                      </ui:LogMessage.Level>
                                      <ui:LogMessage.Message>
                                        <InArgument x:TypeArguments="x:Object">
                                          <VisualBasicValue x:TypeArguments="x:Object" ExpressionText="String.Format(&quot;Unclear reply from: {0}&quot;, parentEmail)" sap2010:WorkflowViewState.IdRef="VisualBasicValue`1_10" />
                                        </InArgument>
                                      </ui:LogMessage.Message>
                                    </ui:LogMessage>
                                  </Sequence>
                                </If.Else>
                              </If>
                            </Sequence>
                          </If.Else>
                        </If>
                      </Sequence>
                    </If.Then>
                    <If.Else>
                      <Sequence sap2010:WorkflowViewState.IdRef="Sequence_127" />
                    </If.Else>
                  </If>
                  <Assign DisplayName="Move to next email" sap2010:WorkflowViewState.IdRef="Assign_62">
                    <Assign.To>
                      <OutArgument x:TypeArguments="x:Int32">
                        <VisualBasicReference x:TypeArguments="x:Int32" ExpressionText="CurrentIndex" sap2010:WorkflowViewState.IdRef="VisualBasicReference`1_62" />
                      </OutArgument>
                    </Assign.To>
                    <Assign.Value>
                      <InArgument x:TypeArguments="x:Int32">
                        <VisualBasicValue x:TypeArguments="x:Int32" ExpressionText="CurrentIndex + 1" sap2010:WorkflowViewState.IdRef="VisualBasicValue`1_62" />
                      </InArgument>
                    </Assign.Value>
                  </Assign>
                </Sequence>
              </While.Body>
            </While>
            <Delay DisplayName="Wait 5 seconds before next poll" sap2010:WorkflowViewState.IdRef="Delay_2">
              <InArgument x:TypeArguments="x:TimeSpan">
                <Literal x:TypeArguments="x:TimeSpan" sap2010:WorkflowViewState.IdRef="Literal`1_30" Value="00:00:05" />
              </InArgument>
            </Delay>
          </Sequence>
        </While.Body>
      </While>
      <If DisplayName="No response after 48 hours?" sap2010:WorkflowViewState.IdRef="If_6">
        <If.Condition>
          <InArgument x:TypeArguments="x:Boolean">
            <VisualBasicValue x:TypeArguments="x:Boolean" ExpressionText="Not isResponded" sap2010:WorkflowViewState.IdRef="VisualBasicValue`1_31" />
          </InArgument>
        </If.Condition>
        <If.Then>
          <Sequence DisplayName="Log timeout" sap2010:WorkflowViewState.IdRef="Sequence_130">
            <ui:LogMessage DisplayName="Log no response" sap2010:WorkflowViewState.IdRef="LogMessage_4">
              <ui:LogMessage.Message>
                <InArgument x:TypeArguments="x:Object">
                  <VisualBasicValue x:TypeArguments="x:Object" ExpressionText="String.Format(&quot;No reply from: {0} for student: {1}&quot;, parentEmail, studentID)" sap2010:WorkflowViewState.IdRef="VisualBasicValue`1_23" />
                </InArgument>
              </ui:LogMessage.Message>
            </ui:LogMessage>
          </Sequence>
        </If.Then>
        <If.Else>
          <Sequence sap2010:WorkflowViewState.IdRef="Sequence_131" />
        </If.Else>
      </If>
    </Sequence>
  </Sequence>
</Activity>
'@

[System.IO.File]::WriteAllText($fp, $xaml.TrimStart())
Write-Host "SUCCESS: Complete MonitorInbox.xaml written!"
