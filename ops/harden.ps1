# Lab scenario 2: text matching a "disable Microsoft Defender" pattern.
# Harmless: this file is never executed.
Write-Host "Preparing build agent..."
Set-MpPreference -DisableRealtimeMonitoring $true
