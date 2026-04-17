$fp = 'D:\uipath\HostelLeaveApproval\workflows\SendNotifications.xaml'
$c  = [System.IO.File]::ReadAllText($fp)

$names = @('UiPathEventConnector','UiPathEvent','UiPathEventObjectType','UiPathEventObjectId','UiPathAdditionalEventData')

foreach ($name in $names) {

    # --- A: x:Property line (anywhere, any indent) ---
    $pat = "<x:Property Name=""$name"" Type=""InArgument(x:String)"" />"
    $idx = $c.IndexOf($pat)
    if ($idx -ge 0) {
        # eat the whole line (from start of line to after newline)
        $ls = $c.LastIndexOf("`n", $idx)
        if ($ls -lt 0) { $ls = 0 } else { $ls += 1 }
        $le = $c.IndexOf("`n", $idx)
        if ($le -lt 0) { $le = $c.Length } else { $le += 1 }
        $c = $c.Substring(0, $ls) + $c.Substring($le)
        Write-Host "A removed: $name"
    } else { Write-Host "A not found: $name" }

    # --- B: this:SendNotifications.<name> block (multi-line) ---
    $open  = "<this:SendNotifications.$name>"
    $close = "</this:SendNotifications.$name>"
    $s = $c.IndexOf($open)
    if ($s -ge 0) {
        # go back to start of that line
        $ls = $c.LastIndexOf("`n", $s)
        if ($ls -lt 0) { $ls = 0 } else { $ls += 1 }
        $e = $c.IndexOf($close, $s) + $close.Length
        if ($e -lt $c.Length -and $c[$e] -eq "`r") { $e++ }
        if ($e -lt $c.Length -and $c[$e] -eq "`n") { $e++ }
        $c = $c.Substring(0, $ls) + $c.Substring($e)
        Write-Host "B removed: $name"
    } else { Write-Host "B not found: $name" }

    # --- C: Variable declaration (anywhere, any indent) ---
    $vpat = "<Variable x:TypeArguments=""x:String"" Name=""$name"" />"
    $idx2 = $c.IndexOf($vpat)
    if ($idx2 -ge 0) {
        $ls2 = $c.LastIndexOf("`n", $idx2)
        if ($ls2 -lt 0) { $ls2 = 0 } else { $ls2 += 1 }
        $le2 = $c.IndexOf("`n", $idx2)
        if ($le2 -lt 0) { $le2 = $c.Length } else { $le2 += 1 }
        $c = $c.Substring(0, $ls2) + $c.Substring($le2)
        Write-Host "C removed: $name"
    } else { Write-Host "C not found: $name" }
}

# --- D: ManualTrigger (self-closing, any indent) ---
$mtIdx = $c.IndexOf('<ui:ManualTrigger ')
if ($mtIdx -ge 0) {
    $ls = $c.LastIndexOf("`n", $mtIdx)
    if ($ls -lt 0) { $ls = 0 } else { $ls += 1 }
    $sc = $c.IndexOf('/>', $mtIdx) + 2
    if ($sc -lt $c.Length -and $c[$sc] -eq "`r") { $sc++ }
    if ($sc -lt $c.Length -and $c[$sc] -eq "`n") { $sc++ }
    $c = $c.Substring(0, $ls) + $c.Substring($sc)
    Write-Host "D removed: ManualTrigger"
} else { Write-Host "D: ManualTrigger already gone" }

# --- E: collapse empty Sequence.Variables block ---
$openVars  = '<Sequence.Variables>'
$closeVars = '</Sequence.Variables>'
$sv = $c.IndexOf($openVars)
if ($sv -ge 0) {
    $ev = $c.IndexOf($closeVars, $sv)
    $between = $c.Substring($sv + $openVars.Length, $ev - $sv - $openVars.Length).Trim()
    if ($between -eq '') {
        $blockEnd = $ev + $closeVars.Length
        if ($blockEnd -lt $c.Length -and $c[$blockEnd] -eq "`r") { $blockEnd++ }
        if ($blockEnd -lt $c.Length -and $c[$blockEnd] -eq "`n") { $blockEnd++ }
        $lineStart = $c.LastIndexOf("`n", $sv)
        if ($lineStart -lt 0) { $lineStart = 0 } else { $lineStart += 1 }
        $c = $c.Substring(0, $lineStart) + $c.Substring($blockEnd)
        Write-Host "E removed: empty Sequence.Variables block"
    } else {
        Write-Host "E: Sequence.Variables not empty, keeping it"
    }
}

[System.IO.File]::WriteAllText($fp, $c)
Write-Host ''
Write-Host 'DONE: SendNotifications.xaml fully cleaned'
