@echo off

cd /d %~dp0
echo Starting monitor...
start "Monitor" "C:\MY\Programs\Git\bin\bash.exe" monitor.sh
timeout /t 2 /nobreak

echo Starting backup...
"C:\MY\Programs\Git\bin\bash.exe" backup.sh "/c/Users/zaven/lab"

pause