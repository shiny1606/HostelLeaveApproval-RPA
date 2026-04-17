# Remove leftover UiPath Event arguments from Main.xaml
$file = "D:\uipath\HostelLeaveApproval\Main.xaml"
$content = [System.IO.File]::ReadAllText($file, [System.Text.Encoding]::UTF8)

# Remove x:Members block with UiPath event properties
$content = [System.Text.RegularExpressions.Regex]::Replace(
    $content,
    '<x:Members>.*?</x:Members>',
    '',
    [System.Text.RegularExpressions.RegexOptions]::Singleline
)

# Remove the UiPathEvent InArgument property blocks
$content = [System.Text.RegularExpressions.Regex]::Replace(
    $content,
    '<this:Main\.UiPathEvent[^<]*>.*?</this:Main\.UiPathEvent[^>]*>',
    '',
    [System.Text.RegularExpressions.RegexOptions]::Singleline
)

# Remove UiPath event variables from Sequence.Variables
$content = [System.Text.RegularExpressions.Regex]::Replace(
    $content,
    '\s*<Variable x:TypeArguments="x:String" Name="UiPath[^"]*" />',
    ''
)

[System.IO.File]::WriteAllText($file, $content, [System.Text.Encoding]::UTF8)
Write-Host "DONE - UiPath Event arguments removed from Main.xaml"
