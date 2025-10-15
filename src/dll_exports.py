"""
Módulo de funciones exportadas para DLL compatible con Delphi 7
Contiene todas las funciones que serán exportadas como interfaz C/DLL
"""

import ctypes
import json
import logging
import os
from ctypes import c_bool, c_int, c_char_p, c_void_p, c_double
from typing import Dict, Any, Optional

from .sftp_connector import get_global_connector

# Configurar logging para la DLL
logging.basicConfig(level=logging.INFO, format='%(asctime)s - %(levelname)s - %(message)s')
logger = logging.getLogger(__name__)

# Buffer para almacenar mensajes de error y resultados
_last_error: str = ""
_string_buffer: Optional[bytes] = None


def _set_last_error(error_message: str) -> None:
    """
    Establece el último mensaje de error ocurrido
    
    Args:
        error_message: Mensaje de error a almacenar
    """
    global _last_error
    _last_error = error_message
    logger.error(error_message)


def _create_string_buffer(content: str) -> c_char_p:
    """
    Crea un buffer de string compatible con Delphi 7
    
    Args:
        content: Contenido del string
        
    Returns:
        Puntero al buffer de caracteres
    """
    global _string_buffer
    _string_buffer = content.encode('utf-8', errors='ignore')
    return c_char_p(_string_buffer)


# =============================================================================
# FUNCIONES DE CONEXIÓN Y GESTIÓN
# =============================================================================

@ctypes.WINFUNCTYPE(c_int, c_char_p, c_int, c_char_p, c_char_p, c_int)
def EstablishConnection(hostname, port, username, password, timeout):
    """
    Establece una conexión SFTP con el servidor especificado
    Compatible con Delphi 7: function EstablishConnection(hostname: PAnsiChar; 
                             port, timeout: Integer; username, password: PAnsiChar): Integer; stdcall;
    
    Args:
        hostname: Dirección del servidor SFTP
        port: Puerto del servidor
        username: Nombre de usuario
        password: Contraseña
        timeout: Timeout en segundos
        
    Returns:
        1 si éxito, 0 si fallo
    """
    try:
        connector = get_global_connector()
        
        # Convertir parámetros de C a Python
        host_str = hostname.decode('utf-8') if hostname else ""
        user_str = username.decode('utf-8') if username else ""
        pass_str = password.decode('utf-8') if password else ""
        
        success = connector.establish_connection(
            hostname=host_str,
            port=port,
            username=user_str,
            password=pass_str,
            timeout=timeout
        )
        
        if success:
            logger.info(f"Conexión establecida con {host_str}:{port}")
            return 1
        else:
            _set_last_error("Error al establecer conexión SFTP")
            return 0
            
    except Exception as e:
        _set_last_error(f"Excepción en EstablishConnection: {str(e)}")
        return 0


@ctypes.WINFUNCTYPE(c_int)
def CloseConnection():
    """
    Cierra la conexión SFTP actual
    Compatible con Delphi 7: function CloseConnection(): Integer; stdcall;
    
    Returns:
        1 si éxito, 0 si fallo
    """
    try:
        connector = get_global_connector()
        success = connector.close_connection()
        
        if success:
            logger.info("Conexión cerrada exitosamente")
            return 1
        else:
            _set_last_error("Error al cerrar conexión")
            return 0
            
    except Exception as e:
        _set_last_error(f"Excepción en CloseConnection: {str(e)}")
        return 0


@ctypes.WINFUNCTYPE(c_int)
def IsConnected():
    """
    Verifica si hay una conexión SFTP activa
    Compatible con Delphi 7: function IsConnected(): Integer; stdcall;
    
    Returns:
        1 si conectado, 0 si no conectado
    """
    try:
        connector = get_global_connector()
        return 1 if connector.is_connected else 0
        
    except Exception as e:
        _set_last_error(f"Excepción en IsConnected: {str(e)}")
        return 0


# =============================================================================
# FUNCIONES DE NAVEGACIÓN
# =============================================================================

