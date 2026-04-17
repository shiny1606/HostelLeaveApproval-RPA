
$file = "D:\uipath\HostelLeaveApproval\workflows\UpdateDatabase.xaml"
[xml]$xml = Get-Content $file -Raw -Encoding UTF8

$ns = New-Object System.Xml.XmlNamespaceManager($xml.NameTable)
$ns.AddNamespace("ui",   "http://schemas.uipath.com/workflow/activities")

# 1. Remove UiPath event x:Members properties
$props = $xml.SelectNodes("//*[local-name()='Members']/*[local-name()='Property']")
$cnt = 0
foreach ($p in $props) {
    if ($p.GetAttribute("Name") -match "^UiPath") { $p.ParentNode.RemoveChild($p) | Out-Null; $cnt++ }
}
Write-Host "Removed $cnt UiPath x:Members"

# 2. Remove UiPath event default-value child elements of root
$toRemove = @()
foreach ($node in $xml.DocumentElement.ChildNodes) {
    if ($node.LocalName -match "UpdateDatabase\.UiPath") { $toRemove += $node }
}
foreach ($n in $toRemove) { $xml.DocumentElement.RemoveChild($n) | Out-Null }
Write-Host "Removed $($toRemove.Count) UiPath root elements"

# 3. Remove unneeded Variables
$badVars = @("UiPathEventConnector","UiPathEvent","UiPathEventObjectType","UiPathEventObjectId",
             "UiPathAdditionalEventData","currentRow","CurrentIndex","Excel",
             "studentName","parentEmail","leaveFrom","leaveTo","reason","destination","isVerified")
$vars = $xml.SelectNodes("//*[local-name()='Variables']/*[local-name()='Variable']")
$cnt2 = 0
foreach ($v in $vars) {
    if ($badVars -contains $v.GetAttribute("Name")) { $v.ParentNode.RemoveChild($v) | Out-Null; $cnt2++ }
}
Write-Host "Removed $cnt2 leftover Variables"

# 4. Remove ManualTrigger
$trigs = $xml.SelectNodes("//ui:ManualTrigger", $ns)
foreach ($t in $trigs) { $t.ParentNode.RemoveChild($t) | Out-Null }
Write-Host "Removed $($trigs.Count) ManualTrigger(s)"

# 5. Find both WriteCellX nodes by DisplayName
$allWC = $xml.SelectNodes("//*[local-name()='WriteCellX']")
Write-Host "Found $($allWC.Count) WriteCellX activities"

$statusWC = $null
$tsWC     = $null
foreach ($wc in $allWC) {
    $dn = $wc.GetAttribute("DisplayName")
    Write-Host "  - '$dn'"
    if ($dn -match "Status")    { $statusWC = $wc }
    if ($dn -match "Timestamp") { $tsWC     = $wc }
}

$ueabNs = "clr-namespace:UiPath.Excel.Activities.Business;assembly=UiPath.Excel.Activities"
$xNs    = "http://schemas.microsoft.com/winfx/2006/xaml"

function Add-CellElement($wcNode, [xml]$doc, $fieldName) {
    $wcNode.RemoveAttribute("Cell")
    $cellElem = $doc.CreateElement("ueab", "WriteCellX.Cell", $ueabNs)
    $inArg    = $doc.CreateElement("InArgument")
    $inArg.SetAttribute("TypeArguments", $xNs, "ue:IReadWriteCellRef")
    $vbv      = $doc.CreateElement("VisualBasicValue")
    $vbv.SetAttribute("TypeArguments", $xNs, "ue:IReadWriteCellRef")
    $vbv.SetAttribute("ExpressionText", "CurrentRow.ByField(`"$fieldName`")")
    $inArg.AppendChild($vbv)      | Out-Null
    $cellElem.AppendChild($inArg) | Out-Null
    if ($wcNode.FirstChild) {
        $wcNode.InsertBefore($cellElem, $wcNode.FirstChild) | Out-Null
    } else {
        $wcNode.AppendChild($cellElem) | Out-Null
    }
}

function Add-ValueElement($wcNode, [xml]$doc, $expr) {
    $wcNode.RemoveAttribute("Value")
    $valElem = $doc.CreateElement("ueab", "WriteCellX.Value", $ueabNs)
    $inArg   = $doc.CreateElement("InArgument")
    $inArg.SetAttribute("TypeArguments", $xNs, "x:Object")
    $vbv     = $doc.CreateElement("VisualBasicValue")
    $vbv.SetAttribute("TypeArguments", $xNs, "x:Object")
    $vbv.SetAttribute("ExpressionText", $expr)
    $inArg.AppendChild($vbv)     | Out-Null
    $valElem.AppendChild($inArg) | Out-Null
    $wcNode.AppendChild($valElem) | Out-Null
}

if ($statusWC) {
    Add-CellElement -wcNode $statusWC -doc $xml -fieldName "Status"
    Write-Host "Fixed Status WriteCellX.Cell"
} else { Write-Host "WARNING: Status WriteCellX not found" }

if ($tsWC) {
    Add-CellElement -wcNode $tsWC -doc $xml -fieldName "Timestamp"
    Add-ValueElement -wcNode $tsWC -doc $xml -expr 'DateTime.Now.ToString("dd/MM/yyyy HH:mm:ss")'
    Write-Host "Fixed Timestamp WriteCellX.Cell + Value"
} else { Write-Host "WARNING: Timestamp WriteCellX not found" }

$xml.Save($file)
Write-Host "DONE - UpdateDatabase.xaml saved cleanly."
