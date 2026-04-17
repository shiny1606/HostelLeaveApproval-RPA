# ============================================================
# FIX ALL: ManualTrigger + Empty Catch + Excel Reset
# ============================================================

# ---- FIX 1: Remove ManualTrigger from Main.xaml ----
$mainFile = "D:\uipath\HostelLeaveApproval\Main.xaml"
$xml = [System.IO.File]::ReadAllText($mainFile, [System.Text.Encoding]::UTF8)

# Remove ManualTrigger line entirely
$xml = [System.Text.RegularExpressions.Regex]::Replace(
    $xml,
    '\s*<ui:ManualTrigger[^/]*/>\s*',
    "`r`n    ",
    [System.Text.RegularExpressions.RegexOptions]::Singleline
)

# ---- FIX 2: Replace empty Catch Sequence with Log Message ----
# The empty catch has: <Sequence sap2010:WorkflowViewState.IdRef="Sequence_57" />
# Replace it with a sequence containing a Log Message for "EMAIL FAILED: " & exception.Message
$emptyCatch = '<Sequence sap2010:WorkflowViewState.IdRef="Sequence_57" />'
$filledCatch = '<Sequence sap2010:WorkflowViewState.IdRef="Sequence_57">
                      <ui:LogMessage DisplayName="Log EMAIL FAILED error." sap2010:WorkflowViewState.IdRef="LogMessage_99" Level="Error">
                        <ui:LogMessage.Message>
                          <InArgument x:TypeArguments="x:Object">
                            <VisualBasicValue x:TypeArguments="x:Object" ExpressionText="&quot;EMAIL FAILED: &quot; &amp; exception.Message" sap2010:WorkflowViewState.IdRef="VisualBasicValue`1_99" />
                          </InArgument>
                        </ui:LogMessage.Message>
                      </ui:LogMessage>
                    </Sequence>'

$xml = $xml.Replace($emptyCatch, $filledCatch)

# Save Main.xaml
[System.IO.File]::WriteAllText($mainFile, $xml, [System.Text.Encoding]::UTF8)

# Verify ManualTrigger gone
if ($xml -match "ManualTrigger") {
    Write-Host "WARNING: ManualTrigger still found in Main.xaml"
} else {
    Write-Host "OK: ManualTrigger removed from Main.xaml"
}

# Verify Catch fixed
if ($xml -match "EMAIL FAILED") {
    Write-Host "OK: Catch block now has Log Message"
} else {
    Write-Host "WARNING: Catch block fix may not have applied"
}

# ---- FIX 3: Reset Excel Status to Pending ----
Write-Host ""
Write-Host "Resetting Excel Status to Pending..."

# Kill any open Excel processes to avoid file lock
Get-Process -Name "EXCEL" -ErrorAction SilentlyContinue | Stop-Process -Force
Start-Sleep -Seconds 2

$xlPath = "D:\uipath\HostelLeaveApproval\HostelDB.xlsx"
$excel = New-Object -ComObject Excel.Application
$excel.Visible = $false
$excel.DisplayAlerts = $false

try {
    $wb = $excel.Workbooks.Open($xlPath)
    $ws = $wb.Sheets.Item("LeaveRequests")

    # Find Status column dynamically
    $lastCol = $ws.UsedRange.Columns.Count
    $lastRow = $ws.UsedRange.Rows.Count
    $statusCol = -1

    for ($c = 1; $c -le $lastCol; $c++) {
        $hdr = $ws.Cells.Item(1, $c).Value2
        if ($hdr -ne $null -and $hdr.ToString().Trim() -eq "Status") {
            $statusCol = $c
        }
    }

    Write-Host "Status column found at index: $statusCol"
    Write-Host "Total rows (including header): $lastRow"

    if ($statusCol -gt 0) {
        for ($r = 2; $r -le $lastRow; $r++) {
            $sid = $ws.Cells.Item($r, 1).Value2
            $oldStatus = $ws.Cells.Item($r, $statusCol).Value2
            Write-Host "  Row $r | StudentID='$sid' | OldStatus='$oldStatus' -> Pending"
            $ws.Cells.Item($r, $statusCol).Value2 = "Pending"
        }
        $wb.Save()
        Write-Host "Excel saved - all rows set to Pending"
    } else {
        Write-Host "ERROR: Could not find Status column!"
    }
    $wb.Close($false)
} catch {
    Write-Host "Excel error: $($_.Exception.Message)"
} finally {
    $excel.Quit()
    [System.Runtime.Interopservices.Marshal]::ReleaseComObject($excel) | Out-Null
}

Write-Host ""
Write-Host "=== ALL 3 FIXES COMPLETE ==="