@ctypes.WINFUNCTYPE(c_int, c_char_p)
def ChangeDirectory(remote_path):
    """
    Cambia el directorio de trabajo remoto
    Compatible con Delphi 7: function ChangeDirectory(remote_path: PAnsiChar): Integer; stdcall;
    
    Args:
        remote_path: Ruta del directorio remoto
        
    Returns:
        1 si éxito, 0 si fallo
    """
    try:
        connector = get_global_connector()
        path_str = remote_path.decode('utf-8') if remote_path else ""
        
        success = connector.change_directory(path_str)
        return 1 if success else 0
        
    except Exception as e:
        _set_last_error(f"Excepción en ChangeDirectory: {str(e)}")
        return 0


@ctypes.WINFUNCTYPE(c_char_p)
def GetCurrentDirectory():
    """
    Obtiene el directorio de trabajo actual
    Compatible con Delphi 7: function GetCurrentDirectory(): PAnsiChar; stdcall;
    
    Returns:
        Puntero a string con la ruta actual
    """
    try:
        connector = get_global_connector()
        current_dir = connector.get_current_directory()
        
        return _create_string_buffer(current_dir)
        
    except Exception as e:
        _set_last_error(f"Excepción en GetCurrentDirectory: {str(e)}")
        return _create_string_buffer("")


@ctypes.WINFUNCTYPE(c_char_p, c_char_p)
def ListDirectory(remote_path):
    """
    Lista archivos y directorios en JSON
    Compatible con Delphi 7: function ListDirectory(remote_path: PAnsiChar): PAnsiChar; stdcall;
    
    Args:
        remote_path: Ruta a listar (vacía para directorio actual)
        
    Returns:
        JSON con información de archivos
    """
    try:
        connector = get_global_connector()
        path_str = remote_path.decode('utf-8') if remote_path else ""
        
        files_list = connector.list_directory(path_str)
        
        # Convertir información a formato compatible con Delphi
        files_info = []
        for file_info in files_list:
            files_info.append({
                'name': file_info['name'],
                'size': file_info['size'],
                'is_directory': 1 if file_info['is_directory'] else 0,
                'modified_time': file_info['modified_time'].isoformat(),
                'permissions': file_info['permissions']
            })
        
        json_result = json.dumps(files_info, ensure_ascii=False, separators=(',', ':'))
        return _create_string_buffer(json_result)
        
    except Exception as e:
        _set_last_error(f"Excepción en ListDirectory: {str(e)}")
        return _create_string_buffer("[]")


# =============================================================================
# FUNCIONES DE TRANSFERENCIA DE ARCHIVOS
# =============================================================================

@ctypes.WINFUNCTYPE(c_int, c_char_p, c_char_p)
def UploadFile(local_path, remote_path):
    """
    Sube un archivo al servidor SFTP
    Compatible con Delphi 7: function UploadFile(local_path, remote_path: PAnsiChar): Integer; stdcall;
    
    Args:
        local_path: Ruta del archivo local
        remote_path: Ruta de destino remota
        
    Returns:
        1 si éxito, 0 si fallo
    """
    try:
        connector = get_global_connector()
        local_str = local_path.decode('utf-8') if local_path else ""
        remote_str = remote_path.decode('utf-8') if remote_path else ""
        
        success = connector.upload_file(local_str, remote_str)
        return 1 if success else 0
        
    except Exception as e:
        _set_last_error(f"Excepción en UploadFile: {str(e)}")
        return 0


@ctypes.WINFUNCTYPE(c_int, c_char_p, c_char_p)
def DownloadFile(remote_path, local_path):
    """
    Descarga un archivo del servidor SFTP
    Compatible con Delphi 7: function DownloadFile(remote_path, local_path: PAnsiChar): Integer; stdcall;
    
    Args:
        remote_path: Ruta del archivo remoto
        local_path: Ruta de destino local
        
    Returns:
        1 si éxito, 0 si fallo
    """
    try:
        connector = get_global_connector()
        remote_str = remote_path.decode('utf-8') if remote_path else ""
        local_str = local_path.decode('utf-8') if local_path else ""
        
        success = connector.download_file(remote_str, local_str)
        return 1 if success else 0
        
    except Exception as e:
        _set_last_error(f"Excepción en DownloadFile: {str(e)}")
        return 0


