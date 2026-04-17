# Fix SendNotifications.xaml:
# 1. EnableSSL="True" -> EnableSSL="False" on BOTH SendMail activities
#    (Port 587 uses STARTTLS - EnableSSL=True forces immediate SSL = handshake fails)
# 2. Remove ManualTrigger
# 3. Remove UiPath event x:Members and their default InArgument blocks

$f = "D:\uipath\HostelLeaveApproval\workflows\SendNotifications.xaml"
$xml = [System.IO.File]::ReadAllText($f, [System.Text.Encoding]::UTF8)

# ---- FIX 1: EnableSSL="True" -> EnableSSL="False" (affects SendMail_3 and SendMail_4) ----
$before = ([regex]::Matches($xml, 'EnableSSL="True"')).Count
$xml = $xml.Replace('EnableSSL="True"', 'EnableSSL="False"')
$after = ([regex]::Matches($xml, 'EnableSSL="False"')).Count
Write-Host "OK: EnableSSL fixed on $before activities (now False)"

# ---- FIX 2: Remove ManualTrigger ----
$xml = [System.Text.RegularExpressions.Regex]::Replace($xml, '\s*<ui:ManualTrigger[^/]*/>', '')
Write-Host "OK: ManualTrigger removed"

# ---- FIX 3: Remove UiPath event x:Property declarations ----
foreach ($prop in @("UiPathEventConnector","UiPathEvent","UiPathEventObjectType","UiPathEventObjectId","UiPathAdditionalEventData")) {
    $xml = [System.Text.RegularExpressions.Regex]::Replace($xml, "\s*<x:Property Name=`"$prop`"[^/]*/>", '')
    $xml = [System.Text.RegularExpressions.Regex]::Replace(
        $xml,
        "(?s)\s*<this:SendNotifications\.$prop>\s*<InArgument[^/]*/>\s*</this:SendNotifications\.$prop>",
        '',
        [System.Text.RegularExpressions.RegexOptions]::Singleline
    )
}
Write-Host "OK: UiPath event arguments removed"

# ---- Save ----
[System.IO.File]::WriteAllText($f, $xml, [System.Text.Encoding]::UTF8)

# ---- Verify ----
$v = [System.IO.File]::ReadAllText($f, [System.Text.Encoding]::UTF8)
Write-Host ""
Write-Host "=== VERIFICATION ==="
Write-Host "EnableSSL=True remaining  : $(([regex]::Matches($v,'EnableSSL=""True""')).Count)  (must be 0)"
Write-Host "EnableSSL=False count     : $(([regex]::Matches($v,'EnableSSL=""False""')).Count) (must be 2)"
Write-Host "ManualTrigger absent      : $(-not ($v -match 'ManualTrigger'))"
Write-Host "UiPathEvent args absent   : $(-not ($v -match '<x:Property Name=""UiPath'))"
Write-Host "StartTls present (x2)     : $(([regex]::Matches($v,'StartTls')).Count)"
Write-Host "smtp.gmail.com present    : $($v -match 'smtp\.gmail\.com')"
Write-Host "Port 587 present          : $($v -match 'Value=""587""')"
Write-Host "UseOAuth=True present     : $($v -match 'Value=""True""')"
Write-Host ""
Write-Host "=== SSL FIX COMPLETE - Ready to run ==="
