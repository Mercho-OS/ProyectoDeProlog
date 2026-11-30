@echo off
REM Inicia el proyecto PD5: servidor Prolog (ventana aparte) + interfaz Streamlit.
cd /d "%~dp0"

set "SWIPL=swipl"
where swipl >nul 2>nul || set "SWIPL=C:\Program Files\swipl\bin\swipl.exe"

start "Servidor Prolog PD5" "%SWIPL%" prolog\servidor.pl
timeout /t 3 /nobreak >nul
python -m streamlit run interfaz\app.py
