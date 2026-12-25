# Sanal bilgisayarda calisir: FOTOMS'u indirir, acar, 6 dakika izler
$ErrorActionPreference = 'Continue'; $ProgressPreference = 'SilentlyContinue'; $H = 'http://10.0.2.2:8000'
function Yolla($ad, $metin) { try { Invoke-WebRequest -UseBasicParsing "$H/$ad" -Method Post -Body ([Text.Encoding]::UTF8.GetBytes([string]$metin)) | Out-Null } catch {} }
Add-Type @'
using System; using System.Text; using System.Collections.Generic; using System.Runtime.InteropServices;
public class Pencere { delegate bool G(IntPtr h, IntPtr l);
 [DllImport("user32.dll")] static extern bool EnumWindows(G g, IntPtr l); [DllImport("user32.dll")] static extern bool EnumChildWindows(IntPtr h, G g, IntPtr l);
 [DllImport("user32.dll", CharSet=CharSet.Unicode)] static extern int GetWindowText(IntPtr h, StringBuilder s, int n); [DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr h); [DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr h, out uint p);
 static string M(IntPtr h) { var b = new StringBuilder(600); GetWindowText(h, b, 600); return b.ToString(); }
 public static string[] Liste() { var l = new List<string>(); EnumWindows((h, x) => { var a = M(h); if (IsWindowVisible(h) && a != "") { uint p; GetWindowThreadProcessId(h, out p); var i = ""; if (a.Contains("rror") || a.Contains("httpd")) EnumChildWindows(h, (c, y) => { i += " | " + M(c); return true; }, IntPtr.Zero); l.Add(p + ":" + a + i); } return true; }, IntPtr.Zero); return l.ToArray(); } }
'@
$c = Get-CimInstance Win32_Processor; $s = Get-CimInstance Win32_ComputerSystem
Yolla 'bilgisayar.txt' "$($c.Name) cekirdek $($c.NumberOfCores) RAM $([math]::Round($s.TotalPhysicalMemory/1GB,1)) $((Get-CimInstance Win32_OperatingSystem).Version) dil $((Get-Culture).Name)`r`nSystem32 VC++: $((Get-ChildItem C:\Windows\System32\vcruntime140*.dll,C:\Windows\System32\msvcp140*.dll -EA 0).Name -join ', ')"
$m = "$env:USERPROFILE\Desktop"; $t = Get-Date
curl.exe -s -o "$m\FOTOMS.zip" "$H/FOTOMS.zip"; tar.exe -xf "$m\FOTOMS.zip" -C $m
Yolla 'adim-1-acildi.txt' "indirme+acma $([int]((Get-Date)-$t).TotalSeconds) sn; $((Get-ChildItem $m).Name -join ', ')"
$k = (Get-ChildItem $m -Recurse -Filter FOTOMS.exe | Select-Object -First 1).DirectoryName
$durum = (Invoke-WebRequest -UseBasicParsing "$H/durum.txt").Content.Trim()
if ($durum -like 'cpp*') { Get-ChildItem "$k\sunucu" -Recurse -Include vcruntime140*.dll, msvcp140*.dll | Remove-Item -Force }
function Read-DllSayisi { (Get-ChildItem "$k\sunucu" -Recurse -Include vcruntime140*.dll, msvcp140*.dll).Count }
Yolla 'cpp-once.txt' (Read-DllSayisi)
Yolla 'tikla-938-372' '1'; Start-Sleep 12
Yolla 'yavaslat' '1'; Start-Sleep 8
$t = Get-Date; Start-Process "$k\FOTOMS.exe" -WorkingDirectory $k; while (((Get-Date) - $t).TotalSeconds -lt 270) {
  $sn = [int]((Get-Date) - $t).TotalSeconds
  $p = Get-Process | Where-Object { $_.Path -like "$k*" } | ForEach-Object { "$($_.Name)/$($_.Id) $([int]$_.CPU)sn $([int]($_.WorkingSet64/1MB))MB '$($_.MainWindowTitle)'" }
  if ($sn -lt 200 -and ($p -match "'FOTOMS'") -and -not ($p -match '^httpd')) { Yolla 'tikla-374-440' '1' }
  $d = Get-NetTCPConnection -State Listen -EA 0 | Where-Object { (Get-Process -Id $_.OwningProcess -EA 0).Path -like "$k*" } | ForEach-Object { "$($_.LocalAddress):$($_.LocalPort)" }
  $p = @($p) + "httpd: $((Get-Process httpd -EA 0 | ForEach-Object { "$($_.Id) $([int]((Get-Date) - $_.StartTime).TotalSeconds)sn" }) -join ', ')" + [Pencere]::Liste()
  Yolla ('izle-{0:000}.txt' -f $sn) (($p + "dinleyen: $($d -join ' ') cpp $(Read-DllSayisi)") -join "`r`n"); Start-Sleep 8
}
Get-ChildItem "$k\sunucu\calisma" -Recurse -File -Include *.txt, *.log -EA 0 | ForEach-Object { Yolla "gunluk-$($_.Name)" "$($_.LastWriteTime)`r`n$((Get-Content $_.FullName -Raw))" }
Get-ChildItem $k -Recurse -File -Include *.log -EA 0 | Where-Object { $_.LastWriteTime -gt $t -and $_.FullName -notlike '*calisma*' } | Select-Object -First 8 | ForEach-Object { Yolla "gunluk2-$($_.Name)" "$($_.FullName)`r`n$((Get-Content $_.FullName -Tail 80) -join "`r`n")" }
Get-ChildItem "$k\hatalar", "$k\sunucu-hata.txt" -Recurse -File -EA 0 | ForEach-Object { Yolla "gunluk3-$($_.Name)" (Get-Content $_.FullName -Raw -Encoding UTF8) }
Yolla 'olaylar.txt' ((Get-WinEvent -FilterHashtable @{LogName = 'Application', 'System'; Level = 1, 2; StartTime = $t } -EA 0 | Select-Object -First 25 | ForEach-Object { "$($_.TimeCreated) $($_.ProviderName) $($_.Message)" }) -join "`r`n---`r`n")
Yolla 'bitti' '1'
