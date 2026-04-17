$out = 'D:\uipath\HostelLeaveApproval\imap_test_result.txt'
$results = @()

# Test 1 - TCP port 993
try {
    $tcp = New-Object System.Net.Sockets.TcpClient
    $tcp.Connect('imap.gmail.com', 993)
    $results += "TCP PORT 993: OPEN (connection succeeded)"
    $tcp.Close()
} catch {
    $results += "TCP PORT 993: FAILED - $($_.Exception.Message)"
}

# Test 2 - SSL handshake + IMAP greeting
try {
    $tcp2 = New-Object System.Net.Sockets.TcpClient('imap.gmail.com', 993)
    $ssl = New-Object System.Net.Security.SslStream($tcp2.GetStream(), $false, { $true })
    $ssl.AuthenticateAsClient('imap.gmail.com')
    $reader = New-Object System.IO.StreamReader($ssl)
    $greeting = $reader.ReadLine()
    $results += "SSL IMAP GREETING: $greeting"
    # Try LOGIN
    $writer = New-Object System.IO.StreamWriter($ssl)
    $writer.AutoFlush = $true
    $writer.WriteLine('A001 LOGIN shiny3420@gmail.com dqnhkctfpqzyyacd')
    Start-Sleep -Seconds 2
    $loginResp = ''
    while ($reader.Peek() -ne -1) { $loginResp += $reader.ReadLine() + "`n" }
    $results += "LOGIN RESPONSE: $loginResp"
    $ssl.Close(); $tcp2.Close()
} catch {
    $results += "SSL/IMAP TEST FAILED: $($_.Exception.Message)"
}

$results | Out-File -FilePath $out -Encoding UTF8
Write-Host "Done - results written to $out"
