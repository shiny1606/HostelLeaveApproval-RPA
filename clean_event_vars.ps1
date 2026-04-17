
# Clean UiPath event Variables from Main.xaml AND UpdateDatabase.xaml
$files = @(
    "D:\uipath\HostelLeaveApproval\Main.xaml",
    "D:\uipath\HostelLeaveApproval\workflows\UpdateDatabase.xaml"
)

$badVarNames = @(
    "UiPathEventConnector","UiPathEvent","UiPathEventObjectType",
    "UiPathEventObjectId","UiPathAdditionalEventData"
)

foreach ($file in $files) {
    [xml]$xml = Get-Content $file -Raw -Encoding UTF8
    $vars = $xml.SelectNodes("//*[local-name()='Variables']/*[local-name()='Variable']")
    $cnt = 0
    foreach ($v in $vars) {
        if ($badVarNames -contains $v.GetAttribute("Name")) {
            $v.ParentNode.RemoveChild($v) | Out-Null
            $cnt++
        }
    }
    $xml.Save($file)
    Write-Host "$([System.IO.Path]::GetFileName($file)) - Removed $cnt UiPath event Variable(s)"
}

# Also clean UpdateDatabase.xaml unused extra vars (currentRow, CurrentIndex, Excel, etc.)
$dbFile = "D:\uipath\HostelLeaveApproval\workflows\UpdateDatabase.xaml"
[xml]$xml2 = Get-Content $dbFile -Raw -Encoding UTF8
$extraVars = @("currentRow","CurrentIndex","Excel","studentName","parentEmail","leaveFrom","leaveTo","reason","destination","isVerified")
$vars2 = $xml2.SelectNodes("//*[local-name()='Variables']/*[local-name()='Variable']")
$cnt2 = 0
foreach ($v in $vars2) {
    if ($extraVars -contains $v.GetAttribute("Name")) {
        $v.ParentNode.RemoveChild($v) | Out-Null
        $cnt2++
    }
}
$xml2.Save($dbFile)
Write-Host "UpdateDatabase.xaml - Removed $cnt2 extra Variable(s)"

Write-Host "All variable cleanup done."
