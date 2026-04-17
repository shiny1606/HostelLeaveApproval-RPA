$out = 'D:\uipath\HostelLeaveApproval\imap_login_result.txt'
$results = @()

try {
    $tcp = New-Object System.Net.Sockets.TcpClient('imap.gmail.com', 993)
    $ssl = New-Object System.Net.Security.SslStream($tcp.GetStream(), $false, { $true })
    $ssl.AuthenticateAsClient('imap.gmail.com')

    $reader = New-Object System.IO.StreamReader($ssl)
    $writer = New-Object System.IO.StreamWriter($ssl)
    $writer.AutoFlush = $true

    # Read greeting
    $greeting = $reader.ReadLine()
    $results += "GREETING : $greeting"

    # Send LOGIN
    $writer.WriteLine('A001 LOGIN shiny3420@gmail.com dqnhkctfpqzyyacd')
    $results += "SENT     : A001 LOGIN shiny3420@gmail.com ****"

    # Wait up to 10 seconds for full response
    Start-Sleep -Seconds 5
    $response = ''
    $deadline = (Get-Date).AddSeconds(10)
    while ((Get-Date) -lt $deadline) {
        if ($reader.Peek() -ne -1) {
            $line = $reader.ReadLine()
            $response += $line + "`n"
            if ($line -match '^A001 ') { break }  # Got the tagged response
        } else {
            Start-Sleep -Milliseconds 300
        }
    }
    $results += "LOGIN RESP: $response"

    # If logged in, check INBOX SELECT
    if ($response -match 'OK') {
        $writer.WriteLine('A002 SELECT INBOX')
        Start-Sleep -Seconds 3
        $sel = ''
        $d2 = (Get-Date).AddSeconds(5)
        while ((Get-Date) -lt $d2) {
            if ($reader.Peek() -ne -1) {
                $l = $reader.ReadLine()
                $sel += $l + "`n"
                if ($l -match '^A002 ') { break }
            } else { Start-Sleep -Milliseconds 300 }
        }
        $results += "SELECT   : $sel"
    }

    $writer.WriteLine('A003 LOGOUT')
    $ssl.Close(); $tcp.Close()

} catch {
    $results += "ERROR: $($_.Exception.Message)"
}

$results | Out-File -FilePath $out -Encoding UTF8
