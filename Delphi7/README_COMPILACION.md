# Proyecto Delphi 7 - SFTP Tester

## Descripción

Aplicación de pruebas completa para validar todas las funcionalidades de la DLL SFTP Connector desarrollada en Python. Compatible con **Delphi 7** y aplicaciones legacy de 32-bit.

## Archivos del Proyecto

### Archivos Principales
- **`SFTPTester.dpr`** - Archivo del proyecto principal
- **`MainForm.pas`** - Código del formulario principal
- **`MainForm.dfm`** - Diseño visual del formulario
- **`SFTPConnector.pas`** - Interfaz para comunicación con la DLL
- **`TestConfig.pas`** - Configuración y utilidades de prueba

### Archivos de Recursos
- **`SFTPTester.res`** - Archivo de recursos compilado
- **`SFTPTester.rc`** - Archivo fuente de recursos (opcional)
- **`SFTPTester.manifest`** - Manifiesto para compatibilidad Windows XP+

### Archivos de Utilidad
- **`compile_project.bat`** - Script de compilación automática
- **`README_COMPILACION.md`** - Este archivo
- **`README_PRUEBAS.md`** - Documentación de pruebas

## Requisitos del Sistema

### Software Necesario
- **Borland Delphi 7** (Enterprise, Professional o Personal)
- **Windows XP** o superior (32-bit o 64-bit)
- **DLL SFTP Connector** (`sftp_connector.dll`)

### Hardware Mínimo
- Procesador: Pentium III 450 MHz o superior
- RAM: 128 MB mínimo (256 MB recomendado)
- Espacio en disco: 10 MB para la aplicación

## Compilación del Proyecto

### Opción 1: Compilación Automática (Recomendada)

```batch
# Ejecutar desde el directorio Delphi7
compile_project.bat
```

El script busca automáticamente Delphi 7 en las ubicaciones estándar:
- `C:\Program Files\Borland\Delphi7\Bin\dcc32.exe`
- `C:\Program Files (x86)\Borland\Delphi7\Bin\dcc32.exe`

### Opción 2: Compilación Manual con IDE

1. **Abrir Delphi 7**
2. **File > Open Project** → Seleccionar `SFTPTester.dpr`
3. **Project > Build SFTPTester** (Ctrl+F9)
4. El ejecutable se generará en el mismo directorio

### Opción 3: Compilación por Línea de Comandos

```batch
# Navegar al directorio del proyecto
cd "C:\Proyectos\Python\DLLConectorSFTP\Delphi7"

# Compilar (ajustar ruta según su instalación)
"C:\Program Files\Borland\Delphi7\Bin\dcc32.exe" -B -CC -Q SFTPTester.dpr
```

## Configuración Post-Compilación

### 1. Copiar la DLL

La aplicación requiere `sftp_connector.dll` en el mismo directorio:

```batch
# Copiar DLL desde el directorio de compilación Python
copy "..\build\dll\sftp_connector.dll" .

# Verificar que la DLL esté presente
dir sftp_connector.dll
```

### 2. Estructura de Archivos Final

```
Delphi7/
├── SFTPTester.exe          ← Ejecutable compilado
├── sftp_connector.dll      ← DLL Python (requerida)
├── SFTPTester.dpr          ← Archivo del proyecto
├── MainForm.pas/.dfm       ← Formulario principal  
├── SFTPConnector.pas       ← Interfaz DLL
├── TestConfig.pas          ← Configuración
└── README_*.md             ← Documentación
```

## Ejecución y Pruebas

### Primera Ejecución

1. **Iniciar la aplicación**
   ```batch
   SFTPTester.exe
   ```

2. **Verificar carga de DLL**
   - Al iniciar, la aplicación verifica automáticamente la DLL
   - Mensaje de confirmación en el log: "DLL SFTP Connector cargada correctamente"
   - Si hay error: "ERROR: DLL SFTP Connector no disponible"

### Configuración de Conexión

**Servidor de Pruebas Predeterminado:**
- Servidor: `test.rebex.net`
- Puerto: `22`
- Usuario: `demo`
- Contraseña: `password`
- Timeout: `30 segundos`

### Operaciones Disponibles

#### Conexión SFTP
- ✅ Establecer conexión
- ✅ Cerrar conexión  
- ✅ Verificar estado de conexión
- ✅ Detección automática de desconexión

#### Navegación de Directorios
- ✅ Obtener directorio actual
- ✅ Cambiar directorio
- ✅ Listar contenido de directorio
- ✅ Navegación con doble-clic

#### Transferencia de Archivos
- ✅ Subir archivos (local → remoto)
- ✅ Descargar archivos (remoto → local)
- ✅ Explorador de archivos integrado
- ✅ Validación de rutas y existencia

#### Gestión de Archivos/Directorios
- ✅ Crear directorios remotos
- ✅ Eliminar archivos remotos
- ✅ Eliminar directorios remotos
- ✅ Renombrar archivos/directorios
- ✅ Verificar existencia de archivos
- ✅ Obtener información de archivos

#### Utilidades y Debugging
- ✅ Log completo de operaciones
- ✅ Manejo de errores de la DLL
- ✅ Información de versión
- ✅ Suite de pruebas automatizada
- ✅ Exportar/importar configuración

