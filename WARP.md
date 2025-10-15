# DLL Conector SFTP - Proyecto Python

## Descripción del Proyecto
Este proyecto tiene como objetivo crear una DLL (Dynamic Link Library) desarrollada en Python que permita a aplicaciones legacy desarrolladas en Delphi 7 manejar conexiones SFTP de manera eficaz y sencilla.

## Requisitos Fundamentales

### Objetivo Principal
- Crear una DLL que actúe como puente entre aplicaciones legacy y servicios SFTP
- Proporcionar funcionalidad SFTP completa a aplicaciones que no tienen esta capacidad nativa

### Especificaciones Técnicas
- **Plataforma de desarrollo:** Python 3.8+
- **Método de compilación:** ctypes o cffi para creación de DLL compatible con C
- **Tipo de componente:** DLL (Dynamic Link Library) - compatible con llamadas desde Delphi 7
- **Aplicación objetivo:** Aplicaciones legacy desarrolladas en Delphi 7 sin capacidad SFTP nativa
- **Arquitectura objetivo:** 32-bit (compatible con aplicaciones Delphi 7 legacy)

### Funcionalidades Requeridas

#### Gestión de Conexiones
- Establecer conexión SFTP segura
- Autenticación mediante usuario/contraseña y/o clave SSH
- Manejo de timeouts y reconexión automática
- Cierre seguro de conexiones

#### Comandos SFTP Esenciales
- **Navegación:**
  - Cambio de directorio remoto (cd)
  - Listado de archivos y directorios (ls/dir)
  - Obtención de directorio actual (pwd)

- **Transferencia de Archivos:**
  - Subida de archivos (put/upload)
  - Descarga de archivos (get/download)
  - Transferencia en modo binario y texto

- **Gestión de Archivos y Directorios:**
  - Creación de directorios (mkdir)
  - Eliminación de archivos (rm/delete)
  - Eliminación de directorios (rmdir)
  - Renombrado/movimiento de archivos (rename/move)

- **Información de Archivos:**
  - Obtención de atributos de archivo (tamaño, fecha, permisos)
  - Verificación de existencia de archivos/directorios

#### Características de la API
- Interfaz simple y clara con convención de llamadas compatible con Delphi 7 (stdcall)
- Tipos de datos compatibles con Delphi 7 (PAnsiChar, Integer, Boolean)
- Manejo de errores robusto con códigos de estado descriptivos
- Logging opcional para depuración
- Compatibilidad específica con arquitectura 32-bit para aplicaciones Delphi 7 legacy
- Liberación adecuada de memoria para evitar memory leaks en aplicaciones cliente

## Estándares de Codificación y Documentación

### Nomenclatura y Idiomas
- **Código fuente:** Todo el código (nombres de funciones, variables, clases, constantes, etc.) debe estar escrito en inglés
- **Documentación inline:** Los comentarios y documentación dentro del código deben estar en español
- **Documentación general:** Toda la documentación del proyecto (README, manuales, especificaciones) debe estar en español
- **Mensajes de error:** Los mensajes de error y logging deben estar en español para facilitar el soporte

### Ejemplos de Nomenclatura
```python
# ✓ Correcto: función en inglés, comentario en español
def establish_connection(hostname: str, port: int) -> bool:
    """Establece una conexión SFTP con el servidor especificado"""
    pass

# ✓ Correcto: variable en inglés, comentario en español
connection_timeout = 30  # Tiempo límite para la conexión en segundos
is_connected = False     # Indica si la conexión está activa

# ✓ Correcto: función exportada para DLL compatible con Delphi 7
@ctypes.WINFUNCTYPE(ctypes.c_bool, ctypes.c_char_p, ctypes.c_int)
def EstablishConnection(hostname, port):
    """Función exportada para ser llamada desde Delphi 7"""
    pass
```

## Consideraciones de Implementación

### Librerías y Herramientas Python
- **Librería SFTP:** paramiko (librería estándar para SFTP/SSH en Python)
- **Creación de DLL:** ctypes.CDLL o cffi para generar biblioteca compartida compatible
- **Compilación:** PyInstaller o cx_Freeze para crear DLL independiente
- **Tipos de datos:** ctypes para compatibilidad con tipos de Delphi 7
- Minimizar dependencias externas para facilitar distribución

### Seguridad
- Soporte para diferentes métodos de autenticación
- Validación de certificados SSL/TLS
- Manejo seguro de credenciales

### Compatibilidad
- Asegurar compatibilidad con Windows XP/7/10/11 (sistemas donde opera Delphi 7)
- Convención de llamadas stdcall para compatibilidad con Delphi 7
- Arquitectura 32-bit obligatoria (aplicaciones Delphi 7 son generalmente 32-bit)
- Testing específico con aplicaciones Delphi 7 representativas
- Manejo de cadenas ANSI (PAnsiChar) en lugar de Unicode para compatibilidad

## Consideraciones Específicas Python-a-DLL para Delphi 7

