"""
DLL Conector SFTP - Paquete Principal
Módulo principal que exporta todas las funcionalidades de la DLL
"""

__version__ = "1.0.0"
__author__ = "Proyecto DLL SFTP"
__description__ = "DLL para conexiones SFTP compatible con aplicaciones legacy Delphi 7"

# Importar componentes principales
from .config import get_config, reload_config, Config
from .sftp_connector import SFTPConnector, get_global_connector
from .dll_exports import *

# Exportar funciones principales
__all__ = [
    # Configuración
    'Config',
    'get_config',
    'reload_config',
    
    # Clases principales
    'SFTPConnector',
    'get_global_connector',
    
    # Funciones de conexión
    'EstablishConnection',
    'CloseConnection', 
    'IsConnected',
    
    # Funciones de navegación
    'ChangeDirectory',
    'GetCurrentDirectory',
    'ListDirectory',
    
    # Funciones de transferencia
    'UploadFile',
    'DownloadFile',
    
    # Funciones de gestión de archivos
    'CreateDirectory',
    'DeleteFile',
    'DeleteDirectory', 
    'RenameFile',
    
    # Funciones de información
    'FileExists',
    'GetFileInfo',
    
    # Funciones de utilidad
    'GetLastError',
    'ClearLastError',
    'GetVersion'
]