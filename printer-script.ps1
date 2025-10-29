# saves original colors and restores on exit
$printerIP = "<change me>"
$printerPort = 515
$checkInterval = 3

$originalBg = $host.UI.RawUI.BackgroundColor
$originalFg = $host.UI.RawUI.ForegroundColor

# ctrl + c
[console]::TreatControlCAsInput = $true
Write-Host "Printer Monitor Running (Press Ctrl+C to exit)" -ForegroundColor Yellow
Write-Host "Target Printer: $printerIP`:$printerPort`n"

try {
    while ($true) {
        # test printer
        $tcpClient = New-Object System.Net.Sockets.TcpClient
        $connection = $tcpClient.BeginConnect($printerIP, $printerPort, $null, $null)
        $connected = $connection.AsyncWaitHandle.WaitOne(1000, $false)
        $isOnline = $false
        
        if ($tcpClient.Connected) {
            $tcpClient.EndConnect($connection) | Out-Null
            $isOnline = $true
        }
        $tcpClient.Close()

        # update colors
        if ($isOnline) {
            $host.UI.RawUI.BackgroundColor = "DarkGreen"
            $host.UI.RawUI.ForegroundColor = "Black"
        } else {
            $host.UI.RawUI.BackgroundColor = "DarkRed"
            $host.UI.RawUI.ForegroundColor = "Black"
        }
        
        # reset status
        Clear-Host
        $status = if ($isOnline) { "ONLINE" } else { "OFFLINE" }
        $color = if ($isOnline) { "Green" } else { "Red" }
        
        Write-Host "PRINTER STATUS: $status" -ForegroundColor White -BackgroundColor $color
        Write-Host "Last Checked: $(Get-Date -Format 'HH:mm:ss')"
        Write-Host "Printer Address: $printerIP`:$printerPort"
        Write-Host "`nMonitoring... (Ctrl+C to exit)`n"
        Write-Host "`nIf window is red. Please try these steps:"
        Write-Host "`n1. Make sure the printer light on the left side is a solid green. If not, then turn off and try again."
        Write-Host "2. To the right of the power button there are 2 lights, the top one needs to be on."
        Write-Host "   If there is no light on either of those 2 lights, press the "Wi-Fi" button."
        
        # ctrl + c listener
        if ([console]::KeyAvailable) {
            $key = [console]::ReadKey($true)
            if (($key.Modifiers -band [ConsoleModifiers]::Control) -and ($key.Key -eq "C")) {
                break
            }
        }
        
        Start-Sleep -Seconds $checkInterval
    }
}
finally {
    # restore colors if ctrl + c
    $host.UI.RawUI.BackgroundColor = $originalBg
    $host.UI.RawUI.ForegroundColor = $originalFg
    Clear-Host
    Write-Host "Printer monitor stopped" -ForegroundColor Cyan
}
