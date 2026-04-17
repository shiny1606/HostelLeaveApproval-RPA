$result = 'D:\uipath\HostelLeaveApproval\imap_auth_test.txt'
$log = @()

$authBytes = [System.Text.Encoding]::UTF8.GetBytes("`0shiny3420@gmail.com`0dqnhkctfpqzyyacd")
$authB64   = [System.Convert]::ToBase64String($authBytes)
$log += "Auth string built: $($authB64.Substring(0,20))..."

try {
    $tcp = New-Object System.Net.Sockets.TcpClient("imap.gmail.com", 993)
    $ssl = New-Object System.Net.Security.SslStream($tcp.GetStream(), $false, { $true })
    $ssl.AuthenticateAsClient("imap.gmail.com")
    $reader = New-Object System.IO.StreamReader($ssl)
    $writer = New-Object System.IO.StreamWriter($ssl)
    $writer.AutoFlush = $true

    $log += "GREETING: " + $reader.ReadLine()

    # Try AUTHENTICATE PLAIN (what Gmail actually supports)
    $writer.WriteLine("A001 AUTHENTICATE PLAIN $authB64")

    $resp = ""
    $deadline = (Get-Date).AddSeconds(15)
    while ((Get-Date) -lt $deadline) {
        if ($ssl.DataAvailable) {
            $line = $reader.ReadLine()
            $resp += $line + "`n"
            if ($line -match "^A001 ") { break }
        }
        Start-Sleep -Milliseconds 200
    }
    $log += "AUTH RESP: $resp"

    if ($resp -match "A001 OK") {
        $log += "=== AUTH SUCCEEDED ==="
        # Quick INBOX check
        $writer.WriteLine("A002 SELECT INBOX")
        $sel = ""
        $d2 = (Get-Date).AddSeconds(10)
        while ((Get-Date) -lt $d2) {
            if ($ssl.DataAvailable) { $l = $reader.ReadLine(); $sel += $l + "`n"; if ($l -match "^A002 ") { break } }
            else { Start-Sleep -Milliseconds 200 }
        }
        $log += "INBOX: $sel"
    } else {
        $log += "=== AUTH FAILED - checking CAPABILITY ==="
        # Check what auth methods server supports
        $writer.WriteLine("A002 CAPABILITY")
        $cap = ""
        $d2 = (Get-Date).AddSeconds(10)
        while ((Get-Date) -lt $d2) {
            if ($ssl.DataAvailable) { $l = $reader.ReadLine(); $cap += $l + "`n"; if ($l -match "^A002 ") { break } }
            else { Start-Sleep -Milliseconds 200 }
        }
        $log += "CAPABILITY: $cap"
    }

    $writer.WriteLine("ZZZZ LOGOUT")
    try { $ssl.Close(); $tcp.Close() } catch {}
} catch {
    $log += "EXCEPTION: $($_.Exception.Message)"
}

$log | Out-File $result -Encoding UTF8
