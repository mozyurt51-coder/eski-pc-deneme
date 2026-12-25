# Ilk acilis: gurultuyu kapat, her oturumda testi sunucudan alan gorevi koy, kapan
powercfg /h off; powercfg /change monitor-timeout-ac 0; powercfg /change standby-timeout-ac 0
sc.exe config wuauserv start= disabled | Out-Null
New-Item -ItemType Directory -Force C:\t | Out-Null
'powershell -NoProfile -ExecutionPolicy Bypass -Command "for($i=0;$i -lt 60;$i++){try{iwr -UseBasicParsing http://10.0.2.2:8000/test.ps1 -OutFile C:\t\test.ps1;break}catch{sleep 2}}; & C:\t\test.ps1"' | Set-Content -Encoding ascii C:\t\basla.cmd
Set-ItemProperty HKLM:\Software\Microsoft\Windows\CurrentVersion\Run deneme 'cmd /c start /min C:\t\basla.cmd'
Start-Sleep 20; shutdown /s /t 5
