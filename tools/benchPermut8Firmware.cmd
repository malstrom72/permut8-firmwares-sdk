@ECHO OFF
SETLOCAL ENABLEEXTENSIONS ENABLEDELAYEDEXPANSION
REM Time one compiled Permut8 firmware in the SDK's test host, to compare two versions of its code.
REM See benchPermut8Firmware.sh for what the number means and what it does not.
REM Usage: tools\benchPermut8Firmware.cmd <firmware.gazl> [--set <knob>=<value>]...

IF "%~1"=="" GOTO usage
IF NOT EXIST "%~1" GOTO usage
SET "FW=%~f1"
SET "TOOLS=%~dp0"
SET "WORK=%TEMP%\permut8-bench-%RANDOM%%RANDOM%"
MKDIR "%WORK%" || EXIT /B 1

REM Auto-flags: a firmware that ships its own libm, or a global colliding with a built-in native name.
SET EXTRA=
FINDSTR /R /C:"^[ 	]*sqrt:" /C:"^[ 	]*log:" /C:"^[ 	]*atan2:" "%FW%" >NUL 2>&1 && SET EXTRA=--no-libm
FOR %%N IN (input print printInt printFloat printLF exit) DO (
	FINDSTR /R /C:"^%%N:" "%FW%" >NUL 2>&1 && SET EXTRA=!EXTRA! --no-native=%%N
)

REM The arguments are passed on as they are: %%1, %%2 and so on would split --set <knob>=<value> at the "=".
SET CODE=1
"%TOOLS%bin\NuXJS.exe" "%TOOLS%permut8Host.nuxjs.js" --out "%WORK%\firmware.gazl" %* >"%WORK%\log.txt" 2>&1 || GOTO failed
"%TOOLS%bin\NuXJS.exe" "%TOOLS%permut8Host.nuxjs.js" --out "%WORK%\baseline.gazl" %* --baseline >"%WORK%\log.txt" 2>&1 || GOTO failed
IF NOT DEFINED GAZLCMD SET "GAZLCMD=%TOOLS%bin\GAZLCmd.exe"
SET "FORWARD=--forward=yield:yield_,read:read_,write:write_,trace:trace_"
"%GAZLCMD%" "%WORK%\firmware.gazl" hostMain "%FORWARD%" %EXTRA% --bench=25 >"%WORK%\firmware.txt" 2>"%WORK%\log.txt" || GOTO failed
"%GAZLCMD%" "%WORK%\baseline.gazl" hostMain "%FORWARD%" --bench=25 >"%WORK%\baseline.txt" 2>NUL || GOTO done
"%TOOLS%bin\NuXJS.exe" "%TOOLS%benchPermut8Firmware.nuxjs.js" "%WORK%\firmware.txt" "%WORK%\baseline.txt" || GOTO done
SET CODE=0
GOTO done

:failed
TYPE "%WORK%\log.txt" 1>&2

:done
RMDIR /S /Q "%WORK%" 2>NUL
EXIT /B %CODE%

:usage
ECHO usage: tools\benchPermut8Firmware.cmd ^<firmware.gazl^> [--set ^<knob^>=^<value^>]... 1>&2
EXIT /B 1
