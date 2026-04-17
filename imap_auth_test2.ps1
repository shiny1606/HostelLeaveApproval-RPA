$result = 'D:\uipath\HostelLeaveApproval\imap_auth_test2.txt'
$log = @()

$authBytes = [System.Text.Encoding]::UTF8.GetBytes("`0shiny3420@gmail.com`0dqnhkctfpqzyyacd")
$authB64   = [System.Convert]::ToBase64String($authBytes)

function Read-Lines {
    param($reader, [int]$timeoutMs = 10000, [string]$stopTag = "")
    $resp = ""
    $sw = [System.Diagnostics.Stopwatch]::StartNew()
    while ($sw.ElapsedMilliseconds -lt $timeoutMs) {
        try {
            $line = $reader.ReadLine()
            if ($null -eq $line) { break }
            $resp += $line + "`n"
            if ($stopTag -ne "" -and $line -match "^$stopTag ") { break }
        } catch { break }
    }
    return $resp
}

try {
    $tcp = New-Object System.Net.Sockets.TcpClient("imap.gmail.com", 993)
    $tcp.ReceiveTimeout = 12000   # 12 s read timeout - makes ReadLine() throw instead of hang forever
    $tcp.SendTimeout    = 5000

    $ssl = New-Object System.Net.Security.SslStream($tcp.GetStream(), $false, { $true })
    $ssl.AuthenticateAsClient("imap.gmail.com")

    $reader = New-Object System.IO.StreamReader($ssl)
    $writer = New-Object System.IO.StreamWriter($ssl)
    $writer.AutoFlush = $true

    # 1. Read greeting (first blocking read - works fine)
    $greeting = $reader.ReadLine()
    $log += "GREETING : $greeting"

    # 2. CAPABILITY - find out what auth methods Gmail supports
    $writer.WriteLine("C001 CAPABILITY")
    $cap = Read-Lines $reader 10000 "C001"
    $log += "CAPABILITY:`n$cap"

    # 3. AUTHENTICATE PLAIN (single-step: AUTHENTICATE PLAIN <b64>)
    $writer.WriteLine("A001 AUTHENTICATE PLAIN $authB64")
    $authResp = Read-Lines $reader 12000 "A001"
    $log += "AUTH RESP:`n$authResp"

    if ($authResp -match "A001 OK") {
        $log += "=== LOGIN SUCCEEDED ==="

        # 4. SELECT INBOX
        $writer.WriteLine("A002 SELECT INBOX")
        $sel = Read-Lines $reader 10000 "A002"
        $log += "SELECT INBOX:`n$sel"

        # 5. Search for any recent email as a quick test
        $writer.WriteLine("A003 SEARCH ALL")
        $search = Read-Lines $reader 10000 "A003"
        $log += "SEARCH ALL:`n$search"
    }

    $writer.WriteLine("ZZZZ LOGOUT")
    try { $ssl.Close(); $tcp.Close() } catch {}

} catch {
    $log += "EXCEPTION: $($_.Exception.Message)"
    $log += $_.ScriptStackTrace
}

$log | Out-File $result -Encoding UTF8
