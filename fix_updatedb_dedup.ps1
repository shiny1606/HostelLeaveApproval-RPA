
$file = "D:\uipath\HostelLeaveApproval\workflows\UpdateDatabase.xaml"
[xml]$xml = Get-Content $file -Raw -Encoding UTF8

# Remove UiPath event Variables
$badVars = @("UiPathEventConnector","UiPathEvent","UiPathEventObjectType",
             "UiPathEventObjectId","UiPathAdditionalEventData",
             "currentRow","CurrentIndex","Excel","studentName","parentEmail",
             "leaveFrom","leaveTo","reason","destination","isVerified")
$vars = $xml.SelectNodes("//*[local-name()='Variables']/*[local-name()='Variable']")
$cnt = 0
foreach ($v in $vars) {
    if ($badVars -contains $v.GetAttribute("Name")) {
        $v.ParentNode.RemoveChild($v) | Out-Null; $cnt++
    }
}
Write-Host "Removed $cnt leftover Variables"

# Fix duplicate WriteCellX.Cell and WriteCellX.Value by keeping only first occurrence
$allWC = $xml.SelectNodes("//*[local-name()='WriteCellX']")
foreach ($wc in $allWC) {
    $dn = $wc.GetAttribute("DisplayName")

    # Get all WriteCellX.Cell children
    $cellChildren = @($wc.ChildNodes | Where-Object { $_.LocalName -eq "WriteCellX.Cell" })
    if ($cellChildren.Count -gt 1) {
        # Keep only the LAST one (the one we added with ByField), remove the others
        for ($i = 0; $i -lt ($cellChildren.Count - 1); $i++) {
            $wc.RemoveChild($cellChildren[$i]) | Out-Null
        }
        Write-Host "Fixed duplicate Cell on '$dn' (kept $($cellChildren.Count - 1 + 1 - ($cellChildren.Count - 1)))"
    }

    # Get all WriteCellX.Value children
    $valChildren = @($wc.ChildNodes | Where-Object { $_.LocalName -eq "WriteCellX.Value" })
    if ($valChildren.Count -gt 1) {
        for ($i = 0; $i -lt ($valChildren.Count - 1); $i++) {
            $wc.RemoveChild($valChildren[$i]) | Out-Null
        }
        Write-Host "Fixed duplicate Value on '$dn'"
    }

    Write-Host "WriteCellX '$dn': Cell=$($cellChildren.Count -gt 0), Value=$($valChildren.Count -gt 0)"
}

$xml.Save($file)
Write-Host "DONE - UpdateDatabase.xaml deduped and saved."
