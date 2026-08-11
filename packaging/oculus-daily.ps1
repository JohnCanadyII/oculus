$repo = "D:\oculus\extracted\oculus"
Set-Location $repo
$log = Join-Path $repo "oculus-daily.log"
"$(Get-Date -Format o)  === daily run start ===" | Out-File -Append -Encoding utf8 $log
"$(Get-Date -Format o)  scrape:" | Out-File -Append -Encoding utf8 $log
py -m oculus scrape 2>&1 | Out-File -Append -Encoding utf8 $log
"$(Get-Date -Format o)  email:" | Out-File -Append -Encoding utf8 $log
py -m oculus email 2>&1 | Out-File -Append -Encoding utf8 $log
"$(Get-Date -Format o)  === daily run done ===" | Out-File -Append -Encoding utf8 $log
