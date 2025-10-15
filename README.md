# DLL Conector SFTP - Proyecto Python

Librería DLL desarrollada en Python que proporciona funcionalidades SFTP completas para aplicaciones legacy desarrolladas en Delphi 7.

## 📋 Tabla de Contenidos

- [Descripción](#descripción)
- [Características](#características)
- [Requisitos del Sistema](#requisitos-del-sistema)
- [Instalación](#instalación)
- [Uso](#uso)
- [API de Funciones](#api-de-funciones)
- [Aplicación de Pruebas](#aplicación-de-pruebas)
- [Compilación](#compilación)
- [Estructura del Proyecto](#estructura-del-proyecto)
- [Pruebas](#pruebas)
- [Solución de Problemas](#solución-de-problemas)
- [Contribución](#contribución)
- [Licencia](#licencia)

## Descripción

Este proyecto proporciona una DLL (Dynamic Link Library) desarrollada en Python que permite a aplicaciones legacy de Delphi 7 realizar operaciones SFTP de manera sencilla y eficiente. La DLL actúa como un puente entre las aplicaciones existentes y los servidores SFTP modernos.

### Características Principales

- 🔐 **Conexiones SFTP seguras** con autenticación por usuario/contraseña
- 📁 **Navegación completa** de directorios remotos
- ⬆️ **Subida y descarga** de archivos con manejo de errores robusto
- 🗂️ **Gestión completa** de archivos y directorios remotos
- 📊 **Información detallada** de archivos (tamaño, permisos, fechas)
- 🔍 **Verificación de existencia** de archivos y directorios
- 🛡️ **Manejo de errores** detallado con logging
- 📋 **Compatibilidad completa** con Delphi 7 (32-bit)

## Requisitos del Sistema

### Para Desarrollo

- **Python 3.8+** (recomendado 3.9 o superior)
- **Windows** (XP, 7, 8, 10, 11)
- **Visual Studio Build Tools** o **MinGW** para compilación
- **Delphi 7** para la aplicación de pruebas

### Para Uso

- **Windows** (32-bit o 64-bit)
- **Aplicación Delphi 7** como cliente
- **Acceso a red** para conexiones SFTP

## Instalación

### 1. Clonar el Repositorio

```bash
git clone <url-del-repositorio>
cd DLLConectorSFTP
```

### 2. Instalar Dependencias Python

```bash
# Crear entorno virtual (recomendado)
python -m venv venv
venv\Scripts\activate

# Instalar dependencias
pip install -r requirements.txt

# O instalar dependencias de desarrollo
pip install -e .[dev]
```

### 3. Configurar Variables de Entorno (Opcional)

El proyecto soporta configuración mediante variables de entorno:

```bash
# Copiar archivo de ejemplo
cp .env.example .env

# Editar .env con tus configuraciones
# Nota: El archivo .env está en .gitignore por seguridad
```

**Variables principales disponibles:**
- `LOG_LEVEL`: Nivel de logging (DEBUG, INFO, WARNING, ERROR)
- `DEFAULT_SFTP_SERVER`: Servidor SFTP por defecto
- `DEFAULT_SFTP_USERNAME`: Usuario SFTP por defecto
- `DEFAULT_SFTP_PASSWORD`: Contraseña SFTP por defecto
- `DEVELOPMENT_MODE`: Habilitar modo desarrollo
- `BUILD_OUTPUT_DIR`: Directorio de salida para compilación

Ver `.env.example` para lista completa de variables.

### 4. Compilar la DLL

```bash
# Ejecutar script de compilación
python scripts/build_dll.py
```

La DLL compilada se generará en `build/dll/sftp_connector.dll` (o en el directorio configurado en `BUILD_OUTPUT_DIR`).

## Uso

### Desde Delphi 7

1. **Copiar archivos necesarios:**
   - Copiar `sftp_connector.dll` a la carpeta de su aplicación
   - Incluir `SFTPConnector.pas` en su proyecto Delphi

2. **Declarar la unidad:**

```pascal
uses
  SFTPConnector;
```

3. **Ejemplo básico de uso:**

```pascal
var
  Result: Integer;
  CurrentDir: PAnsiChar;
  DirString: string;
begin
  // Verificar disponibilidad de la DLL
  if not IsDllAvailable then
  begin
    ShowMessage('DLL no disponible');
    Exit;
  end;
  
  // Establecer conexión
  Result := EstablishConnection(
    PAnsiChar('test.rebex.net'), 
    22, 
    PAnsiChar('demo'), 
    PAnsiChar('password'), 
    30
  );
  
  if DllResultToBool(Result) then
  begin
    ShowMessage('Conectado exitosamente');
    
    // Obtener directorio actual
    CurrentDir := GetCurrentDirectory();
    DirString := SafeCopyDllString(CurrentDir);
    ShowMessage('Directorio: ' + DirString);
    
    // Cerrar conexión
    CloseConnection();
  end
  else
  begin
    ShowMessage('Error de conexión');
  end;
end;
```

### Funciones Principales

#### Gestión de Conexión

```pascal
// Establecer conexión
function EstablishConnection(hostname: PAnsiChar; port: Integer; 
                           username, password: PAnsiChar; 
                           timeout: Integer): Integer;

// Cerrar conexión
function CloseConnection(): Integer;

// Verificar estado de conexión
function IsConnected(): Integer;
```

#### Navegación

```pascal
// Cambiar directorio
function ChangeDirectory(remote_path: PAnsiChar): Integer;

// Obtener directorio actual
function GetCurrentDirectory(): PAnsiChar;

// Listar archivos (retorna JSON)
function ListDirectory(remote_path: PAnsiChar): PAnsiChar;
```

#### Transferencia de Archivos

```pascal
// Subir archivo
function UploadFile(local_path, remote_path: PAnsiChar): Integer;

// Descargar archivo
function DownloadFile(remote_path, local_path: PAnsiChar): Integer;
```

#### Gestión de Archivos

```pascal
// Crear directorio
function CreateDirectory(remote_path: PAnsiChar): Integer;

// Eliminar archivo
function DeleteFile(remote_path: PAnsiChar): Integer;

// Eliminar directorio
function DeleteDirectory(remote_path: PAnsiChar): Integer;

// Renombrar/mover archivo
function RenameFile(old_path, new_path: PAnsiChar): Integer;
```

#### Información

```pascal
// Verificar existencia
function FileExists(remote_path: PAnsiChar): Integer;

// Obtener información detallada (retorna JSON)
function GetFileInfo(remote_path: PAnsiChar): PAnsiChar;
```

#### Utilidades

```pascal
// Obtener último error
function GetLastError(): PAnsiChar;

// Limpiar error
procedure ClearLastError();

// Obtener versión
function GetVersion(): PAnsiChar;
```

## Aplicación de Pruebas

El proyecto incluye una aplicación completa de pruebas desarrollada en Delphi 7 ubicada en la carpeta `Delphi7/`.

### Características de la Aplicación

- **Interfaz gráfica completa** para probar todas las funciones
- **Configuración de conexión** con servidores predeterminados
- **Log detallado** de todas las operaciones
- **Suite de pruebas automáticas** para validación integral
- **Gestión de archivos** con confirmaciones de seguridad

### Ejecutar la Aplicación de Pruebas

1. Abrir `Delphi7/SFTPTester.dpr` en Delphi 7
2. Compilar y ejecutar el proyecto
3. La aplicación buscará automáticamente `sftp_connector.dll`

### Servidor de Pruebas Público

La aplicación viene preconfigurada con un servidor SFTP público para pruebas:

- **Servidor:** test.rebex.net
- **Puerto:** 22
- **Usuario:** demo
- **Contraseña:** password

## Compilación

### Script Automático

```bash
python scripts/build_dll.py
```

Este script:
- Verifica prerrequisitos
- Instala dependencias faltantes
- Genera archivo de especificación PyInstaller
- Compila la DLL de 32-bit
- Genera información de compilación

### Compilación Manual

```bash
# Instalar PyInstaller
pip install pyinstaller

# Generar DLL
pyinstaller --onefile --windowed --name sftp_connector src/main.py

# La DLL estará en dist/sftp_connector.exe (renombrar a .dll)
```

### Opciones de Compilación

El script de compilación genera:
- `build/dll/sftp_connector.dll` - DLL principal
- `build/dll/build_info.json` - Información de compilación
- Logs de compilación detallados

## Estructura del Proyecto

```
DLLConectorSFTP/
├── src/                    # Código fuente Python
│   ├── __init__.py        # Paquete principal
│   ├── sftp_connector.py  # Lógica SFTP principal
│   ├── dll_exports.py     # Funciones exportadas para DLL
│   └── main.py           # Punto de entrada principal
├── Delphi7/              # Aplicación de pruebas Delphi 7
│   ├── SFTPTester.dpr    # Proyecto principal
│   ├── MainForm.pas      # Formulario principal
│   ├── SFTPConnector.pas # Declaraciones de la DLL
│   └── TestConfig.pas    # Configuración de pruebas
├── tests/                # Pruebas unitarias Python
│   └── test_sftp_connector.py
├── scripts/              # Scripts de construcción
│   └── build_dll.py      # Script de compilación
├── docs/                 # Documentación adicional
├── build/                # Archivos de compilación
└── dist/                 # DLL distribuible
```

## Pruebas

### Pruebas Unitarias Python

```bash
# Ejecutar todas las pruebas
python -m pytest tests/ -v

# O ejecutar directamente
python tests/test_sftp_connector.py
```

### Tipos de Pruebas Incluidas

- **Pruebas de conexión** con mocks de paramiko
- **Pruebas de operaciones SFTP** (navegación, transferencia)
- **Pruebas de compatibilidad** de tipos de datos
- **Pruebas de manejo de errores**
- **Pruebas de funciones exportadas** para DLL
- **Pruebas de comportamiento singleton**

### Cobertura de Pruebas

```bash
# Generar reporte de cobertura
python -m pytest tests/ --cov=src --cov-report=html
```

## Solución de Problemas

### Error: "DLL no encontrada"

**Problema:** La aplicación Delphi no puede cargar la DLL.

**Solución:**
1. Verificar que `sftp_connector.dll` esté en la carpeta de la aplicación
2. Verificar compatibilidad de arquitectura (32-bit)
3. Instalar Visual C++ Redistributable si es necesario

### Error: "Función no encontrada en la DLL"

**Problema:** Función específica no se puede llamar.

**Solución:**
1. Verificar declaraciones en `SFTPConnector.pas`
2. Recompilar la DLL con las funciones actualizadas
3. Verificar convención de llamadas (stdcall)

### Problemas de Conexión SFTP

**Problema:** No se puede conectar al servidor SFTP.

**Solución:**
1. Verificar conectividad de red
2. Validar credenciales de acceso
3. Revisar configuración de firewall
4. Usar `GetLastError()` para detalles específicos

### Errores de Encoding

**Problema:** Caracteres especiales no se muestran correctamente.

**Solución:**
1. La DLL maneja UTF-8 internamente
2. Usar `SafeCopyDllString()` en Delphi 7
3. Verificar configuración de caracteres en Delphi

### Problemas de Memoria

**Problema:** Pérdidas de memoria (memory leaks).

**Solución:**
1. La DLL gestiona su propia memoria
2. No almacenar punteros de strings devueltos
3. Copiar strings inmediatamente tras recibirlos

## API de Funciones Detallada

### Códigos de Retorno

- `1` (SFTP_SUCCESS): Operación exitosa
- `0` (SFTP_FAILURE): Error en la operación

### Formato de Datos JSON

#### Lista de Archivos

```json
[
  {
    "name": "archivo.txt",
    "size": 1024,
    "is_directory": 0,
    "modified_time": "2023-12-01T10:30:00",
    "permissions": "644"
  }
]
```

#### Información de Archivo

```json
{
  "size": 2048,
  "is_directory": 0,
  "modified_time": "2023-12-01T10:30:00",
  "permissions": "755",
  "owner_id": 1000,
  "group_id": 1000
}
```

## Rendimiento y Limitaciones

### Rendimiento Esperado

- **Conexiones simultáneas:** 1 por instancia de DLL
- **Archivos grandes:** Soporte completo (limitado por memoria disponible)
- **Velocidad de transferencia:** Dependiente de la red y servidor

### Limitaciones Conocidas

- **Una conexión por vez:** La DLL mantiene una conexión global
- **Arquitectura 32-bit:** Optimizada para aplicaciones Delphi 7 legacy
- **Windows únicamente:** No hay soporte multiplataforma
- **Threading:** No thread-safe (usar desde thread principal)

## Configuración con Variables de Entorno

### Archivo .env

El proyecto utiliza `python-dotenv` para cargar configuración desde un archivo `.env`:

```bash
# Crear archivo de configuración
cp .env.example .env
```

### Variables de Configuración

#### Logging
```env
LOG_LEVEL=INFO                    # DEBUG, INFO, WARNING, ERROR
LOG_FILE_PATH=logs/sftp_connector.log
ENABLE_DETAILED_LOGGING=False
```

#### Conexión SFTP
```env
DEFAULT_SFTP_SERVER=mi-servidor.com
DEFAULT_SFTP_PORT=22
DEFAULT_SFTP_USERNAME=mi_usuario
DEFAULT_SFTP_PASSWORD=mi_contraseña
DEFAULT_SFTP_TIMEOUT=30
```

#### Compilación
```env
BUILD_TARGET_ARCH=x86             # Arquitectura objetivo
BUILD_DEBUG_MODE=False            # Modo debug
BUILD_OUTPUT_DIR=build/dll        # Directorio de salida
PYINSTALLER_UPX=True              # Compresión UPX
```

#### Desarrollo
```env
DEVELOPMENT_MODE=True             # Modo desarrollo
MOCK_CONNECTIONS=False            # Usar mocks para pruebas
```

### Seguridad

**⚠️ IMPORTANTE:** 
- El archivo `.env` está en `.gitignore` por seguridad
- NO incluir credenciales reales en `.env.example`
- Usar variables de entorno del sistema para producción

## Logging y Diagnóstico

### Logs de la DLL

Los logs se almacenan en: `%LOCALAPPDATA%\SFTPConnector\sftp_connector.log` (o ruta configurada en `LOG_FILE_PATH`)

### Niveles de Log

- **INFO:** Operaciones normales
- **WARNING:** Advertencias no críticas
- **ERROR:** Errores que impiden la operación
- **DEBUG:** Información detallada para desarrollo

### Habilitar Logging Detallado

```python
import logging
logging.basicConfig(level=logging.DEBUG)
```

## Contribución

### Proceso de Contribución

1. **Fork** del repositorio
2. **Crear branch** para la nueva funcionalidad
3. **Desarrollar y probar** los cambios
4. **Ejecutar suite de pruebas** completa
5. **Enviar Pull Request** con descripción detallada

### Estándares de Código

- **Nomenclatura:** Inglés para código, español para documentación
- **Formato:** Black para Python, estándar Delphi para Pascal  
- **Pruebas:** Cobertura mínima del 80%
- **Documentación:** Docstrings en español para funciones públicas

## Licencia

Este proyecto está licenciado bajo la Licencia MIT. Ver el archivo `LICENSE` para más detalles.

---

## Contacto y Soporte

Para soporte técnico, reportes de bugs o solicitudes de funcionalidades, por favor crear un issue en el repositorio del proyecto.

**¡Gracias por usar DLL Conector SFTP!** 🚀