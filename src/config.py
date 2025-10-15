"""
Módulo de configuración para DLL SFTP Connector
Carga variables de entorno desde archivo .env y proporciona configuración centralizada
"""

import os
import logging
from pathlib import Path
from typing import Union, Any, Optional
from dotenv import load_dotenv


class Config:
    """
    Clase de configuración centralizada que carga variables de entorno
    y proporciona valores por defecto para toda la aplicación
    """

    def __init__(self, env_file: Optional[str] = None):
        """
        Inicializa la configuración cargando variables de entorno
        
        Args:
            env_file: Ruta específica al archivo .env (opcional)
        """
        self._load_environment(env_file)
        self._setup_logging()

    def _load_environment(self, env_file: Optional[str] = None) -> None:
        """
        Carga variables de entorno desde archivo .env
        
        Args:
            env_file: Ruta al archivo .env
        """
        if env_file is None:
            # Buscar .env en el directorio raíz del proyecto
            project_root = Path(__file__).parent.parent
            env_file = project_root / ".env"

        # Cargar variables de entorno desde .env
        if os.path.exists(env_file):
            load_dotenv(env_file, override=False)
            self._env_loaded = True
        else:
            self._env_loaded = False

    def _setup_logging(self) -> None:
        """
        Configura el sistema de logging basado en variables de entorno
        """
        log_level_str = self.get_env_var("LOG_LEVEL", "INFO")
        log_level = getattr(logging, log_level_str.upper(), logging.INFO)
        
        logging.basicConfig(
            level=log_level,
            format='%(asctime)s - %(name)s - %(levelname)s - %(message)s'
        )

    def get_env_var(self, key: str, default: Any = None) -> str:
        """
        Obtiene una variable de entorno con valor por defecto
        
        Args:
            key: Nombre de la variable de entorno
            default: Valor por defecto si no se encuentra
            
        Returns:
            Valor de la variable de entorno o valor por defecto
        """
        return os.getenv(key, default)

    def get_env_bool(self, key: str, default: bool = False) -> bool:
        """
        Obtiene una variable de entorno como booleano
        
        Args:
            key: Nombre de la variable de entorno
            default: Valor por defecto
            
        Returns:
            Valor booleano
        """
        value = self.get_env_var(key, str(default)).lower()
        return value in ('true', '1', 'yes', 'on')

    def get_env_int(self, key: str, default: int = 0) -> int:
        """
        Obtiene una variable de entorno como entero
        
        Args:
            key: Nombre de la variable de entorno
            default: Valor por defecto
            
        Returns:
            Valor entero
        """
        try:
            return int(self.get_env_var(key, str(default)))
        except ValueError:
            return default

    # =============================================================================
    # CONFIGURACIÓN DE LOGGING
    # =============================================================================

    @property
    def log_level(self) -> str:
        """Nivel de logging"""
        return self.get_env_var("LOG_LEVEL", "INFO")

    @property
    def log_file_path(self) -> str:
        """Ruta del archivo de log"""
        return self.get_env_var("LOG_FILE_PATH", "logs/sftp_connector.log")

    @property
    def log_max_size(self) -> int:
        """Tamaño máximo del archivo de log en bytes"""
        return self.get_env_int("LOG_MAX_SIZE", 10 * 1024 * 1024)  # 10MB

    @property
    def log_backup_count(self) -> int:
        """Número de archivos de backup de logs"""
        return self.get_env_int("LOG_BACKUP_COUNT", 5)

    # =============================================================================
    # CONFIGURACIÓN SFTP POR DEFECTO
    # =============================================================================

    @property
    def default_sftp_server(self) -> str:
        """Servidor SFTP por defecto"""
        return self.get_env_var("DEFAULT_SFTP_SERVER", "test.rebex.net")

    @property
    def default_sftp_port(self) -> int:
        """Puerto SFTP por defecto"""
        return self.get_env_int("DEFAULT_SFTP_PORT", 22)

    @property
    def default_sftp_username(self) -> str:
        """Usuario SFTP por defecto"""
        return self.get_env_var("DEFAULT_SFTP_USERNAME", "demo")

    @property
    def default_sftp_password(self) -> str:
        """Contraseña SFTP por defecto"""
        return self.get_env_var("DEFAULT_SFTP_PASSWORD", "password")

    @property
    def default_sftp_timeout(self) -> int:
        """Timeout SFTP por defecto en segundos"""
        return self.get_env_int("DEFAULT_SFTP_TIMEOUT", 30)

    # =============================================================================
    # CONFIGURACIÓN DE COMPILACIÓN
    # =============================================================================

    @property
    def build_target_arch(self) -> str:
        """Arquitectura objetivo para compilación"""
        return self.get_env_var("BUILD_TARGET_ARCH", "x86")

    @property
    def build_debug_mode(self) -> bool:
        """Modo debug para compilación"""
        return self.get_env_bool("BUILD_DEBUG_MODE", False)

    @property
    def build_output_dir(self) -> str:
        """Directorio de salida para compilación"""
        return self.get_env_var("BUILD_OUTPUT_DIR", "build/dll")

    # =============================================================================
    # CONFIGURACIÓN DE PRUEBAS
    # =============================================================================

    @property
    def test_server(self) -> str:
        """Servidor para pruebas"""
        return self.get_env_var("TEST_SERVER", "test.rebex.net")

    @property
    def test_port(self) -> int:
        """Puerto para pruebas"""
        return self.get_env_int("TEST_PORT", 22)

    @property
    def test_username(self) -> str:
        """Usuario para pruebas"""
        return self.get_env_var("TEST_USERNAME", "demo")

    @property
    def test_password(self) -> str:
        """Contraseña para pruebas"""
        return self.get_env_var("TEST_PASSWORD", "password")

    # =============================================================================
    # CONFIGURACIÓN DE DESARROLLO
    # =============================================================================

    @property
    def development_mode(self) -> bool:
        """Modo de desarrollo activado"""
        return self.get_env_bool("DEVELOPMENT_MODE", False)

    @property
    def enable_detailed_logging(self) -> bool:
        """Logging detallado habilitado"""
        return self.get_env_bool("ENABLE_DETAILED_LOGGING", False)

    @property
    def mock_connections(self) -> bool:
        """Usar conexiones mock para pruebas"""
        return self.get_env_bool("MOCK_CONNECTIONS", False)

    # =============================================================================
    # RUTAS DE ARCHIVOS DE PRUEBA
    # =============================================================================

    @property
    def test_upload_file(self) -> str:
        """Archivo local para pruebas de subida"""
        return self.get_env_var("TEST_UPLOAD_FILE", "test_upload.txt")

    @property
    def test_download_file(self) -> str:
        """Archivo para pruebas de descarga"""
        return self.get_env_var("TEST_DOWNLOAD_FILE", "test_download.txt")

    @property
    def test_directory(self) -> str:
        """Directorio para pruebas"""
        return self.get_env_var("TEST_DIRECTORY", "test_directory")

    # =============================================================================
    # CONFIGURACIÓN DE PYINSTALLER
    # =============================================================================

    @property
    def pyinstaller_debug(self) -> bool:
        """Debug mode para PyInstaller"""
        return self.get_env_bool("PYINSTALLER_DEBUG", False)

    @property
    def pyinstaller_console(self) -> bool:
        """Mostrar consola en PyInstaller"""
        return self.get_env_bool("PYINSTALLER_CONSOLE", False)

    @property
    def pyinstaller_upx(self) -> bool:
        """Usar UPX compression en PyInstaller"""
        return self.get_env_bool("PYINSTALLER_UPX", True)

    # =============================================================================
    # MÉTODOS DE UTILIDAD
    # =============================================================================

    def is_env_loaded(self) -> bool:
        """
        Verifica si se cargó un archivo .env
        
        Returns:
            True si se cargó archivo .env, False si solo se usan variables del sistema
        """
        return self._env_loaded

    def get_all_config(self) -> dict:
        """
        Obtiene toda la configuración actual como diccionario
        
        Returns:
            Diccionario con toda la configuración
        """
        return {
            # Logging
            'log_level': self.log_level,
            'log_file_path': self.log_file_path,
            'log_max_size': self.log_max_size,
            'log_backup_count': self.log_backup_count,
            
            # SFTP
            'default_sftp_server': self.default_sftp_server,
            'default_sftp_port': self.default_sftp_port,
            'default_sftp_username': self.default_sftp_username,
            'default_sftp_timeout': self.default_sftp_timeout,
            
            # Build
            'build_target_arch': self.build_target_arch,
            'build_debug_mode': self.build_debug_mode,
            'build_output_dir': self.build_output_dir,
            
            # Tests
            'test_server': self.test_server,
            'test_port': self.test_port,
            'test_username': self.test_username,
            
            # Development
            'development_mode': self.development_mode,
            'enable_detailed_logging': self.enable_detailed_logging,
            'mock_connections': self.mock_connections,
            
            # Files
            'test_upload_file': self.test_upload_file,
            'test_download_file': self.test_download_file,
            'test_directory': self.test_directory,
            
            # PyInstaller
            'pyinstaller_debug': self.pyinstaller_debug,
            'pyinstaller_console': self.pyinstaller_console,
            'pyinstaller_upx': self.pyinstaller_upx,
        }

    def __repr__(self) -> str:
        """Representación string de la configuración"""
        return f"Config(env_loaded={self._env_loaded}, development_mode={self.development_mode})"


# Instancia global de configuración
_global_config: Optional[Config] = None


def get_config(env_file: Optional[str] = None) -> Config:
    """
    Obtiene la instancia global de configuración (singleton)
    
    Args:
        env_file: Ruta al archivo .env (solo se usa en primera llamada)
        
    Returns:
        Instancia global de configuración
    """
    global _global_config
    if _global_config is None:
        _global_config = Config(env_file)
    return _global_config


def reload_config(env_file: Optional[str] = None) -> Config:
    """
    Recarga la configuración forzando nueva instancia
    
    Args:
        env_file: Ruta al archivo .env
        
    Returns:
        Nueva instancia de configuración
    """
    global _global_config
    _global_config = Config(env_file)
    return _global_config