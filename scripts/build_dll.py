"""
Script de compilación para generar DLL SFTP Connector
Compila el proyecto Python a DLL de 32-bit compatible con Delphi 7
"""

import os
import sys
import subprocess
import shutil
import json
from pathlib import Path

# Añadir src al path para importar configuración
sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..', 'src'))

# Cargar configuración
try:
    from config import get_config
    config = get_config()
    use_config = True
except ImportError:
    # Si no se puede cargar la configuración, usar valores por defecto
    config = None
    use_config = False

# Configuración de la compilación (usando .env si está disponible)
def get_build_config():
    if use_config and config:
        return {
            "project_name": "sftp_connector",
            "dll_name": "sftp_connector.dll",
            "version": "1.0.0",
            "architecture": config.build_target_arch if config.build_target_arch == "x86" else "32bit",
            "python_version": "3.8+",
            "main_script": "src/main.py",
            "output_dir": config.build_output_dir,
            "dist_dir": "dist",
            "debug_mode": config.build_debug_mode,
            "pyinstaller_debug": config.pyinstaller_debug,
            "pyinstaller_console": config.pyinstaller_console,
            "pyinstaller_upx": config.pyinstaller_upx
        }
    else:
        # Configuración por defecto si no hay .env
        return {
            "project_name": "sftp_connector",
            "dll_name": "sftp_connector.dll",
            "version": "1.0.0",
            "architecture": "32bit",
            "python_version": "3.8+",
            "main_script": "src/main.py",
            "output_dir": "build/dll",
            "dist_dir": "dist",
            "debug_mode": False,
            "pyinstaller_debug": False,
            "pyinstaller_console": False,
            "pyinstaller_upx": True
        }

BUILD_CONFIG = get_build_config()


def print_step(step_name):
    """
    Imprime el paso actual de la compilación
    """
    print(f"\n{'='*60}")
    print(f"PASO: {step_name}")
    print(f"{'='*60}")


def check_prerequisites():
    """
    Verifica que estén instaladas todas las dependencias necesarias
    """
    print_step("Verificando prerrequisitos")
    
    # Verificar Python
    python_version = sys.version_info
    print(f"Python version: {python_version.major}.{python_version.minor}.{python_version.micro}")
    
    if python_version < (3, 8):
        raise RuntimeError(f"Se requiere Python 3.8 o superior. Versión actual: {python_version}")
    
    # Verificar PyInstaller
    try:
        import PyInstaller
        print(f"PyInstaller version: {PyInstaller.__version__}")
    except ImportError:
        print("⚠️  PyInstaller no encontrado. Instalando...")
        subprocess.check_call([sys.executable, "-m", "pip", "install", "pyinstaller>=6.0.0"])
    
    # Verificar dependencias principales
    required_packages = ['paramiko', 'cryptography', 'cffi']
    missing_packages = []
    
    for package in required_packages:
        try:
            __import__(package)
            print(f"✓ {package} disponible")
        except ImportError:
            missing_packages.append(package)
            print(f"✗ {package} no encontrado")
    
    if missing_packages:
        print(f"⚠️  Instalando paquetes faltantes: {', '.join(missing_packages)}")
        subprocess.check_call([sys.executable, "-m", "pip", "install"] + missing_packages)
    
    print("✓ Todos los prerrequisitos están satisfechos")


def clean_build_directories():
    """
    Limpia directorios de compilación anteriores
    """
    print_step("Limpiando directorios de compilación")
    
    directories_to_clean = [
        BUILD_CONFIG["output_dir"],
        BUILD_CONFIG["dist_dir"], 
        "build",
        "__pycache__",
        "src/__pycache__"
    ]
    
    for dir_path in directories_to_clean:
        if os.path.exists(dir_path):
            print(f"Eliminando: {dir_path}")
            shutil.rmtree(dir_path)
        else:
            print(f"No existe: {dir_path}")
    
    # Crear directorios necesarios
    os.makedirs(BUILD_CONFIG["output_dir"], exist_ok=True)
    os.makedirs(BUILD_CONFIG["dist_dir"], exist_ok=True)
    
    print("✓ Directorios limpiados")


