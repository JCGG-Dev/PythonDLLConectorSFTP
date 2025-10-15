@echo off
REM Script de compilación para el proyecto SFTP Tester
REM Compatible con Delphi 7

echo ===============================================
echo Compilando Proyecto SFTP Tester - Delphi 7
echo ===============================================

REM Verificar si existe Delphi 7
if exist "C:\Program Files\Borland\Delphi7\Bin\dcc32.exe" goto :compile_with_delphi
if exist "C:\Program Files (x86)\Borland\Delphi7\Bin\dcc32.exe" goto :compile_with_delphi_x86

echo ERROR: No se encontró Delphi 7 en las ubicaciones estándar.
echo Por favor, verifique la instalación de Delphi 7.
echo.
echo Ubicaciones buscadas:
echo - C:\Program Files\Borland\Delphi7\Bin\dcc32.exe
echo - C:\Program Files (x86)\Borland\Delphi7\Bin\dcc32.exe
echo.
echo Para compilar manualmente:
echo 1. Abra SFTPTester.dpr en Delphi 7
echo 2. Presione F9 o use Build ^> Build All
echo.
pause
goto :end

:compile_with_delphi
set DELPHI_PATH=C:\Program Files\Borland\Delphi7\Bin
goto :do_compile

:compile_with_delphi_x86
set DELPHI_PATH=C:\Program Files (x86)\Borland\Delphi7\Bin
goto :do_compile

:do_compile
echo Usando Delphi 7 en: %DELPHI_PATH%
echo.

REM Compilar el proyecto
"%DELPHI_PATH%\dcc32.exe" -B -CC -Q SFTPTester.dpr

if %ERRORLEVEL% == 0 (
    echo.
    echo ===============================================
    echo COMPILACIÓN EXITOSA
    echo ===============================================
    echo El ejecutable SFTPTester.exe ha sido creado.
    echo.
    echo NOTAS IMPORTANTES:
    echo 1. Copie sftp_connector.dll al directorio del ejecutable
    echo 2. La DLL está en: ..\build\dll\sftp_connector.dll
    echo.
    echo Para probar la aplicación:
    echo 1. Copie la DLL: copy "..\build\dll\sftp_connector.dll" .
    echo 2. Ejecute: SFTPTester.exe
) else (
    echo.
    echo ===============================================
    echo ERROR EN LA COMPILACIÓN
    echo ===============================================
    echo Revise los errores mostrados arriba.
    echo.
    echo Posibles soluciones:
    echo 1. Verifique que todos los archivos .pas estén presentes
    echo 2. Abra el proyecto en Delphi 7 IDE para más detalles
    echo 3. Verifique que no haya errores de sintaxis
)

echo.
pause

:end