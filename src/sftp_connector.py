"""
Módulo principal para conexiones SFTP
Implementa todas las funcionalidades SFTP requeridas para la DLL
"""

import os
import stat
import logging
from typing import Optional, List, Tuple, Dict, Any
from datetime import datetime
import paramiko
from paramiko import SSHClient, SFTPClient
import threading
import time


class SFTPConnector:
    """
    Clase principal para manejar conexiones SFTP
    Proporciona todas las funcionalidades necesarias para operaciones SFTP
    """
    
    def __init__(self):
        self.ssh_client: Optional[SSHClient] = None
        self.sftp_client: Optional[SFTPClient] = None
        self.is_connected: bool = False
        self.connection_timeout: int = 30
        self.current_directory: str = "/"
        self._lock = threading.Lock()
        
        # Configurar logging
        self.logger = logging.getLogger(__name__)
        self.logger.setLevel(logging.INFO)
        
    def establish_connection(self, hostname: str, port: int = 22, 
                           username: str = "", password: str = "",
                           private_key_path: str = "", 
                           timeout: int = 30) -> bool:
        """
        Establece una conexión SFTP con el servidor especificado
        
        Args:
            hostname: Dirección del servidor SFTP
            port: Puerto del servidor (por defecto 22)
            username: Nombre de usuario para autenticación
            password: Contraseña para autenticación
            private_key_path: Ruta a clave privada SSH (opcional)
            timeout: Tiempo límite de conexión en segundos
            
        Returns:
            bool: True si la conexión fue exitosa, False en caso contrario
        """
        with self._lock:
            try:
                # Cerrar conexión existente si la hay
                if self.is_connected:
                    self.close_connection()
                
                # Crear cliente SSH
                self.ssh_client = SSHClient()
                self.ssh_client.set_missing_host_key_policy(paramiko.AutoAddPolicy())
                
                self.connection_timeout = timeout
                
                # Autenticación con clave privada o contraseña
                if private_key_path and os.path.exists(private_key_path):
                    private_key = paramiko.RSAKey.from_private_key_file(private_key_path)
                    self.ssh_client.connect(
                        hostname=hostname,
                        port=port,
                        username=username,
                        pkey=private_key,
                        timeout=timeout
                    )
                else:
                    self.ssh_client.connect(
                        hostname=hostname,
                        port=port,
                        username=username,
                        password=password,
                        timeout=timeout
                    )
                
                # Crear cliente SFTP
                self.sftp_client = self.ssh_client.open_sftp()
                self.is_connected = True
                
                # Obtener directorio actual
                try:
                    self.current_directory = self.sftp_client.getcwd() or "/"
                except:
                    self.current_directory = "/"
                
                self.logger.info(f"Conexión establecida exitosamente con {hostname}:{port}")
                return True
                
            except Exception as e:
                self.logger.error(f"Error al establecer conexión: {str(e)}")
                self.close_connection()
                return False
    
    def close_connection(self) -> bool:
        """
        Cierra la conexión SFTP de forma segura
        
        Returns:
            bool: True si se cerró correctamente
        """
        with self._lock:
            try:
                if self.sftp_client:
                    self.sftp_client.close()
                    self.sftp_client = None
                
                if self.ssh_client:
                    self.ssh_client.close()
                    self.ssh_client = None
                
                self.is_connected = False
                self.current_directory = "/"
                
                self.logger.info("Conexión cerrada exitosamente")
                return True
                
            except Exception as e:
                self.logger.error(f"Error al cerrar conexión: {str(e)}")
                return False
    
    def change_directory(self, remote_path: str) -> bool:
        """
        Cambia el directorio de trabajo remoto
        
        Args:
            remote_path: Ruta del directorio remoto
            
        Returns:
            bool: True si el cambio fue exitoso
        """
        if not self.is_connected or not self.sftp_client:
            self.logger.error("No hay conexión establecida")
            return False
        
        try:
            self.sftp_client.chdir(remote_path)
            self.current_directory = self.sftp_client.getcwd() or remote_path
            self.logger.info(f"Directorio cambiado a: {self.current_directory}")
            return True
            
        except Exception as e:
            self.logger.error(f"Error al cambiar directorio: {str(e)}")
            return False
    
    def get_current_directory(self) -> str:
        """
        Obtiene el directorio de trabajo actual
        
        Returns:
            str: Ruta del directorio actual
        """
        if not self.is_connected or not self.sftp_client:
            return ""
        
        try:
            current = self.sftp_client.getcwd()
            if current:
                self.current_directory = current
            return self.current_directory
            
        except Exception as e:
            self.logger.error(f"Error al obtener directorio actual: {str(e)}")
            return self.current_directory
    
    def list_directory(self, remote_path: str = "") -> List[Dict[str, Any]]:
        """
        Lista archivos y directorios en la ruta especificada
        
        Args:
            remote_path: Ruta remota a listar (vacía para directorio actual)
            
        Returns:
            List[Dict]: Lista de archivos con sus atributos
        """
        if not self.is_connected or not self.sftp_client:
            self.logger.error("No hay conexión establecida")
            return []
        
        try:
            path = remote_path if remote_path else self.current_directory
            files_info = []
            
            # Obtener lista de archivos con atributos
            for file_attr in self.sftp_client.listdir_attr(path):
                file_info = {
                    'name': file_attr.filename,
                    'size': file_attr.st_size or 0,
                    'is_directory': stat.S_ISDIR(file_attr.st_mode or 0),
                    'modified_time': datetime.fromtimestamp(file_attr.st_mtime or 0),
                    'permissions': oct(file_attr.st_mode or 0)[-3:] if file_attr.st_mode else '000'
                }
                files_info.append(file_info)
            
            self.logger.info(f"Listado de {len(files_info)} elementos en {path}")
            return files_info
            
        except Exception as e:
            self.logger.error(f"Error al listar directorio: {str(e)}")
            return []
    
    def upload_file(self, local_path: str, remote_path: str) -> bool:
        """
        Sube un archivo al servidor SFTP
        
        Args:
            local_path: Ruta del archivo local
            remote_path: Ruta de destino en el servidor
            
        Returns:
            bool: True si la subida fue exitosa
        """
        if not self.is_connected or not self.sftp_client:
            self.logger.error("No hay conexión establecida")
            return False
        
        if not os.path.exists(local_path):
            self.logger.error(f"Archivo local no encontrado: {local_path}")
            return False
        
        try:
            self.sftp_client.put(local_path, remote_path)
            self.logger.info(f"Archivo subido: {local_path} -> {remote_path}")
            return True
            
        except Exception as e:
            self.logger.error(f"Error al subir archivo: {str(e)}")
            return False
    
    def download_file(self, remote_path: str, local_path: str) -> bool:
        """
        Descarga un archivo del servidor SFTP
        
        Args:
            remote_path: Ruta del archivo en el servidor
            local_path: Ruta de destino local
            
        Returns:
            bool: True si la descarga fue exitosa
        """
        if not self.is_connected or not self.sftp_client:
            self.logger.error("No hay conexión establecida")
            return False
        
        try:
            # Crear directorio local si no existe
            local_dir = os.path.dirname(local_path)
            if local_dir and not os.path.exists(local_dir):
                os.makedirs(local_dir)
            
            self.sftp_client.get(remote_path, local_path)
            self.logger.info(f"Archivo descargado: {remote_path} -> {local_path}")
            return True
            
        except Exception as e:
            self.logger.error(f"Error al descargar archivo: {str(e)}")
            return False
    
    def create_directory(self, remote_path: str) -> bool:
        """
        Crea un directorio en el servidor
        
        Args:
            remote_path: Ruta del directorio a crear
            
        Returns:
            bool: True si la creación fue exitosa
        """
        if not self.is_connected or not self.sftp_client:
            self.logger.error("No hay conexión establecida")
            return False
        
        try:
            self.sftp_client.mkdir(remote_path)
            self.logger.info(f"Directorio creado: {remote_path}")
            return True
            
        except Exception as e:
            self.logger.error(f"Error al crear directorio: {str(e)}")
            return False
    
    def delete_file(self, remote_path: str) -> bool:
        """
        Elimina un archivo del servidor
        
        Args:
            remote_path: Ruta del archivo a eliminar
            
        Returns:
            bool: True si la eliminación fue exitosa
        """
        if not self.is_connected or not self.sftp_client:
            self.logger.error("No hay conexión establecida")
            return False
        
        try:
            self.sftp_client.remove(remote_path)
            self.logger.info(f"Archivo eliminado: {remote_path}")
            return True
            
        except Exception as e:
            self.logger.error(f"Error al eliminar archivo: {str(e)}")
            return False
    
    def delete_directory(self, remote_path: str) -> bool:
        """
        Elimina un directorio del servidor
        
        Args:
            remote_path: Ruta del directorio a eliminar
            
        Returns:
            bool: True si la eliminación fue exitosa
        """
        if not self.is_connected or not self.sftp_client:
            self.logger.error("No hay conexión establecida")
            return False
        
        try:
            self.sftp_client.rmdir(remote_path)
            self.logger.info(f"Directorio eliminado: {remote_path}")
            return True
            
        except Exception as e:
            self.logger.error(f"Error al eliminar directorio: {str(e)}")
            return False
    
    def rename_file(self, old_path: str, new_path: str) -> bool:
        """
        Renombra o mueve un archivo en el servidor
        
        Args:
            old_path: Ruta actual del archivo
            new_path: Nueva ruta del archivo
            
        Returns:
            bool: True si el renombrado fue exitoso
        """
        if not self.is_connected or not self.sftp_client:
            self.logger.error("No hay conexión establecida")
            return False
        
        try:
            self.sftp_client.rename(old_path, new_path)
            self.logger.info(f"Archivo renombrado: {old_path} -> {new_path}")
            return True
            
        except Exception as e:
            self.logger.error(f"Error al renombrar archivo: {str(e)}")
            return False
    
    def file_exists(self, remote_path: str) -> bool:
        """
        Verifica si un archivo o directorio existe en el servidor
        
        Args:
            remote_path: Ruta a verificar
            
        Returns:
            bool: True si existe
        """
        if not self.is_connected or not self.sftp_client:
            return False
        
        try:
            self.sftp_client.stat(remote_path)
            return True
        except FileNotFoundError:
            return False
        except Exception as e:
            self.logger.error(f"Error al verificar existencia: {str(e)}")
            return False
    
    def get_file_info(self, remote_path: str) -> Optional[Dict[str, Any]]:
        """
        Obtiene información detallada de un archivo
        
        Args:
            remote_path: Ruta del archivo
            
        Returns:
            Dict con información del archivo o None si hay error
        """
        if not self.is_connected or not self.sftp_client:
            return None
        
        try:
            file_attr = self.sftp_client.stat(remote_path)
            
            return {
                'size': file_attr.st_size or 0,
                'is_directory': stat.S_ISDIR(file_attr.st_mode or 0),
                'modified_time': datetime.fromtimestamp(file_attr.st_mtime or 0),
                'permissions': oct(file_attr.st_mode or 0)[-3:] if file_attr.st_mode else '000',
                'owner_id': file_attr.st_uid or 0,
                'group_id': file_attr.st_gid or 0
            }
            
        except Exception as e:
            self.logger.error(f"Error al obtener información del archivo: {str(e)}")
            return None


# Instancia global para mantener la conexión
_global_connector: Optional[SFTPConnector] = None

def get_global_connector() -> SFTPConnector:
    """
    Obtiene la instancia global del conector SFTP
    
    Returns:
        SFTPConnector: Instancia global del conector
    """
    global _global_connector
    if _global_connector is None:
        _global_connector = SFTPConnector()
    return _global_connector