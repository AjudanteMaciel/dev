@echo off
setlocal EnableDelayedExpansion

REM Usa a pasta onde este script está, independentemente do usuário ou disco.
set "targetPath=%~dp0"
set "iconPath=%targetPath%workspace\icons"

REM Itera pelas pastas em dev
for /d %%D in ("%targetPath%*") do (
    set "folderName=%%~nxD"
    set "iconFile=%iconPath%\!folderName!.ico"

    if exist "!iconFile!" (
        set "relativeIcon=..\workspace\icons\!folderName!.ico"
        if /i "!folderName!"=="workspace" set "relativeIcon=icons\workspace.ico"
        attrib -h "%%D\desktop.ini" 2>nul
        echo [.ShellClassInfo] > "%%D\desktop.ini"
        echo IconResource=!relativeIcon!,0 >> "%%D\desktop.ini"
        attrib +h "%%D\desktop.ini"
        attrib +s "%%D"

        echo Ícone '!folderName!.ico' aplicado em '%%D'
    ) else (
        echo Nenhum ícone correspondente para '%%D'
    )
)

echo Finalizado.
pause
