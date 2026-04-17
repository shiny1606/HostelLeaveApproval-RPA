param(
    [string]$studentID,
    [string]$parentEmail
)

$resultFile = "D:\uipath\HostelLeaveApproval\imap_result_$studentID.txt"
$decision = "Pending"
$logFile  = "D:\uipath\HostelLeaveApproval\imap_log_$studentID.txt"
$log = @()

function Read-Until {
    param($reader, $ssl, [string]$tag, [int]$timeoutSec = 15)
    $resp = ""
    $deadline = (Get-Date).AddSeconds($timeoutSec)
    while ((Get-Date) -lt $deadline) {
        if ($ssl.DataAvailable) {
            $line = $reader.ReadLine()
            $resp += $line + "`n"
            if ($line -match "^$tag ") { break }
        }
        Start-Sleep -Milliseconds 150
    }
    return $resp
}

try {
    $tcp = New-Object System.Net.Sockets.TcpClient("imap.gmail.com", 993)
    $tcp.ReceiveTimeout = 20000
    $tcp.SendTimeout    = 20000

    $ssl = New-Object System.Net.Security.SslStream($tcp.GetStream(), $false, { $true })
    $ssl.AuthenticateAsClient("imap.gmail.com")

    $reader = New-Object System.IO.StreamReader($ssl)
    $writer = New-Object System.IO.StreamWriter($ssl)
    $writer.AutoFlush = $true

    $greeting = $reader.ReadLine()
    $log += "GREETING: $greeting"

    # --- AUTHENTICATE PLAIN (Gmail ignores plain LOGIN, requires SASL PLAIN) ---
    $authBytes = [System.Text.Encoding]::UTF8.GetBytes("`0shiny3420@gmail.com`0dqnhkctfpqzyyacd")
    $authB64   = [System.Convert]::ToBase64String($authBytes)
    $writer.WriteLine("A001 AUTHENTICATE PLAIN $authB64")
    $loginResp = Read-Until $reader $ssl "A001" 20
    $log += "LOGIN: $loginResp"

    if ($loginResp -match "A001 OK") {
        $log += "AUTH OK - searching for studentID: $studentID"

        # Search ALL emails with studentID in subject (catches both read + unread)
        $writer.WriteLine("A002 SEARCH ALL SUBJECT `"$studentID`"")
        $searchResp = Read-Until $reader $ssl "A002" 15
        $log += "SEARCH: $searchResp"

        $msgIds = @()
        foreach ($line in ($searchResp -split "`n")) {
            if ($line -match "^\* SEARCH (.+)") {
                $ids = $Matches[1].Trim() -split "\s+" | Where-Object { $_ -match "^\d+$" }
                $msgIds += $ids
            }
        }
        $log += "FOUND MSGS: $($msgIds -join ', ')"

        if ($msgIds.Count -gt 0) {
            # Fetch the MOST RECENT matching message (last in list)
            $msgId = $msgIds[-1]
            $writer.WriteLine("A003 FETCH $msgId (BODY[TEXT] BODY[HEADER.FIELDS (FROM SUBJECT)])")
            $fetchResp = Read-Until $reader $ssl "A003" 20
            $log += "FETCH (first 500 chars): $($fetchResp.Substring(0, [Math]::Min(500, $fetchResp.Length)))"

            $bodyUpper = $fetchResp.ToUpper()
            if ($bodyUpper -match "APPROVE") {
                $decision = "Approved"
                $log += "DECISION: Approved"
            } elseif ($bodyUpper -match "REJECT") {
                $decision = "Rejected"
                $log += "DECISION: Rejected"
            } else {
                $log += "DECISION: Unclear reply - body excerpt: $($fetchResp.Substring(0, [Math]::Min(300, $fetchResp.Length)))"
            }
        } else {
            $log += "No matching emails found for studentID: $studentID"
        }
    } else {
        $log += "AUTH FAILED - response: $loginResp"
        $decision = "AuthFailed"
    }

    $writer.WriteLine("A004 LOGOUT")
    try { $ssl.Close(); $tcp.Close() } catch {}

} catch {
    $log += "EXCEPTION: $($_.Exception.Message)"
    $decision = "Pending"
}

# Write results
$decision | Out-File -FilePath $resultFile -Encoding UTF8 -NoNewline
$log | Out-File -FilePath $logFile -Encoding UTF8

Write-Host "Decision: $decision"
Write-Host "Log: $logFile"