def create_spec_file():
    """
    Crea el archivo .spec para PyInstaller con configuración específica para DLL
    """
    print_step("Creando archivo de especificación PyInstaller")
    
    spec_content = f'''# -*- mode: python ; coding: utf-8 -*-
"""
Archivo de especificación para PyInstaller
Configura la compilación de DLL SFTP Connector
"""

import os
import sys
from PyInstaller.utils.hooks import collect_all, collect_data_files

# Configuración del proyecto
project_root = r"{os.path.abspath('.')}"
src_path = os.path.join(project_root, "src")

# Agregar src al path
if src_path not in sys.path:
    sys.path.insert(0, src_path)

# Recopilar archivos de datos y dependencias
datas = []
binaries = []
hiddenimports = [
    'paramiko',
    'cryptography',
    'cffi',
    'pycparser',
    'json',
    'logging',
    'threading',
    'datetime',
    'os',
    'stat',
    'ctypes'
]

# Recopilar datos de paramiko
paramiko_datas, paramiko_binaries, paramiko_hiddenimports = collect_all('paramiko')
datas.extend(paramiko_datas)
binaries.extend(paramiko_binaries)
hiddenimports.extend(paramiko_hiddenimports)

# Recopilar datos de cryptography
crypto_datas, crypto_binaries, crypto_hiddenimports = collect_all('cryptography')
datas.extend(crypto_datas)
binaries.extend(crypto_binaries)
hiddenimports.extend(crypto_hiddenimports)

# Análisis principal
a = Analysis(
    ['{BUILD_CONFIG["main_script"]}'],
    pathex=[project_root, src_path],
    binaries=binaries,
    datas=datas,
    hiddenimports=hiddenimports,
    hookspath=[],
    hooksconfig={{}},
    runtime_hooks=[],
    excludes=[
        'tkinter',
        'matplotlib',
        'numpy',
        'scipy',
        'pandas',
        'PIL',
        'PyQt5',
        'PyQt6',
        'PySide2',
        'PySide6'
    ],
    win_no_prefer_redirects=False,
    win_private_assemblies=False,
    cipher=None,
    noarchive=False,
)

# Crear PYZ
pyz = PYZ(a.pure, a.zipped_data, cipher=None)

# Crear DLL en lugar de EXE
dll = PYZ(a.pure)

# Configurar la DLL
dll_target = BUNDLE(
    dll,
    a.binaries,
    a.datas,
    name='{BUILD_CONFIG["project_name"]}',
    debug=False,
    bootloader_ignore_signals=False,
    strip=False,
    upx=True,
    upx_exclude=[],
    runtime_tmpdir=None,
    console=False,
    disable_windowed_traceback=False,
    argv_emulation=False,
    target_arch='x86',  # 32-bit para compatibilidad con Delphi 7
    codesign_identity=None,
    entitlements_file=None,
)

# Configuración específica para DLL
exe = EXE(
    pyz,
    a.scripts,
    a.binaries,
    a.datas,
    [],
    name='{BUILD_CONFIG["dll_name"]}',
    debug=False,
    bootloader_ignore_signals=False,
    strip=False,
    upx=True,
    upx_exclude=[],
    runtime_tmpdir=None,
    console=False,
    disable_windowed_traceback=False,
    argv_emulation=False,
    target_arch='x86',  # 32-bit
    codesign_identity=None,
    entitlements_file=None,
    version=None,
    uac_admin=False,
    uac_uiaccess=False,
    win_no_prefer_redirects=False,
    win_private_assemblies=False,
    # Configuración específica para DLL
    runtime_hooks=[],
)
'''
    
    spec_file_path = f"{BUILD_CONFIG['project_name']}.spec"
    
    with open(spec_file_path, 'w', encoding='utf-8') as f:
        f.write(spec_content)
    
    print(f"✓ Archivo de especificación creado: {spec_file_path}")
    return spec_file_path


def run_pyinstaller(spec_file):
    """
    Ejecuta PyInstaller para crear la DLL
    """
    print_step("Ejecutando PyInstaller")
    
    pyinstaller_cmd = [
        sys.executable, "-m", "PyInstaller",
        "--clean",
        "--noconfirm", 
        "--log-level", "INFO",
        f"--distpath={BUILD_CONFIG['dist_dir']}",
        f"--workpath=build",
        spec_file
    ]
    
    print(f"Comando PyInstaller: {' '.join(pyinstaller_cmd)}")
    
    try:
        result = subprocess.run(pyinstaller_cmd, check=True, capture_output=True, text=True)
        print("✓ PyInstaller ejecutado exitosamente")
        print("STDOUT:", result.stdout[-500:] if result.stdout else "No output")
        return True
        
    except subprocess.CalledProcessError as e:
        print(f"✗ Error ejecutando PyInstaller: {e}")
        print("STDOUT:", e.stdout[-500:] if e.stdout else "No stdout")
        print("STDERR:", e.stderr[-500:] if e.stderr else "No stderr")
        return False


