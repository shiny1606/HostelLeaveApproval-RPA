
$file = "D:\uipath\HostelLeaveApproval\workflows\UpdateDatabase.xaml"
$xml = [xml](Get-Content $file -Raw -Encoding UTF8)
$ns = New-Object System.Xml.XmlNamespaceManager($xml.NameTable)
$ns.AddNamespace("ui", "http://schemas.uipath.com/workflow/activities")

# Remove ManualTrigger
$triggers = $xml.SelectNodes("//ui:ManualTrigger", $ns)
foreach ($t in $triggers) { $t.ParentNode.RemoveChild($t) | Out-Null }
Write-Host "Removed $($triggers.Count) ManualTrigger(s)"

# Remove UiPath event x:Members arguments
$members = $xml.SelectNodes("//*[local-name()='Members']/*[local-name()='Property']")
$removed = 0
foreach ($m in $members) {
    $name = $m.GetAttribute("Name")
    if ($name -match "^UiPath") {
        $m.ParentNode.RemoveChild($m) | Out-Null
        $removed++
    }
}
Write-Host "Removed $removed UiPath event x:Members"

# Remove UiPath event Variables
$vars = $xml.SelectNodes("//*[local-name()='Variables']/*[local-name()='Variable']")
$removedVars = 0
foreach ($v in $vars) {
    $name = $v.GetAttribute("Name")
    if ($name -match "^UiPath") {
        $v.ParentNode.RemoveChild($v) | Out-Null
        $removedVars++
    }
}
Write-Host "Removed $removedVars UiPath event Variable(s)"

$xml.Save($file)
Write-Host "Saved: $file"