# =============================================================================
# FUNCIONES DE GESTIÓN DE ARCHIVOS Y DIRECTORIOS
# =============================================================================

@ctypes.WINFUNCTYPE(c_int, c_char_p)
def CreateDirectory(remote_path):
    """
    Crea un directorio en el servidor
    Compatible con Delphi 7: function CreateDirectory(remote_path: PAnsiChar): Integer; stdcall;
    
    Args:
        remote_path: Ruta del directorio a crear
        
    Returns:
        1 si éxito, 0 si fallo
    """
    try:
        connector = get_global_connector()
        path_str = remote_path.decode('utf-8') if remote_path else ""
        
        success = connector.create_directory(path_str)
        return 1 if success else 0
        
    except Exception as e:
        _set_last_error(f"Excepción en CreateDirectory: {str(e)}")
        return 0


@ctypes.WINFUNCTYPE(c_int, c_char_p)
def DeleteFile(remote_path):
    """
    Elimina un archivo del servidor
    Compatible con Delphi 7: function DeleteFile(remote_path: PAnsiChar): Integer; stdcall;
    
    Args:
        remote_path: Ruta del archivo a eliminar
        
    Returns:
        1 si éxito, 0 si fallo
    """
    try:
        connector = get_global_connector()
        path_str = remote_path.decode('utf-8') if remote_path else ""
        
        success = connector.delete_file(path_str)
        return 1 if success else 0
        
    except Exception as e:
        _set_last_error(f"Excepción en DeleteFile: {str(e)}")
        return 0


@ctypes.WINFUNCTYPE(c_int, c_char_p)
def DeleteDirectory(remote_path):
    """
    Elimina un directorio del servidor
    Compatible con Delphi 7: function DeleteDirectory(remote_path: PAnsiChar): Integer; stdcall;
    
    Args:
        remote_path: Ruta del directorio a eliminar
        
    Returns:
        1 si éxito, 0 si fallo
    """
    try:
        connector = get_global_connector()
        path_str = remote_path.decode('utf-8') if remote_path else ""
        
        success = connector.delete_directory(path_str)
        return 1 if success else 0
        
    except Exception as e:
        _set_last_error(f"Excepción en DeleteDirectory: {str(e)}")
        return 0


@ctypes.WINFUNCTYPE(c_int, c_char_p, c_char_p)
def RenameFile(old_path, new_path):
    """
    Renombra o mueve un archivo en el servidor
    Compatible con Delphi 7: function RenameFile(old_path, new_path: PAnsiChar): Integer; stdcall;
    
    Args:
        old_path: Ruta actual del archivo
        new_path: Nueva ruta del archivo
        
    Returns:
        1 si éxito, 0 si fallo
    """
    try:
        connector = get_global_connector()
        old_str = old_path.decode('utf-8') if old_path else ""
        new_str = new_path.decode('utf-8') if new_path else ""
        
        success = connector.rename_file(old_str, new_str)
        return 1 if success else 0
        
    except Exception as e:
        _set_last_error(f"Excepción en RenameFile: {str(e)}")
        return 0


# =============================================================================
# FUNCIONES DE INFORMACIÓN
# =============================================================================

@ctypes.WINFUNCTYPE(c_int, c_char_p)
def FileExists(remote_path):
    """
    Verifica si un archivo o directorio existe
    Compatible con Delphi 7: function FileExists(remote_path: PAnsiChar): Integer; stdcall;
    
    Args:
        remote_path: Ruta a verificar
        
    Returns:
        1 si existe, 0 si no existe
    """
    try:
        connector = get_global_connector()
        path_str = remote_path.decode('utf-8') if remote_path else ""
        
        exists = connector.file_exists(path_str)
        return 1 if exists else 0
        
    except Exception as e:
        _set_last_error(f"Excepción en FileExists: {str(e)}")
        return 0


