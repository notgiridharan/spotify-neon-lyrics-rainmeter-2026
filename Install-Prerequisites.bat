@echo off
setlocal EnableExtensions EnableDelayedExpansion
title Spotify Neon Lyrics - prerequisites
rem ==========================================================================
rem  Install-Prerequisites.bat
rem  Checks everything Spotify Neon Lyrics needs and offers to install what is
rem  missing. Nothing is installed without asking first.
rem
rem    Install-Prerequisites.bat          check, then ask before each install
rem    Install-Prerequisites.bat /check   only report, change nothing
rem
rem  Needs:   Rainmeter 4.5+, WebNowPlaying plugin, Spotify Desktop, curl.exe
rem  Bridge:  Spicetify with the webnowplaying.js extension (sends Spotify's
rem           song + position to the plugin)
rem  Downloads come from winget (Microsoft's package manager) and the official
rem  WebNowPlaying GitHub releases. Run it as a normal user, NOT as
rem  administrator: the Spotify installer refuses to run elevated.
rem ==========================================================================

set "CHECKONLY=0"
if /i "%~1"=="/check" set "CHECKONLY=1"
if /i "%~1"=="-check" set "CHECKONLY=1"
set "MISSING=0"
set "PS=%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe"
set "WNP_FALLBACK=https://github.com/keifufu/WebNowPlaying-Rainmeter/releases/download/2.0.7/WebNowPlaying-x64.dll"

echo.
echo  Spotify Neon Lyrics - prerequisites check
echo  =========================================
if "%CHECKONLY%"=="1" echo  (check only - nothing will be installed)
echo.

rem ---- administrator? -------------------------------------------------------
net session >nul 2>&1
if not errorlevel 1 (
  echo  [WARN] Running as administrator. Spotify and Spicetify must be installed as
  echo      a normal user. Close this window and double-click the file instead.
  echo.
)

rem ---- winget ---------------------------------------------------------------
set "HAVE_WINGET=0"
where winget >nul 2>&1 && set "HAVE_WINGET=1"
if "%HAVE_WINGET%"=="1" (
  echo  [OK] winget
) else (
  echo  [--] winget not found - installs will open download pages instead.
  echo       Get it from the Microsoft Store: "App Installer".
)

rem ---- curl -----------------------------------------------------------------
if exist "%SystemRoot%\System32\curl.exe" (
  echo  [OK] curl.exe  ^(used to fetch lyrics^)
) else (
  echo  [NO] curl.exe missing - it ships with Windows 10 1803 and newer.
  echo       Update Windows; the skin cannot fetch lyrics without it.
  set "MISSING=1"
)

rem ---- 1. Rainmeter ---------------------------------------------------------
call :FindRainmeter
if defined RMEXE (
  call :FileVersion "!RMEXE!" RMVER
  call :AtLeast "!RMVER!" 4 5 RMOK
  if "!RMOK!"=="1" (
    echo  [OK] Rainmeter !RMVER!  ^(!RMDIR!^)
  ) else (
    echo  [NO] Rainmeter !RMVER! is too old - 4.5 or newer is needed.
    set "MISSING=1"
    call :Offer "Update Rainmeter" RMDO
    if "!RMDO!"=="1" call :Winget Rainmeter.Rainmeter "https://www.rainmeter.net/"
  )
) else (
  echo  [NO] Rainmeter not found.
  set "MISSING=1"
  call :Offer "Install Rainmeter" RMDO
  if "!RMDO!"=="1" (
    call :Winget Rainmeter.Rainmeter "https://www.rainmeter.net/"
    call :FindRainmeter
  )
)

rem ---- 2. WebNowPlaying plugin ----------------------------------------------
set "WNP="
if exist "%APPDATA%\Rainmeter\Plugins\WebNowPlaying.dll" set "WNP=%APPDATA%\Rainmeter\Plugins\WebNowPlaying.dll"
if not defined WNP if defined RMDIR if exist "!RMDIR!\Plugins\WebNowPlaying.dll" set "WNP=!RMDIR!\Plugins\WebNowPlaying.dll"
if defined WNP (
  call :FileVersion "!WNP!" WNPVER
  echo  [OK] WebNowPlaying plugin !WNPVER!
) else (
  echo  [NO] WebNowPlaying plugin not found  ^(Rainmeter plugin that reads the song^).
  set "MISSING=1"
  call :Offer "Download the WebNowPlaying plugin from GitHub" WDO
  if "!WDO!"=="1" call :InstallWnp
)

rem ---- 3. Spotify Desktop ---------------------------------------------------
set "SPOTIFY_STORE=0"
"%PS%" -NoProfile -Command "if (Get-AppxPackage *SpotifyMusic*) { exit 7 }" >nul 2>&1
if "%ERRORLEVEL%"=="7" set "SPOTIFY_STORE=1"
if exist "%APPDATA%\Spotify\Spotify.exe" (
  echo  [OK] Spotify Desktop
) else if "%SPOTIFY_STORE%"=="1" (
  echo  [WARN] Spotify is the Microsoft Store version. Spicetify works best with the
  echo      normal desktop version: uninstall the Store one, then run this again.
) else (
  echo  [NO] Spotify Desktop not found.
  set "MISSING=1"
  call :Offer "Install Spotify Desktop" SDO
  if "!SDO!"=="1" call :Winget Spotify.Spotify "https://www.spotify.com/download/windows/"
)

rem ---- 4. Spicetify + webnowplaying.js --------------------------------------
call :FindSpicetify
if defined SPICE (
  call :SpiceHasWnp
  if "!WNPEXT!"=="1" (
    echo  [OK] Spicetify with webnowplaying.js
  ) else (
    echo  [WARN] Spicetify is installed but the webnowplaying.js extension is off.
    echo      Skip this if the lyrics already follow your Spotify songs.
    call :Offer "Turn on webnowplaying.js and re-apply Spicetify" EDO
    if "!EDO!"=="1" call :EnableWnpExt
  )
) else (
  echo  [NO] Spicetify not found  ^(sends Spotify's song to WebNowPlaying^).
  set "MISSING=1"
  call :Offer "Install Spicetify and turn on webnowplaying.js" PDO
  if "!PDO!"=="1" (
    call :Winget Spicetify.Spicetify "https://spicetify.app/docs/getting-started"
    call :FindSpicetify
    if defined SPICE call :EnableWnpExt
  )
)

rem ---- 5. the skin itself ---------------------------------------------------
set "SKIN=%USERPROFILE%\Documents\Rainmeter\Skins\SpotifyNeonLyrics\Main.ini"
if exist "%SKIN%" (
  echo  [OK] Spotify Neon Lyrics skin is installed
) else (
  set "PKG="
  for /f "delims=" %%F in ('dir /b /o:n "%~dp0releases\SpotifyNeonLyrics_*.rmskin" 2^>nul') do set "PKG=%~dp0releases\%%F"
  if defined PKG (
    echo  [--] Skin not installed yet. Installer found: !PKG!
    call :Offer "Open the skin installer" KDO
    if "!KDO!"=="1" start "" "!PKG!"
  ) else (
    echo  [--] Skin not installed yet. Download the .rmskin from the releases page
    echo       and double-click it.
  )
)

echo.
if "%MISSING%"=="0" (
  echo  All set. Start Spotify, play a song, and load SpotifyNeonLyrics\Main.ini.
) else if "%CHECKONLY%"=="1" (
  echo  Something is missing. Run this file again without /check to install it.
) else (
  echo  Done. If something was installed, restart Rainmeter and Spotify once.
)
echo.
pause
exit /b 0


rem ==========================================================================
rem  helpers
rem ==========================================================================

:Offer  <text> <outvar>
rem Asks Y/N unless /check was given. Sets outvar to 1 for yes.
set "%~2=0"
if "%CHECKONLY%"=="1" exit /b 0
choice /c YN /n /m "       %~1? [Y/N] "
if not errorlevel 2 set "%~2=1"
exit /b 0

:Winget  <id> <fallback-url>
if "%HAVE_WINGET%"=="1" (
  echo       Installing %~1 with winget...
  winget install -e --id %~1 --accept-package-agreements --accept-source-agreements
  if errorlevel 1 echo       [WARN] winget reported a problem. Opening the download page instead.& start "" "%~2"
) else (
  start "" "%~2"
  echo       Opened %~2 - install it, then run this file again.
)
exit /b 0

:FindRainmeter
set "RMDIR=" & set "RMEXE="
for %%K in ("HKLM\SOFTWARE\WOW6432Node\Rainmeter" "HKLM\SOFTWARE\Rainmeter") do (
  if not defined RMDIR for /f "tokens=2,*" %%a in ('reg query %%K /ve 2^>nul ^| find "REG_SZ"') do set "RMDIR=%%b"
)
if not defined RMDIR if exist "%ProgramFiles%\Rainmeter\Rainmeter.exe" set "RMDIR=%ProgramFiles%\Rainmeter"
if defined RMDIR if exist "%RMDIR%\Rainmeter.exe" set "RMEXE=%RMDIR%\Rainmeter.exe"
exit /b 0

:FindSpicetify
set "SPICE="
for /f "delims=" %%p in ('where spicetify 2^>nul') do if not defined SPICE set "SPICE=%%p"
if not defined SPICE if exist "%LOCALAPPDATA%\spicetify\spicetify.exe" set "SPICE=%LOCALAPPDATA%\spicetify\spicetify.exe"
if not defined SPICE if exist "%LOCALAPPDATA%\Microsoft\WinGet\Links\spicetify.exe" set "SPICE=%LOCALAPPDATA%\Microsoft\WinGet\Links\spicetify.exe"
exit /b 0

:SpiceHasWnp
set "WNPEXT=0"
"%SPICE%" config extensions 2>nul | find /i "webnowplaying" >nul && set "WNPEXT=1"
exit /b 0

:EnableWnpExt
echo       Turning on webnowplaying.js ^(Spotify will restart^)...
"%SPICE%" config extensions webnowplaying.js
"%SPICE%" apply
if errorlevel 1 (
  echo       First-time setup: backing up Spotify, then applying...
  "%SPICE%" backup apply
)
if errorlevel 1 echo       [WARN] Spicetify failed. Open Spotify once, close it, and run this again.
exit /b 0

:InstallWnp
rem Latest x64 DLL from the official releases (falls back to 2.0.7).
set "WNP_OUT=%APPDATA%\Rainmeter\Plugins\WebNowPlaying.dll"
if not exist "%APPDATA%\Rainmeter\Plugins" mkdir "%APPDATA%\Rainmeter\Plugins"
echo       Downloading WebNowPlaying plugin...
"%PS%" -NoProfile -ExecutionPolicy Bypass -Command ^
  "$ErrorActionPreference='Stop'; [Net.ServicePointManager]::SecurityProtocol='Tls12';" ^
  "$u=$env:WNP_FALLBACK; try { $r=Invoke-RestMethod 'https://api.github.com/repos/keifufu/WebNowPlaying-Rainmeter/releases/latest' -Headers @{'User-Agent'='SpotifyNeonLyrics-setup'};" ^
  "$a=$r.assets | Where-Object { $_.name -eq 'WebNowPlaying-x64.dll' } | Select-Object -First 1; if ($a) { $u=$a.browser_download_url } } catch {}" ^
  "Write-Host ('       ' + $u); Invoke-WebRequest $u -OutFile $env:WNP_OUT -UseBasicParsing"
if errorlevel 1 (
  echo       [WARN] Download failed. Get it manually: https://github.com/keifufu/WebNowPlaying-Rainmeter/releases/latest
) else (
  echo       Installed to %WNP_OUT% - restart Rainmeter to load it.
)
exit /b 0

:FileVersion  <file> <outvar>
set "%~2=?"
for /f "delims=" %%v in ('call "%PS%" -NoProfile -Command "(Get-Item -LiteralPath '%~1').VersionInfo.FileVersion" 2^>nul') do set "%~2=%%v"
exit /b 0

:AtLeast  <version> <major> <minor> <outvar>
set "%~4=0"
if "%~1"=="?" set "%~4=1"& exit /b 0
for /f "tokens=1,2 delims=." %%a in ("%~1") do (
  if %%a GTR %~2 set "%~4=1"
  if %%a EQU %~2 if %%b GEQ %~3 set "%~4=1"
)
exit /b 0
