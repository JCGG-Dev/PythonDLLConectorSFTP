"""
Punto de entrada principal para la DLL SFTP Connector
Este archivo será usado por PyInstaller para crear la DLL
"""

import sys
import os
import ctypes
import logging
from ctypes import windll, wintypes

# Configurar el path para importar módulos locales
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

# Cargar configuración con variables de entorno
from config import get_config
config = get_config()

# Importar todas las funciones exportadas
from dll_exports import (
    EstablishConnection, CloseConnection, IsConnected,
    ChangeDirectory, GetCurrentDirectory, ListDirectory,
    UploadFile, DownloadFile,
    CreateDirectory, DeleteFile, DeleteDirectory, RenameFile,
    FileExists, GetFileInfo,
    GetLastError, ClearLastError, GetVersion,
    DllMain, EXPORTED_FUNCTIONS
)

# Configurar logging específico para la DLL
def setup_dll_logging():
    """
    Configura el sistema de logging para la DLL usando configuración de entorno
    """
    # Obtener configuración de logging desde .env
    log_level_str = config.log_level
    log_level = getattr(logging, log_level_str.upper(), logging.INFO)
    
    # Directorio de logs
    if config.log_file_path.startswith('logs/'):
        # Ruta relativa - usar directorio por defecto
        log_dir = os.path.join(os.path.expanduser("~"), "AppData", "Local", "SFTPConnector")
        os.makedirs(log_dir, exist_ok=True)
        log_file = os.path.join(log_dir, "sftp_connector.log")
    else:
        # Ruta absoluta desde configuración
        log_file = config.log_file_path
        log_dir = os.path.dirname(log_file)
        os.makedirs(log_dir, exist_ok=True)
    
    # Configurar handlers según modo de desarrollo
    handlers = [logging.FileHandler(log_file, encoding='utf-8')]
    
    # En modo desarrollo, mostrar también en consola
    if config.development_mode or config.enable_detailed_logging:
        handlers.append(logging.StreamHandler())
    
    logging.basicConfig(
        level=log_level,
        format='%(asctime)s - %(name)s - %(levelname)s - %(message)s',
        handlers=handlers,
        force=True  # Forzar reconfiguración si ya existe
    )

# Función principal para inicialización
def dll_initialize():
    """
    Inicializa la DLL y configura el entorno
    """
    try:
        setup_dll_logging()
        logger = logging.getLogger(__name__)
        logger.info("Inicializando DLL SFTP Connector v1.0.0")
        
        # Llamar a DllMain con DLL_PROCESS_ATTACH
        DllMain(None, 1, None)
        
        logger.info("DLL SFTP Connector inicializada correctamente")
        return True
        
    except Exception as e:
        print(f"Error inicializando DLL: {str(e)}")
        return False

# Función principal para limpieza
def dll_cleanup():
    """
    Limpia recursos al descargar la DLL
    """
    try:
        logger = logging.getLogger(__name__)
        logger.info("Limpiando recursos de DLL SFTP Connector")
        
        # Llamar a DllMain con DLL_PROCESS_DETACH
        DllMain(None, 0, None)
        
        logger.info("DLL SFTP Connector descargada correctamente")
        return True
        
    except Exception as e:
        print(f"Error limpiando DLL: {str(e)}")
        return False

# Para testing directo desde Python
def main():
    """
    Función principal para testing de la DLL desde Python
    """
    print("DLL SFTP Connector - Modo de prueba")
    print("===================================")
    
    # Inicializar
    if not dll_initialize():
        print("Error: No se pudo inicializar la DLL")
        return
    
    try:
        # Mostrar versión
        version = GetVersion().decode('utf-8')
        print(f"Versión: {version}")
        
        # Verificar estado de conexión
        connected = IsConnected()
        print(f"Conectado: {'Sí' if connected else 'No'}")
        
        # Ejemplo de conexión de prueba (comentado para evitar errores)
        """
        print("\\nPrueba de conexión con servidor público...")
        result = EstablishConnection(
            b"test.rebex.net", 
            22, 
            b"demo", 
            b"password", 
            30
        )
        
        if result:
            print("✓ Conexión exitosa")
            
            # Obtener directorio actual
            current_dir = GetCurrentDirectory().decode('utf-8')
            print(f"Directorio actual: {current_dir}")
            
            # Listar directorio
            files_json = ListDirectory(b"").decode('utf-8')
            print(f"Archivos: {files_json}")
            
            # Cerrar conexión
            CloseConnection()
            print("✓ Conexión cerrada")
        else:
            error = GetLastError().decode('utf-8')
            print(f"✗ Error de conexión: {error}")
        """
        
        print("\\nPrueba completada exitosamente")
        
    except Exception as e:
        print(f"Error durante la prueba: {str(e)}")
        
    finally:
        # Limpiar recursos
        dll_cleanup()

if __name__ == "__main__":
    main()