@ctypes.WINFUNCTYPE(c_char_p, c_char_p)
def GetFileInfo(remote_path):
    """
    Obtiene información detallada de un archivo en JSON
    Compatible con Delphi 7: function GetFileInfo(remote_path: PAnsiChar): PAnsiChar; stdcall;
    
    Args:
        remote_path: Ruta del archivo
        
    Returns:
        JSON con información del archivo
    """
    try:
        connector = get_global_connector()
        path_str = remote_path.decode('utf-8') if remote_path else ""
        
        file_info = connector.get_file_info(path_str)
        
        if file_info:
            info_dict = {
                'size': file_info['size'],
                'is_directory': 1 if file_info['is_directory'] else 0,
                'modified_time': file_info['modified_time'].isoformat(),
                'permissions': file_info['permissions'],
                'owner_id': file_info['owner_id'],
                'group_id': file_info['group_id']
            }
            json_result = json.dumps(info_dict, ensure_ascii=False, separators=(',', ':'))
            return _create_string_buffer(json_result)
        else:
            return _create_string_buffer("{}")
        
    except Exception as e:
        _set_last_error(f"Excepción en GetFileInfo: {str(e)}")
        return _create_string_buffer("{}")


# =============================================================================
# FUNCIONES DE UTILIDAD
# =============================================================================

@ctypes.WINFUNCTYPE(c_char_p)
def GetLastError():
    """
    Obtiene el último mensaje de error
    Compatible con Delphi 7: function GetLastError(): PAnsiChar; stdcall;
    
    Returns:
        Último mensaje de error
    """
    global _last_error
    return _create_string_buffer(_last_error)


@ctypes.WINFUNCTYPE(None)
def ClearLastError():
    """
    Limpia el último mensaje de error
    Compatible con Delphi 7: procedure ClearLastError(); stdcall;
    """
    global _last_error
    _last_error = ""


@ctypes.WINFUNCTYPE(c_char_p)
def GetVersion():
    """
    Obtiene la versión de la DLL
    Compatible with Delphi 7: function GetVersion(): PAnsiChar; stdcall;
    
    Returns:
        Versión de la DLL
    """
    return _create_string_buffer("1.0.0")


# =============================================================================
# FUNCIÓN DE INICIALIZACIÓN DE LA DLL
# =============================================================================

def DllMain(hModule, dwReason, lpvReserved):
    """
    Función principal de la DLL (DllMain equivalente)
    
    Args:
        hModule: Handle del módulo
        dwReason: Razón de la llamada
        lpvReserved: Reservado
        
    Returns:
        True para éxito
    """
    try:
        if dwReason == 1:  # DLL_PROCESS_ATTACH
            logger.info("DLL SFTP Connector cargada")
        elif dwReason == 0:  # DLL_PROCESS_DETACH
            # Cerrar conexión si está activa
            connector = get_global_connector()
            if connector.is_connected:
                connector.close_connection()
            logger.info("DLL SFTP Connector descargada")
        
        return True
        
    except Exception as e:
        logger.error(f"Error en DllMain: {str(e)}")
        return False


# Lista de funciones exportadas para la DLL
EXPORTED_FUNCTIONS = [
    # Gestión de conexión
    EstablishConnection,
    CloseConnection,
    IsConnected,
    
    # Navegación
    ChangeDirectory,
    GetCurrentDirectory,
    ListDirectory,
    
    # Transferencia
    UploadFile,
    DownloadFile,
    
    # Gestión de archivos
    CreateDirectory,
    DeleteFile,
    DeleteDirectory,
    RenameFile,
    
    # Información
    FileExists,
    GetFileInfo,
    
    # Utilidades
    GetLastError,
    ClearLastError,
    GetVersion
]