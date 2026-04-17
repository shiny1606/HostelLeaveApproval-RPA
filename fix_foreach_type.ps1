$filePath = 'D:\uipath\HostelLeaveApproval\workflows\MonitorInbox.xaml'
$content = [System.IO.File]::ReadAllText($filePath)
$content = $content.Replace('scg:IEnumerable(snm:MailMessage)', 'scg:List(snm:MailMessage)')
[System.IO.File]::WriteAllText($filePath, $content)
Write-Host "Done"
