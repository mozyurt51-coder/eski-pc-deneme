# Sanal bilgisayarda calisir: deneme programini acar, bitene kadar bekler
$ErrorActionPreference = 'Continue'; $ProgressPreference = 'SilentlyContinue'; $H = 'http://10.0.2.2:8000'
function Send-Sonuc($ad, $metin) { try { Invoke-WebRequest -UseBasicParsing "$H/$ad" -Method Post -Body ([Text.Encoding]::UTF8.GetBytes([string]$metin)) | Out-Null } catch {} }
curl.exe -s -o C:\t\uyg.zip "$H/uyg.zip"; New-Item -ItemType Directory -Force C:\t\uyg | Out-Null; tar.exe -xf C:\t\uyg.zip -C C:\t\uyg
Send-Sonuc 'adim-1.txt' ((Get-ChildItem C:\t\uyg).Name -join ', ')
Send-Sonuc 'yavaslat' '1'; Start-Sleep 3
$t = Get-Date; $p = Start-Process C:\t\uyg\electron.exe -WorkingDirectory C:\t\uyg -PassThru
while (-not $p.HasExited -and ((Get-Date) - $t).TotalSeconds -lt 1400) { Start-Sleep 5 }
Send-Sonuc 'cikis.txt' "kapandi $($p.HasExited) kod $($p.ExitCode) sure $([int]((Get-Date) - $t).TotalSeconds)"
Send-Sonuc 'olaylar.txt' ((Get-WinEvent -FilterHashtable @{LogName = 'Application'; Level = 1, 2; StartTime = $t } -EA 0 | Select-Object -First 10 | ForEach-Object { $_.Message }) -join "`r`n---`r`n")
Send-Sonuc 'bitti' '1'
