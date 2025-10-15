@echo off
echo ===============================================
echo Verificando Sintaxis - Proyecto Delphi 7  
echo ===============================================
echo.

REM Verificar archivos requeridos
echo Verificando archivos requeridos...
if not exist "SFTPTester.dpr" (
    echo ERROR: Falta SFTPTester.dpr
    goto :error
)
if not exist "MainForm.pas" (
    echo ERROR: Falta MainForm.pas  
    goto :error
)
if not exist "MainForm.dfm" (
    echo ERROR: Falta MainForm.dfm
    goto :error
)
if not exist "SFTPConnector.pas" (
    echo ERROR: Falta SFTPConnector.pas
    goto :error  
)
if not exist "TestConfig.pas" (
    echo ERROR: Falta TestConfig.pas
    goto :error
)
if not exist "SFTPTester.res" (
    echo ERROR: Falta SFTPTester.res
    goto :error
)

echo ✓ Todos los archivos requeridos están presentes
echo.

REM Verificar contenido básico
echo Verificando contenido de archivos...

findstr /C:"unit MainForm" MainForm.pas >nul
if %ERRORLEVEL% neq 0 (
    echo ERROR: MainForm.pas no contiene declaración de unidad válida
    goto :error
)

findstr /C:"unit SFTPConnector" SFTPConnector.pas >nul
if %ERRORLEVEL% neq 0 (
    echo ERROR: SFTPConnector.pas no contiene declaración de unidad válida  
    goto :error
)

findstr /C:"unit TestConfig" TestConfig.pas >nul
if %ERRORLEVEL% neq 0 (
    echo ERROR: TestConfig.pas no contiene declaración de unidad válida
    goto :error
)

echo ✓ Declaraciones de unidades correctas
echo.

REM Verificar referencias problemáticas
echo Verificando compatibilidad con Delphi 7...

findstr /C:"JSON" MainForm.pas >nul
if %ERRORLEVEL% equ 0 (
    echo WARNING: Posible referencia a unidad JSON no disponible en Delphi 7
)

findstr /C:"DateUtils" MainForm.pas >nul  
if %ERRORLEVEL% equ 0 (
    echo WARNING: Posible referencia a unidad DateUtils no disponible en Delphi 7
)

findstr /C:"StrUtils" MainForm.pas >nul
if %ERRORLEVEL% equ 0 (
    echo WARNING: Posible referencia a unidad StrUtils no disponible en Delphi 7  
)

echo ✓ Verificación de compatibilidad completada
echo.

REM Buscar Delphi 7 y intentar compilación de sintaxis
echo Buscando Delphi 7...
if exist "C:\Program Files\Borland\Delphi7\Bin\dcc32.exe" (
    set DELPHI_PATH=C:\Program Files\Borland\Delphi7\Bin\dcc32.exe
    goto :found_delphi
)
if exist "C:\Program Files (x86)\Borland\Delphi7\Bin\dcc32.exe" (
    set DELPHI_PATH=C:\Program Files (x86)\Borland\Delphi7\Bin\dcc32.exe  
    goto :found_delphi
)

echo WARNING: Delphi 7 no encontrado en ubicaciones estándar
echo No se puede verificar compilación automática
goto :manual_verification

:found_delphi
echo ✓ Delphi 7 encontrado: %DELPHI_PATH%
echo.
echo Verificando compilación de sintaxis...
echo.

REM Intentar compilación de sintaxis únicamente
"%DELPHI_PATH%" -$D- -$L- -$Y- -v -VN -B -Q SFTPTester.dpr 2>compile_errors.txt

if %ERRORLEVEL% equ 0 (
    echo ✓ SINTAXIS CORRECTA: El proyecto compila sin errores
    if exist "SFTPTester.exe" del "SFTPTester.exe" >nul 2>&1
    if exist "compile_errors.txt" del "compile_errors.txt" >nul 2>&1
    goto :success
) else (
    echo ✗ ERRORES DE SINTAXIS ENCONTRADOS:
    echo.
    if exist "compile_errors.txt" (
        type compile_errors.txt
        del "compile_errors.txt" >nul 2>&1
    )
    goto :error
)

:manual_verification
echo ===============================================  
echo VERIFICACIÓN MANUAL REQUERIDA
echo ===============================================
echo.
echo Para verificar manualmente:
echo 1. Abra Delphi 7
echo 2. File ^> Open Project ^> SFTPTester.dpr
echo 3. Project ^> Build All (Ctrl+F9)
echo 4. Revise cualquier error de compilación
echo.
goto :end

:success
echo ===============================================
echo ✓ VERIFICACIÓN EXITOSA  
echo ===============================================
echo El proyecto está listo para compilación
echo Todos los archivos están presentes y la sintaxis es correcta
echo.
echo Para compilar completamente:
echo - Ejecute: compile_project.bat
echo - O use Delphi 7 IDE
echo.
goto :end

:error
echo ===============================================
echo ✗ ERRORES ENCONTRADOS
echo ===============================================  
echo Corrija los errores mostrados arriba antes de compilar
echo.

:end
if exist "*.dcu" del "*.dcu" >nul 2>&1
if exist "*.~*" del "*.~*" >nul 2>&1
pause