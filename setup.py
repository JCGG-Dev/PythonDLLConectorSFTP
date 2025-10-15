"""
Setup script para DLL Conector SFTP
Configuración para crear DLL compatible con aplicaciones Delphi 7
"""

from setuptools import setup, find_packages
import os

# Leer el archivo README para descripción larga
current_dir = os.path.dirname(os.path.abspath(__file__))
with open(os.path.join(current_dir, "README.md"), "r", encoding="utf-8") as fh:
    long_description = fh.read()

# Leer dependencias desde requirements.txt
with open(os.path.join(current_dir, "requirements.txt"), "r", encoding="utf-8") as f:
    requirements = [line.strip() for line in f if line.strip() and not line.startswith("#")]

setup(
    name="dll-conector-sftp",
    version="1.0.0",
    author="Proyecto DLL SFTP",
    description="DLL para conexiones SFTP compatible con aplicaciones legacy Delphi 7",
    long_description=long_description,
    long_description_content_type="text/markdown",
    packages=find_packages(where="src"),
    package_dir={"": "src"},
    classifiers=[
        "Development Status :: 4 - Beta",
        "Intended Audience :: Developers",
        "License :: OSI Approved :: MIT License",
        "Operating System :: Microsoft :: Windows",
        "Programming Language :: Python :: 3",
        "Programming Language :: Python :: 3.8",
        "Programming Language :: Python :: 3.9",
        "Programming Language :: Python :: 3.10",
        "Programming Language :: Python :: 3.11",
        "Topic :: Internet :: File Transfer Protocol (FTP)",
        "Topic :: Software Development :: Libraries :: Python Modules",
    ],
    python_requires=">=3.8",
    install_requires=requirements,
    extras_require={
        "dev": [
            "pytest>=7.4.0",
            "pytest-cov>=4.1.0",
            "black>=23.7.0",
            "flake8>=6.0.0",
        ]
    },
    entry_points={
        "console_scripts": [
            "build-sftp-dll=scripts.build_dll:main",
        ],
    },
    include_package_data=True,
    zip_safe=False,  # Importante para DLLs
    options={
        "build_ext": {
            "inplace": True,
        }
    }
)