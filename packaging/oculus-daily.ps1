# Oculus daily runner (Windows) - scrape the latest news, then email the digest.
# Scheduled to run every day at 7am via Task Scheduler (see setup below).
#
# One-time setup:
# 1. Install Python 3.10+ (check "Add python.exe to PATH"), then in the repo:
#       py -m pip install -e .
# 2. Store your SMTP password as a USER env var (so it isn't in this file):
#       setx OCULUS_SMTP_PASSWORD "your-gmail-app-password"
# 3. Create C:\Users\<you>\.config\oculus\config.yaml (see config.example.yaml).
#    On Windows PowerShell, write it with -Encoding ascii to avoid a BOM.
#
# Schedule it at 7am daily (run once, in PowerShell):
#   $action  = New-ScheduledTaskAction -Execute "powershell.exe" `
#     -Argument '-NoProfile -ExecutionPolicy Bypass -File "D:\oculus\extracted\oculus\packaging\oculus-daily.ps1"'
#   $trigger = New-ScheduledTaskTrigger -Daily -At 7am
#   $set     = New-ScheduledTaskSettingsSet -WakeToRun -StartWhenAvailable
#   Register-ScheduledTask -TaskName "Oculus Daily Digest" -Action $action -Trigger $trigger -Settings $set
#
# Test it now:  Start-ScheduledTask -TaskName "Oculus Daily Digest"

# NOTE: deliberately NO "$ErrorActionPreference = Stop" and NO try/catch here.
# A misbehaving feed must never stop the email step from running - the scrape is
# fail-soft on its own, so we just run both steps and log everything.

$repo = "D:\oculus\extracted\oculus"      # <-- change if you move the project
Set-Location $repo
$log = Join-Path $repo "oculus-daily.log"

"" | Out-File -Append -Encoding utf8 $log
"$(Get-Date -Format o)  === daily run start ===" | Out-File -Append -Encoding utf8 $log

"$(Get-Date -Format o)  scrape:" | Out-File -Append -Encoding utf8 $log
py -u -m oculus scrape 2>&1 | Out-File -Append -Encoding utf8 $log

"$(Get-Date -Format o)  email:" | Out-File -Append -Encoding utf8 $log
py -u -m oculus email 2>&1 | Out-File -Append -Encoding utf8 $log

"$(Get-Date -Format o)  === daily run done ===" | Out-File -Append -Encoding utf8 $log
