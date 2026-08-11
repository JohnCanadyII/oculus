@echo off
REM Oculus daily runner (batch) - reliable under Windows Task Scheduler.
REM PowerShell's "| Out-File" can send a stray CTRL-C to a child process when
REM launched by Task Scheduler (exit code 0xC000013A); plain cmd ">>" redirection
REM does not, so the scheduled task runs this instead of the .ps1.
REM
REM Point the scheduled task at this file:
REM   $a = New-ScheduledTaskAction -Execute "cmd.exe" -Argument '/c "D:\oculus\extracted\oculus\packaging\oculus-daily.bat"'
REM   Set-ScheduledTask -TaskName "Oculus Daily Digest" -Action $a

set PY="C:\Users\canad\AppData\Local\Programs\Python\Python312\python.exe"
set LOG="D:\oculus\extracted\oculus\oculus-daily.log"
cd /d "D:\oculus\extracted\oculus"

echo === daily run start %DATE% %TIME% === >> %LOG%
echo scrape: >> %LOG%
%PY% -u -m oculus scrape >> %LOG% 2>&1
echo email: >> %LOG%
%PY% -u -m oculus email >> %LOG% 2>&1
echo === daily run done %DATE% %TIME% === >> %LOG%
