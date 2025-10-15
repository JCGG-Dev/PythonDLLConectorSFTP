# Aplicación de Pruebas SFTP - Delphi 7

Aplicación completa desarrollada en Delphi 7 para probar y validar todas las funcionalidades de la DLL SFTP Connector.

## 🎯 Propósito

Esta aplicación permite:
- **Validar** todas las funcionalidades de la DLL Python
- **Probar** la compatibilidad entre Python y Delphi 7
- **Servir** como ejemplo de integración para aplicaciones cliente
- **Facilitar** el debugging y verificación de funcionalidades

## 📁 Archivos del Proyecto

- `SFTPTester.dpr` - Proyecto principal de Delphi 7
- `MainForm.pas` - Formulario principal con interfaz completa
- `MainForm.dfm` - Diseño visual del formulario
- `SFTPConnector.pas` - Declaraciones de funciones de la DLL
- `TestConfig.pas` - Configuración de pruebas y servidores

## 🚀 Cómo Usar

### 1. Preparación

1. **Compilar la DLL Python:**
   ```bash
   cd ..
   python scripts/build_dll.py
   ```

2. **Copiar la DLL:**
   - Copiar `build/dll/sftp_connector.dll` a la carpeta `Delphi7/`

3. **Abrir en Delphi 7:**
   - Abrir `SFTPTester.dpr` en Delphi 7
   - Compilar el proyecto

### 2. Configuración de Conexión

La aplicación viene preconfigurada con un servidor SFTP público para pruebas:

- **Servidor:** test.rebex.net
- **Puerto:** 22
- **Usuario:** demo
- **Contraseña:** password
- **Timeout:** 30 segundos

### 3. Funcionalidades Disponibles

#### 🔗 Gestión de Conexión
- Conectar/Desconectar del servidor SFTP
- Verificar estado de conexión en tiempo real
- Manejo de timeouts y reconexión

#### 🗂️ Navegación de Directorios
- Cambiar directorio remoto
- Obtener directorio actual
- Listar archivos y directorios
- Navegación con doble clic en la lista

#### 📁 Transferencia de Archivos
- Subir archivos con selector local
- Descargar archivos del servidor
- Verificación de integridad de archivos

#### 🛠️ Gestión de Archivos
- Crear directorios remotos
- Eliminar archivos con confirmación
- Eliminar directorios
- Renombrar/mover archivos
- Verificar existencia de archivos
- Obtener información detallada de archivos

#### 📋 Logging y Diagnóstico
- Log detallado de todas las operaciones
- Timestamps precisos
- Diferentes niveles de log (INFO, WARNING, ERROR, SUCCESS)
- Exportar logs a archivo de texto
- Obtener y limpiar errores de la DLL

## 🎛️ Interfaz de Usuario

### Panel de Conexión
- Campos editables para servidor, puerto, usuario, contraseña, timeout
- Botones de conexión/desconexión
- Indicador visual de estado de conexión

### Panel de Operaciones
Organizado en grupos funcionales:
- **Navegación:** Operaciones de directorio
- **Transferencia:** Subida y descarga de archivos
- **Gestión:** Operaciones de archivos y directorios

### Panel de Información
- Área de log con scroll automático
- Lista de archivos remotos
- Barra de estado con información actual

### Menú Principal
- **Archivo:** Salir de la aplicación
- **Herramientas:** 
  - Crear archivo de prueba
  - Cargar/guardar configuración
  - Ejecutar suite completa de pruebas
- **Ayuda:** Información sobre la aplicación

## 🧪 Suite de Pruebas Automáticas

La aplicación incluye una suite de pruebas automáticas accesible desde el menú:

### Pruebas Básicas
- Obtener versión de la DLL
- Verificar estado de conexión
- Obtener directorio actual
- Listar archivos del directorio

### Pruebas de Archivos
- Crear archivo de prueba local
- Subir archivo al servidor
- Verificar existencia del archivo
- Obtener información del archivo
- Descargar archivo
- Eliminar archivo de prueba

### Pruebas de Manejo de Errores
- Verificar archivos inexistentes
- Cambiar a directorios inexistentes
- Manejo de errores de red

## 🔧 Configuración Avanzada

### Archivo de Configuración
La aplicación puede cargar/guardar configuraciones en formato INI:

```ini
[Connection]
Server=test.rebex.net
Port=22
Username=demo
Password=password
Timeout=30

[Files]
LocalTestFile=test_upload.txt
RemoteTestFile=test_download.txt
TestDirectory=test_directory

[Interface]
LogMaxLines=1000
```

### Crear Archivo de Prueba
La aplicación puede crear automáticamente archivos de prueba con:
- Texto en español con acentos
- Caracteres especiales
- Información de timestamp
- Contenido de prueba estructurado

## 🐛 Solución de Problemas

### Error: "DLL SFTP Connector no disponible"
**Problema:** La DLL no se puede cargar

**Soluciones:**
1. Verificar que `sftp_connector.dll` esté en la carpeta de la aplicación
2. Verificar que la DLL sea de 32-bit (compatible con Delphi 7)
3. Instalar Visual C++ Redistributable si es necesario

### Error de Conexión
**Problema:** No se puede conectar al servidor

**Soluciones:**
1. Verificar conectividad de red
2. Probar con servidor público predeterminado
3. Revisar configuración de firewall
4. Verificar credenciales de acceso

### Problemas de Caracteres
**Problema:** Caracteres especiales no se muestran bien

**Solución:**
- La aplicación usa funciones seguras para copiar strings de la DLL
- Verificar configuración de caracteres en Windows

## 📊 Interpretación de Logs

### Códigos de Colores (en interfaz)
- **[INFO]:** Operaciones normales
- **[SUCCESS]:** Operaciones exitosas (marcadas con ✓)
- **[WARNING]:** Advertencias (marcadas with ⚠)
- **[ERROR]:** Errores (marcados con ✗)

### Timestamps
Todos los logs incluyen timestamps en formato `HH:MM:SS` para seguimiento preciso de operaciones.

### Exportar Logs
Los logs se pueden guardar en archivo de texto con nombre automático: `sftp_log_YYYYMMDD_HHMMSS.txt`

## 🔍 Debugging y Desarrollo

### Modo de Desarrollo
Para debugging avanzado:
1. Compilar la DLL Python en modo debug
2. Habilitar logging detallado en Python
3. Usar la función "Obtener Último Error" frecuentemente

### Verificación de Funcionalidades
Cada operación muestra:
- Parámetros enviados a la DLL
- Código de retorno recibido
- Tiempo de operación
- Cualquier error específico

## 📈 Rendimiento

### Operaciones Típicas
- **Conexión:** 1-5 segundos dependiendo de la red
- **Listado:** Inmediato para directorios pequeños
- **Transferencia:** Dependiente del tamaño y velocidad de red

### Limitaciones
- Una conexión simultánea por aplicación
- Archivos grandes pueden requerir más memoria
- Operaciones bloqueantes (no asíncronas)

---

## 💡 Consejos de Uso

1. **Siempre verificar** la disponibilidad de la DLL al inicio
2. **Usar las funciones seguras** de copia de strings
3. **Manejar errores** apropiadamente con verificación de códigos de retorno
4. **Cerrar conexiones** al salir de la aplicación
5. **Exportar logs** para análisis posterior cuando sea necesario

**¡La aplicación está lista para probar todas las capacidades de la DLL SFTP Connector!** 🎉