## Solución de Problemas

### Error: "DLL SFTP Connector no disponible"

**Posibles causas:**
1. `sftp_connector.dll` no está en el directorio del ejecutable
2. La DLL está corrupta o es incompatible
3. Faltan dependencias de Python/librerías

**Soluciones:**
```batch
# 1. Verificar presencia de DLL
dir sftp_connector.dll

# 2. Recompilar DLL desde Python
cd ..\
python scripts\build_dll.py

# 3. Copiar DLL actualizada
copy "build\dll\sftp_connector.dll" "Delphi7\"
```

### Error de Compilación: "File not found"

**Archivos requeridos para compilación:**
- `SFTPTester.dpr` ✓
- `MainForm.pas` ✓  
- `MainForm.dfm` ✓
- `SFTPConnector.pas` ✓
- `TestConfig.pas` ✓
- `SFTPTester.res` ✓

**Regenerar archivos faltantes:**
```batch
# Ejecutar desde directorio raíz del proyecto Python
python -c "
import os
if not os.path.exists('Delphi7/MainForm.dfm'):
    print('ERROR: Archivos DFM faltantes')
    print('Ejecute el script de corrección de archivos')
"
```

### Error de Conexión SFTP

**Verificaciones:**
1. **Conectividad de red:** `ping test.rebex.net`
2. **Puerto SFTP:** `telnet test.rebex.net 22`
3. **Credenciales:** Verificar usuario/contraseña
4. **Timeout:** Aumentar tiempo de espera
5. **Firewall:** Revisar bloqueos de puerto 22

### Problemas de Compatibilidad Windows

**Windows XP/Vista:**
- Incluido `SFTPTester.manifest` para compatibilidad
- Requiere Visual C++ Redistributables
- Posible necesidad de .NET Framework 2.0+

**Windows 10/11:**
- Puede requerir ejecutar como administrador
- Verificar Windows Defender/antivirus
- Modo compatibilidad: "Windows XP SP3"

## Características Avanzadas

### Suite de Pruebas Automatizada

Acceso vía **Herramientas > Ejecutar Todas las Pruebas**:

1. **Pruebas Básicas:** Conectividad, navegación, listados
2. **Pruebas de Archivos:** Subida, descarga, gestión
3. **Pruebas de Errores:** Manejo de fallos, recuperación

### Configuración Personalizada

**Guardar/Cargar configuración:**
- **Herramientas > Guardar Configuración:** Exporta a archivo .ini
- **Herramientas > Cargar Configuración:** Importa configuración

**Archivo de configuración ejemplo (`sftp_config.ini`):**
```ini
[Connection]
Server=mi.servidor.com
Port=22
Username=miusuario
Password=mipassword
Timeout=45

[Files]
LocalTestFile=mi_archivo_prueba.txt
RemoteTestFile=archivo_remoto.txt
TestDirectory=directorio_pruebas

[Interface]  
LogMaxLines=2000
```

### Logging Avanzado

**Tipos de mensajes:**
- `INFO`: Operaciones normales
- `SUCCESS`: Operaciones exitosas  
- `WARNING`: Advertencias no críticas
- `ERROR`: Errores operacionales
- `DEBUG`: Información técnica detallada

**Exportar logs:**
- **Información > Guardar Log:** Exporta a archivo .txt con timestamp
- Formato: `sftp_log_YYYYMMDD_HHMMSS.txt`

## Integración en Aplicaciones Legacy

### Uso como Referencia

Este proyecto sirve como **ejemplo completo** para integrar la DLL SFTP en aplicaciones Delphi 7 existentes:

1. **Copiar `SFTPConnector.pas`** a su proyecto
2. **Incluir en uses:** `SFTPConnector` 
3. **Llamar funciones DLL:** Como se muestra en `MainForm.pas`
4. **Manejo de errores:** Usar `GetLastError()` y `SafeCopyDllString()`

### Ejemplo de Integración Básica

```pascal
// En su formulario/unit
uses SFTPConnector;

// Conectar
if DllResultToBool(EstablishConnection(
    PAnsiChar(AnsiString('test.rebex.net')), 22, 
    PAnsiChar(AnsiString('demo')), 
    PAnsiChar(AnsiString('password')), 30)) then
begin
    ShowMessage('Conectado exitosamente');
end;

// Subir archivo
if DllResultToBool(UploadFile(
    PAnsiChar(AnsiString('C:\mi_archivo.txt')),
    PAnsiChar(AnsiString('archivo_remoto.txt')))) then
begin
    ShowMessage('Archivo subido');
end;

// Cerrar conexión
CloseConnection();
```

## Documentación Adicional

- **`README_PRUEBAS.md`**: Guía detallada de testing
- **`../README.md`**: Documentación general del proyecto
- **`../src/`**: Código fuente Python de la DLL

## Soporte y Contacto

Este proyecto es parte del **DLL SFTP Connector** desarrollado en Python para compatibilidad con aplicaciones Delphi 7 legacy.

**Versión:** 1.0.0  
**Compatibilidad:** Delphi 7, Windows XP+, 32-bit  
**Última actualización:** Octubre 2025