### Creación de DLL desde Python
- Usar ctypes.WINFUNCTYPE con convención stdcall
- Definir tipos de parámetros compatibles con Delphi 7:
  - `ctypes.c_char_p` para PAnsiChar (strings)
  - `ctypes.c_int` para Integer
  - `ctypes.c_bool` para Boolean
  - `ctypes.c_void_p` para punteros

### Estructura de Función Exportada
```python
# Ejemplo de función exportada compatible con Delphi 7
@ctypes.WINFUNCTYPE(ctypes.c_int, ctypes.c_char_p, ctypes.c_int, ctypes.c_char_p)
def ConnectSFTP(hostname, port, username):
    """Función exportada que puede ser llamada desde Delphi 7"""
    try:
        # Lógica de conexión SFTP aquí
        return 1  # Éxito
    except Exception as e:
        # Log del error
        return 0  # Fallo
```

### Declaración en Delphi 7
```pascal
// Archivo .pas para importar funciones de la DLL
function ConnectSFTP(hostname: PAnsiChar; port: Integer; username: PAnsiChar): Integer; stdcall; external 'sftp_connector.dll';
```

### Manejo de Memoria
- Python debe gestionar la memoria de strings devueltos
- Implementar funciones de liberación de memoria cuando sea necesario
- Usar ctypes.create_string_buffer para strings que Delphi va a modificar

## Aplicación de Pruebas Delphi 7

### Estructura del Proyecto de Pruebas
Se debe crear una carpeta llamada `Delphi7` en el directorio raíz del proyecto que contenga una aplicación mínima de pruebas desarrollada en Delphi 7.

### Propósito de la Aplicación de Pruebas
- Validar todas las funcionalidades de la DLL desarrollada en Python
- Probar la compatibilidad e integración entre Python y Delphi 7
- Servir como ejemplo de implementación para aplicaciones cliente
- Facilitar el debugging y la verificación de funcionalidades

### Características de la Aplicación de Pruebas

#### Interfaz de Usuario
- **Formulario principal** con controles para:
  - Campos de conexión: Servidor, Puerto, Usuario, Contraseña
  - Botones para cada operación SFTP disponible
  - Área de log/resultados para mostrar respuestas y errores
  - Panel de estado de conexión

#### Funcionalidades a Probar
- **Gestión de Conexión:**
  - Conectar/Desconectar del servidor SFTP
  - Verificar estado de conexión
  - Manejo de timeouts y reconexión

- **Navegación:**
  - Cambio de directorio remoto
  - Listado de archivos y directorios
  - Obtención de directorio actual

- **Transferencia de Archivos:**
  - Subida de archivos (con selector de archivo local)
  - Descarga de archivos (con selector de destino)
  - Progreso de transferencia (si está implementado en la DLL)

- **Gestión de Archivos:**
  - Crear directorios remotos
  - Eliminar archivos y directorios
  - Renombrar/mover archivos

- **Información de Archivos:**
  - Mostrar atributos de archivos (tamaño, fecha, permisos)
  - Verificar existencia de archivos/directorios

#### Configuración de Pruebas
```pascal
// Ejemplo de configuración predeterminada para pruebas
const
  DEFAULT_SERVER = 'test.rebex.net';     // Servidor SFTP público para pruebas
  DEFAULT_PORT = 22;
  DEFAULT_USER = 'demo';
  DEFAULT_PASSWORD = 'password';
```

#### Logging y Depuración
- Log detallado de todas las operaciones realizadas
- Captura y visualización de códigos de error
- Timestamps para cada operación
- Exportación de logs para análisis posterior

### Estructura de Archivos Esperada
```
Delphi7/
├── SFTPTester.dpr          // Proyecto principal
├── MainForm.pas            // Formulario principal
├── MainForm.dfm            // Diseño del formulario
├── SFTPConnector.pas       // Declaraciones de la DLL
├── TestConfig.pas          // Configuración de pruebas
└── README_PRUEBAS.md       // Instrucciones específicas de la aplicación
```

### Criterios de Validación
La aplicación debe permitir validar que:
- Todas las funciones de la DLL se ejecutan sin errores
- Los tipos de datos se pasan correctamente entre Delphi 7 y Python
- La memoria se gestiona adecuadamente sin memory leaks
- Los errores se propagan y manejan correctamente
- El rendimiento es aceptable para operaciones SFTP típicas

## Entregables
- DLL compilada y lista para distribución (32-bit)
- Documentación de la API con ejemplos de uso desde Delphi 7
- Código fuente Python bien documentado
- Archivo .pas con declaraciones de funciones para importar en Delphi 7
- **Aplicación de pruebas Delphi 7 completa** (carpeta `Delphi7/`)
- Ejemplos de integración para aplicaciones cliente Delphi 7
- Script de compilación Python a DLL
- Pruebas unitarias y de integración
- Documentación de configuración y uso de la aplicación de pruebas
