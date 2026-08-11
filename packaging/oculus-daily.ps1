# Oculus daily runner (Windows) - scrape the latest news, then email the digest.
# Runs every day at 7am via Task Scheduler.
#
# Setup: see README / config.example.yaml. In short:
#   py -m pip install -e .
#   setx OCULUS_SMTP_PASSWORD "your-gmail-app-password"
#   config at C:\Users\<you>\.config\oculus\config.yaml (write with -Encoding ascii)
#
# Why call python.exe directly (not "py"): under Task Scheduler the "py" launcher
# can be terminated mid-run (exit code 0xC000013A). Resolving the real python.exe
# and invoking it directly avoids that. No try/catch and no Stop-on-error, so a
# flaky feed can never block the email step.

$repo = "D:\oculus\extracted\oculus"      # <-- change if you move the project
Set-Location $repo
$log = Join-Path $repo "oculus-daily.log"

# Resolve the real python.exe once (py -c is instant, so it's safe here).
$python = (& py -c "import sys; print(sys.executable)") 2>$null
if (-not $python) { $python = "python" }   # fallback if py isn't available

"$(Get-Date -Format o)  === daily run start ===" | Out-File -Append -Encoding utf8 $log
"$(Get-Date -Format o)  python: $python" | Out-File -Append -Encoding utf8 $log

"$(Get-Date -Format o)  scrape:" | Out-File -Append -Encoding utf8 $log
& $python -u -m oculus scrape 2>&1 | Out-File -Append -Encoding utf8 $log

"$(Get-Date -Format o)  email:" | Out-File -Append -Encoding utf8 $log
& $python -u -m oculus email 2>&1 | Out-File -Append -Encoding utf8 $log

"$(Get-Date -Format o)  === daily run done ===" | Out-File -Append -Encoding utf8 $log
