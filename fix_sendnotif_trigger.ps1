$fp = 'D:\uipath\HostelLeaveApproval\workflows\SendNotifications.xaml'
$c  = [System.IO.File]::ReadAllText($fp)

# 1. Remove 5 UiPath* x:Property lines from x:Members
foreach ($name in @('UiPathEventConnector','UiPathEvent','UiPathEventObjectType','UiPathEventObjectId','UiPathAdditionalEventData')) {
    $pat = "    <x:Property Name=""$name"" Type=""InArgument(x:String)"" />"
    if ($c.Contains($pat)) {
        $c = $c.Replace($pat + "`r`n", '')
        $c = $c.Replace($pat + "`n", '')
        Write-Host "Removed x:Property: $name"
    }
}

# 2. Remove 5 this:SendNotifications.UiPath* default-value blocks
foreach ($name in @('UiPathEventConnector','UiPathEvent','UiPathEventObjectType','UiPathEventObjectId','UiPathAdditionalEventData')) {
    $open  = "<this:SendNotifications.$name>"
    $close = "</this:SendNotifications.$name>"
    $s = $c.IndexOf($open)
    if ($s -ge 0) {
        $e = $c.IndexOf($close, $s) + $close.Length
        if ($e -lt $c.Length -and $c[$e] -eq "`r") { $e++ }
        if ($e -lt $c.Length -and $c[$e] -eq "`n") { $e++ }
        $c = $c.Substring(0, $s) + $c.Substring($e)
        Write-Host "Removed this:SendNotifications block: $name"
    }
}

# 3. Remove 5 Variable declarations from Sequence.Variables
foreach ($name in @('UiPathEventConnector','UiPathEvent','UiPathEventObjectType','UiPathEventObjectId','UiPathAdditionalEventData')) {
    $pat = "<Variable x:TypeArguments=""x:String"" Name=""$name"" />"
    $s = $c.IndexOf($pat)
    if ($s -ge 0) {
        $e = $s + $pat.Length
        if ($e -lt $c.Length -and $c[$e] -eq "`r") { $e++ }
        if ($e -lt $c.Length -and $c[$e] -eq "`n") { $e++ }
        $c = $c.Substring(0, $s) + $c.Substring($e)
        Write-Host "Removed Variable: $name"
    }
}

# 4. Remove ManualTrigger activity line
$mtTag = '<ui:ManualTrigger '
$mtPos = $c.IndexOf($mtTag)
if ($mtPos -ge 0) {
    $lineStart = $c.LastIndexOf("`n", $mtPos) + 1
    $selfClosePos = $c.IndexOf('/>', $mtPos) + 2
    if ($selfClosePos -lt $c.Length -and $c[$selfClosePos] -eq "`r") { $selfClosePos++ }
    if ($selfClosePos -lt $c.Length -and $c[$selfClosePos] -eq "`n") { $selfClosePos++ }
    $c = $c.Substring(0, $lineStart) + $c.Substring($selfClosePos)
    Write-Host 'Removed ManualTrigger activity'
} else {
    Write-Host 'ManualTrigger not found - already clean'
}

# 5. Remove Sequence.Variables block if now empty
foreach ($empty in @("<Sequence.Variables>`r`n      </Sequence.Variables>", "<Sequence.Variables>`r`n    </Sequence.Variables>", "<Sequence.Variables>`n    </Sequence.Variables>", "<Sequence.Variables>`n      </Sequence.Variables>")) {
    if ($c.Contains($empty)) {
        $c = $c.Replace($empty, '')
        Write-Host 'Removed empty Sequence.Variables block'
    }
}

[System.IO.File]::WriteAllText($fp, $c)
Write-Host 'DONE: SendNotifications.xaml cleaned - no triggers, no UiPath variables'
