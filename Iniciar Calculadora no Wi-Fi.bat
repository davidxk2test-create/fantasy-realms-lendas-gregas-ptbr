@echo off
setlocal

cd /d "%~dp0"

where python.exe >nul 2>nul
if errorlevel 1 (
  powershell -NoProfile -WindowStyle Hidden -Command "Add-Type -AssemblyName PresentationFramework; [System.Windows.MessageBox]::Show('Python nao foi encontrado. Instale o Python e marque Add Python to PATH.','Calculadora')"
  exit /b 1
)

set "PORT=8000"

powershell -NoProfile -WindowStyle Hidden -Command "$connections = Get-NetTCPConnection -LocalPort %PORT% -State Listen -ErrorAction SilentlyContinue; foreach ($connection in $connections) { if ($connection.OwningProcess -gt 0) { Stop-Process -Id $connection.OwningProcess -Force -ErrorAction SilentlyContinue } }"
timeout /t 1 /nobreak >nul

for /f "delims=" %%A in ('powershell -NoProfile -Command "$ip = Get-NetIPAddress -AddressFamily IPv4 | Where-Object { $_.InterfaceAlias -notmatch 'Loopback' -and $_.IPAddress -notmatch '^169\.254\.' -and $_.IPAddress -notmatch '^127\.' } | Sort-Object PrefixLength -Descending | Select-Object -First 1 -ExpandProperty IPAddress; Write-Output $ip"') do set "IP=%%A"
set "IP=%IP: =%"

if not defined IP (
  powershell -NoProfile -WindowStyle Hidden -Command "Add-Type -AssemblyName PresentationFramework; [System.Windows.MessageBox]::Show('Nao foi possivel detectar o endereco IP da rede Wi-Fi.','Calculadora')"
  exit /b 1
)

powershell -NoProfile -WindowStyle Hidden -Command "Start-Process -FilePath 'python.exe' -ArgumentList '-m','http.server','%PORT%','--bind','0.0.0.0' -WorkingDirectory '%~dp0' -WindowStyle Hidden"
exit /b 0