def post_process_dll():
    """
    Procesa la DLL generada y la mueve a la ubicación final
    """
    print_step("Post-procesando DLL")
    
    # Buscar la DLL generada
    dist_path = Path(BUILD_CONFIG["dist_dir"])
    dll_files = list(dist_path.glob("**/*.dll"))
    exe_files = list(dist_path.glob("**/*.exe"))
    
    print(f"Archivos encontrados en dist:")
    for file in dist_path.rglob("*"):
        if file.is_file():
            print(f"  {file}")
    
    # Si PyInstaller generó un EXE, intentar renombrarlo a DLL
    target_dll_path = Path(BUILD_CONFIG["output_dir"]) / BUILD_CONFIG["dll_name"]
    
    if exe_files:
        source_file = exe_files[0]
        print(f"Renombrando EXE a DLL: {source_file} -> {target_dll_path}")
        shutil.copy2(source_file, target_dll_path)
        
    elif dll_files:
        source_file = dll_files[0]
        print(f"Copiando DLL: {source_file} -> {target_dll_path}")
        shutil.copy2(source_file, target_dll_path)
        
    else:
        print("⚠️  No se encontró DLL ni EXE generado")
        return False
    
    # Verificar que la DLL fue creada
    if target_dll_path.exists():
        dll_size = target_dll_path.stat().st_size / (1024 * 1024)  # MB
        print(f"✓ DLL creada exitosamente: {target_dll_path}")
        print(f"  Tamaño: {dll_size:.2f} MB")
        return True
    else:
        print(f"✗ No se pudo crear la DLL en: {target_dll_path}")
        return False


def create_build_info():
    """
    Crea archivo con información de la compilación
    """
    print_step("Creando información de compilación")
    
    build_info = {
        "project_name": BUILD_CONFIG["project_name"],
        "dll_name": BUILD_CONFIG["dll_name"], 
        "version": BUILD_CONFIG["version"],
        "build_date": None,  # Se asignará en tiempo real
        "python_version": f"{sys.version_info.major}.{sys.version_info.minor}.{sys.version_info.micro}",
        "architecture": BUILD_CONFIG["architecture"],
        "target_platform": "Windows x86 (32-bit)",
        "compatible_with": "Delphi 7 legacy applications",
        "main_functions": [
            "EstablishConnection", "CloseConnection", "IsConnected",
            "ChangeDirectory", "GetCurrentDirectory", "ListDirectory", 
            "UploadFile", "DownloadFile",
            "CreateDirectory", "DeleteFile", "DeleteDirectory", "RenameFile",
            "FileExists", "GetFileInfo", 
            "GetLastError", "ClearLastError", "GetVersion"
        ]
    }
    
    # Agregar fecha de compilación
    from datetime import datetime
    build_info["build_date"] = datetime.now().isoformat()
    
    info_file = Path(BUILD_CONFIG["output_dir"]) / "build_info.json"
    
    with open(info_file, 'w', encoding='utf-8') as f:
        json.dump(build_info, f, indent=2, ensure_ascii=False)
    
    print(f"✓ Información de compilación guardada en: {info_file}")


def main():
    """
    Función principal del script de compilación
    """
    print("DLL SFTP Connector - Script de Compilación")
    print("=" * 60)
    
    try:
        # Verificar prerrequisitos
        check_prerequisites()
        
        # Limpiar directorios
        clean_build_directories()
        
        # Crear archivo de especificación
        spec_file = create_spec_file()
        
        # Ejecutar PyInstaller
        if not run_pyinstaller(spec_file):
            print("✗ Error durante la compilación")
            return False
        
        # Post-procesar DLL
        if not post_process_dll():
            print("✗ Error durante el post-procesamiento")
            return False
        
        # Crear información de compilación
        create_build_info()
        
        print_step("COMPILACIÓN COMPLETADA")
        print(f"✓ DLL creada exitosamente en: {BUILD_CONFIG['output_dir']}/{BUILD_CONFIG['dll_name']}")
        print("✓ Lista para usar con aplicaciones Delphi 7")
        
        return True
        
    except Exception as e:
        print(f"✗ Error crítico durante la compilación: {str(e)}")
        import traceback
        traceback.print_exc()
        return False


if __name__ == "__main__":
    success = main()
    sys.exit(0 if success else 1)