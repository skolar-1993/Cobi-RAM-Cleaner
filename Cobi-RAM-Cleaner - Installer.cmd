


md %AppData%\Cobi-RAM-Cleaner

SCHTASKS /Create /TN "Cobi-RAM-Cleaner" /sc once /st 00:00 /TR "%%AppData%%\Cobi-RAM-Cleaner\minimized.cmd" /RU %username% /RL HIGHEST /f >NUL










REM Datei erzeugen, die alle Tasks mit Ausnahme einiger systemrelevanter EXE-Prozesse zusammenstellt

echo @echo off > %AppData%\Cobi-RAM-Cleaner\1.cmd
echo tasklist /FI "IMAGENAME ne explorer.exe" /FI "IMAGENAME ne csrss.exe" /FI "IMAGENAME ne dwm.exe" /FI "IMAGENAME ne NVDisplay.Container.exe" /FI "IMAGENAME ne taskhostw.exe" /FI "IMAGENAME ne igfxEM.exe" /FI "IMAGENAME ne dllhost.exe" /FI "IMAGENAME ne ctfmon.exe" /FI "IMAGENAME ne RuntimeBroker.exe" /FI "IMAGENAME ne sihost.exe" /FI "IMAGENAME ne svchost.exe" /FI "STATUS eq running"^>%%AppData%%\Cobi-RAM-Cleaner\tasklist.txt >> %AppData%\Cobi-RAM-Cleaner\1.cmd



echo for /f "tokens=1" %%%%a in (%%AppData%%\Cobi-RAM-Cleaner\tasklist.txt) do echo %%%%a ^>^> %%AppData%%\Cobi-RAM-Cleaner\exenames.txt >> %AppData%\Cobi-RAM-Cleaner\1.cmd

echo. >> %AppData%\Cobi-RAM-Cleaner\1.cmd
echo. >> %AppData%\Cobi-RAM-Cleaner\1.cmd
echo. >> %AppData%\Cobi-RAM-Cleaner\1.cmd

echo del %%AppData%%\Cobi-RAM-Cleaner\LeerzeichenloseListe.txt >> %AppData%\Cobi-RAM-Cleaner \1.cmd
echo %%AppData%%\Cobi-RAM-Cleaner\2.cmd>>%AppData%\Cobi-RAM-Cleaner\1.cmd















REM Das Ganze von oben von Leerzeichen befreien, damit taskkill den Prozess einer jeden Zeile beenden kann

echo @echo off>%AppData%\Cobi-RAM-Cleaner\2.cmd
echo setlocal enabledelayedexpansion>>%AppData%\Cobi-RAM-Cleaner\2.cmd
echo.>>%AppData%\Cobi-RAM-Cleaner\2.cmd
echo set inputfile=%%AppData%%\Cobi-RAM-Cleaner\exenames.txt>>%AppData%\Cobi-RAM-Cleaner\2.cmd
echo set outputfile=%%AppData%%\Cobi-RAM-Cleaner\LeerzeichenloseListe.txt>>%AppData%\Cobi-RAM-Cleaner\2.cmd
echo.>>%AppData%\Cobi-RAM-Cleaner\2.cmd
echo (for ^/f "delims=" %%%%a in ^('type "%%inputfile%%"'^) do ^(>>%AppData%\Cobi-RAM-Cleaner\2.cmd
echo     set "line=%%%%a">>%AppData%\Cobi-RAM-Cleaner\2.cmd
echo     set "line=!line: =!">>%AppData%\Cobi-RAM-Cleaner\2.cmd
echo     echo !line!>>%AppData%\Cobi-RAM-Cleaner\2.cmd
echo ^)^)^>"%%outputfile%%">>%AppData%\Cobi-RAM-Cleaner\2.cmd
echo.>>%AppData%\Cobi-RAM-Cleaner\2.cmd
echo.>>%AppData%\Cobi-RAM-Cleaner\2.cmd
echo del %%AppData%%\Cobi-RAM-Cleaner\exenames.txt>>%AppData%\Cobi-RAM-Cleaner\2.cmd

echo %%AppData%%\Cobi-RAM-Cleaner\3.cmd>>%AppData%\Cobi-RAM-Cleaner\2.cmd









REM Nun geht es an das Beenden


echo @echo off>%AppData%\Cobi-RAM-Cleaner\3.cmd
echo.>>%AppData%\Cobi-RAM-Cleaner\3.cmd
echo for ^/f "tokens=*" %%%%a in ^('type "%%AppData%%\Cobi-RAM-Cleaner\LeerzeichenloseListe.txt"') do ^(>>%AppData%\Cobi-RAM-Cleaner\3.cmd
echo     taskkill ^/im "%%%%a" ^/f>>%AppData%\Cobi-RAM-Cleaner\3.cmd
echo ^)>>%AppData%\Cobi-RAM-Cleaner\3.cmd









REM Hilfs-File erstellen, das dem minimierten Batch-Aufruf dient


echo @echo off>%AppData%\Cobi-RAM-Cleaner\minimized.cmd

echo start ^/min %%AppData%%\Cobi-RAM-Cleaner\1.cmd>>%AppData%\Cobi-RAM-Cleaner\minimized.cmd


















REM Desktop-Verknüpfung erstellen, um auf das UAC-freie Alles-beenden-Tool (minimized) zuzugreifen




echo Set Shell = CreateObject("WScript.Shell") > %temp%\lnk.vbs
echo DesktopPath = Shell.SpecialFolders("Desktop") >> %temp%\lnk.vbs
echo Set link = Shell.CreateShortcut(DesktopPath ^& "\Cobi-RAM-Cleaner.lnk") >> %temp%\lnk.vbs
echo link.Description = "Beendet alle gestarteten Programme, bis auf essenzielle OS-Bestandteile" >> %temp%\lnk.vbs
echo link.TargetPath = "%systemdrive%\windows\system32\schtasks.exe" >> %temp%\lnk.vbs
echo link.Arguments = "/RUN /TN Cobi-RAM-Cleaner" >> %temp%\lnk.vbs
echo link.IconLocation = "%systemroot%\system32\wpr.exe" >> %temp%\lnk.vbs
echo link.Save >> %temp%\lnk.vbs

call %temp%\lnk.vbs
del %temp%\lnk.vbs








REM ---
REM UAC-Freiheit /// Auch im Notebook-Akkubetrieb soll das Skript ausführbar sein
REM Aufgabe einlesen, um sie bearbeitbar zu machen
schtasks /query /xml /tn "\Cobi-RAM-Cleaner" > "%AppData%\Cobi-RAM-Cleaner\task-export.xml"




REM PowerShell-Datei erstellen, die das Tasks-XML-File einliest und das erste "true" durch "false" ersetzt, also die Batterie-Blockade aufhebt:
echo (Get-Content "$env:AppData\Cobi-RAM-Cleaner\task-export.xml"^) -replace '^(?s^)^(^<DisallowStartIfOnBatteries^>.*?)true^(.*?^</DisallowStartIfOnBatteries^>^)','$1false$2' ^| Set-Content "$env:AppData\Cobi-RAM-Cleaner\task-export.xml" > %AppData%\Cobi-RAM-Cleaner\akku-sperre-entfernen.ps1


REM Das PowerShell-Skript ausführen
PowerShell.exe -ExecutionPolicy Bypass -File %AppData%\Cobi-RAM-Cleaner\akku-sperre-entfernen.ps1


REM fertige Datei wieder einlesen
schtasks.exe /Create /XML %AppData%\Cobi-RAM-Cleaner\task-export.xml /tn "Cobi-RAM-Cleaner" /f






































