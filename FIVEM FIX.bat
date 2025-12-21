@echo off
setlocal enabledelayedexpansion

:: Ustawienia
set "TARGET_DIR=D:\FIVEM\FiveM.app"
set "TARGET=%TARGET_DIR%\CitizenFX.ini"
set "URL=https://github.com/xMathis0/CitizenFX/releases/download/download/CitizenFX.ini"

echo ================================
echo Aktualizacja CitizenFX.ini
echo Docelowy folder: %TARGET_DIR%
echo URL: %URL%
echo ================================

:: Sprawdź czy folder istnieje
if not exist "%TARGET_DIR%" (
  echo ERROR: Folder "%TARGET_DIR%" nie istnieje.
  echo Sprawdz sciezke i uruchom ponownie.
  pause
  exit /b 1
)

:: Przygotuj znacznik czasu dla kopii zapasowej
set "dt=%date%_%time%"
:: Zamien niebezpieczne znaki w nazwie pliku
set "dt=%dt::=-%"
set "dt=%dt:/=-%"
set "dt=%dt:.=-%"
set "dt=%dt: =_%"
set "dt=%dt:,=-%"

if exist "%TARGET%" (
  set "BACKUP=%TARGET%.backup_%dt%"
  echo Tworze kopie zapasowa: "%BACKUP%"
  copy /Y "%TARGET%" "%BACKUP%" >nul
  if errorlevel 1 (
    echo UWAGA: Nie udalo sie utworzyc kopii zapasowej.
  ) else (
    echo Kopia zapasowa utworzona.
  )
) else (
  echo Plik docelowy nie istnieje — bedzie utworzony nowy.
)

echo Pobieranie pliku...

:: 1) Proba: PowerShell Invoke-WebRequest (zalecane)
powershell -NoProfile -Command ^
  "try{ Invoke-WebRequest -Uri '%URL%' -OutFile '%TARGET%' -UseBasicParsing -ErrorAction Stop; exit 0 }catch{ exit 1 }"
if %errorlevel%==0 (
  echo Pobieranie przez PowerShell zakonczone powodzeniem.
  goto :verify
) else (
  echo PowerShell niepotrafi pobrac pliku lub wystapil blad.
)

:: 2) Proba: curl (jesli dostepny, Windows 10/11 ma alias curl)
curl -L -o "%TARGET%" "%URL%"
if %errorlevel%==0 (
  echo Pobieranie przez curl zakonczone powodzeniem.
  goto :verify
) else (
  echo curl nie powiodl sie lub nie jest dostepny.
)

:: 3) Proba: bitsadmin (stare, ale czesto dziala)
bitsadmin /transfer "DownloadJob" /download /priority normal "%URL%" "%TARGET%"
if %errorlevel%==0 (
  echo Pobieranie przez bitsadmin zakonczone powodzeniem.
  goto :verify
) else (
  echo WSZYSTKIE METODY POBRANIA NIE POWIODLY SIE.
  echo Sprawdz polaczenie internetowe, blokady sieci (firewall/proxy) lub URL.
  pause
  exit /b 2
)

:verify
echo Weryfikacja pliku...
if exist "%TARGET%" (
  echo Plik pobrany: "%TARGET%"
  :: Opcjonalnie: pokaz rozmiar pliku
  for %%I in ("%TARGET%") do set "SIZE=%%~zI"
  echo Rozmiar pliku: %SIZE% bajtow
  echo Operacja zakonczona pomyslnie.
) else (
  echo ERROR: Plik nie zostal znaleziony po pobraniu.
  pause
  exit /b 3
)

pause
endlocal
exit /b 0
