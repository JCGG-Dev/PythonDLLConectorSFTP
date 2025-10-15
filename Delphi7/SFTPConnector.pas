unit SFTPConnector;

{
  Unidad para importar funciones de la DLL SFTP Connector
  Compatible con Delphi 7 - Declaraciones de todas las funciones exportadas
  
  Proyecto: DLL Conector SFTP
  Versión: 1.0.0
  Plataforma: Windows 32-bit
  Compatible con: Delphi 7 y aplicaciones legacy
}

interface

const
  // Nombre de la DLL
  SFTP_DLL_NAME = 'sftp_connector.dll';
  
  // Códigos de retorno estándar
  SFTP_SUCCESS = 1;
  SFTP_FAILURE = 0;

type
  // Tipos de datos compatibles con la DLL
  TDllResult = Integer;
  TDllBoolean = Integer;

// =============================================================================
// FUNCIONES DE CONEXIÓN Y GESTIÓN
// =============================================================================

{
  Establece una conexión SFTP con el servidor especificado
  @param hostname Dirección del servidor SFTP
  @param port Puerto del servidor (normalmente 22)
  @param username Nombre de usuario para autenticación
  @param password Contraseña para autenticación  
  @param timeout Tiempo límite de conexión en segundos
  @return SFTP_SUCCESS si éxito, SFTP_FAILURE si fallo
}
function EstablishConnection(hostname: PAnsiChar; port: Integer; 
                           username: PAnsiChar; password: PAnsiChar; 
                           timeout: Integer): TDllResult; stdcall; 
                           external SFTP_DLL_NAME;

{
  Cierra la conexión SFTP actual
  @return SFTP_SUCCESS si éxito, SFTP_FAILURE si fallo
}
function CloseConnection(): TDllResult; stdcall; 
                          external SFTP_DLL_NAME;

{
  Verifica si hay una conexión SFTP activa
  @return SFTP_SUCCESS si conectado, SFTP_FAILURE si no conectado
}
function IsConnected(): TDllBoolean; stdcall; 
                      external SFTP_DLL_NAME;

// =============================================================================
// FUNCIONES DE NAVEGACIÓN  
// =============================================================================

{
  Cambia el directorio de trabajo remoto
  @param remote_path Ruta del directorio remoto
  @return SFTP_SUCCESS si éxito, SFTP_FAILURE si fallo
}
function ChangeDirectory(remote_path: PAnsiChar): TDllResult; stdcall; 
                       external SFTP_DLL_NAME;

{
  Obtiene el directorio de trabajo actual
  @return Puntero a string con la ruta actual
  @note El string devuelto debe ser copiado inmediatamente, no almacenar el puntero
}
function GetCurrentDirectory(): PAnsiChar; stdcall; 
                              external SFTP_DLL_NAME;

{
  Lista archivos y directorios en formato JSON
  @param remote_path Ruta a listar (vacía para directorio actual)
  @return JSON con información de archivos
  @note El JSON contiene un array con objetos que tienen: name, size, is_directory, modified_time, permissions
}
function ListDirectory(remote_path: PAnsiChar): PAnsiChar; stdcall; 
                     external SFTP_DLL_NAME;

// =============================================================================
// FUNCIONES DE TRANSFERENCIA DE ARCHIVOS
// =============================================================================

{
  Sube un archivo al servidor SFTP
  @param local_path Ruta del archivo local
  @param remote_path Ruta de destino en el servidor
  @return SFTP_SUCCESS si éxito, SFTP_FAILURE si fallo
}
function UploadFile(local_path: PAnsiChar; remote_path: PAnsiChar): TDllResult; stdcall; 
                  external SFTP_DLL_NAME;

{
  Descarga un archivo del servidor SFTP
  @param remote_path Ruta del archivo en el servidor
  @param local_path Ruta de destino local
  @return SFTP_SUCCESS si éxito, SFTP_FAILURE si fallo
}
function DownloadFile(remote_path: PAnsiChar; local_path: PAnsiChar): TDllResult; stdcall; 
                    external SFTP_DLL_NAME;

// =============================================================================
// FUNCIONES DE GESTIÓN DE ARCHIVOS Y DIRECTORIOS
// =============================================================================

{
  Crea un directorio en el servidor
  @param remote_path Ruta del directorio a crear
  @return SFTP_SUCCESS si éxito, SFTP_FAILURE si fallo
}
function CreateDirectory(remote_path: PAnsiChar): TDllResult; stdcall; 
                       external SFTP_DLL_NAME;

{
  Elimina un archivo del servidor
  @param remote_path Ruta del archivo a eliminar
  @return SFTP_SUCCESS si éxito, SFTP_FAILURE si fallo
}
function DeleteFile(remote_path: PAnsiChar): TDllResult; stdcall; 
                  external SFTP_DLL_NAME;

{
  Elimina un directorio del servidor
  @param remote_path Ruta del directorio a eliminar
  @return SFTP_SUCCESS si éxito, SFTP_FAILURE si fallo
  @note El directorio debe estar vacío para poder ser eliminado
}
function DeleteDirectory(remote_path: PAnsiChar): TDllResult; stdcall; 
                       external SFTP_DLL_NAME;

{
  Renombra o mueve un archivo en el servidor
  @param old_path Ruta actual del archivo
  @param new_path Nueva ruta del archivo
  @return SFTP_SUCCESS si éxito, SFTP_FAILURE si fallo
}
function RenameFile(old_path: PAnsiChar; new_path: PAnsiChar): TDllResult; stdcall; 
                  external SFTP_DLL_NAME;

// =============================================================================
// FUNCIONES DE INFORMACIÓN
// =============================================================================

{
  Verifica si un archivo o directorio existe en el servidor
  @param remote_path Ruta a verificar
  @return SFTP_SUCCESS si existe, SFTP_FAILURE si no existe
}
function FileExists(remote_path: PAnsiChar): TDllBoolean; stdcall; 
                  external SFTP_DLL_NAME;

{
  Obtiene información detallada de un archivo en formato JSON
  @param remote_path Ruta del archivo
  @return JSON con información del archivo
  @note El JSON contiene: size, is_directory, modified_time, permissions, owner_id, group_id
}
function GetFileInfo(remote_path: PAnsiChar): PAnsiChar; stdcall; 
                   external SFTP_DLL_NAME;

// =============================================================================
// FUNCIONES DE UTILIDAD
// =============================================================================

{
  Obtiene el último mensaje de error ocurrido
  @return Último mensaje de error
  @note Útil para debugging y manejo de errores detallado
}
function GetLastError(): PAnsiChar; stdcall; 
                       external SFTP_DLL_NAME;

{
  Limpia el último mensaje de error
  @note Recomendado llamar después de manejar un error
}
procedure ClearLastError(); stdcall; 
                          external SFTP_DLL_NAME;

{
  Obtiene la versión de la DLL
  @return String con la versión (ej: "1.0.0")
}
function GetVersion(): PAnsiChar; stdcall; 
                     external SFTP_DLL_NAME;

// =============================================================================
// FUNCIONES DE UTILIDAD ADICIONALES (Implementadas en Pascal)
// =============================================================================

{
  Convierte el resultado de la DLL a Boolean
  @param dllResult Resultado devuelto por función de la DLL
  @return True si éxito, False si fallo
}
function DllResultToBool(dllResult: TDllResult): Boolean;

{
  Copia de forma segura un string devuelto por la DLL
  @param dllString Puntero al string de la DLL
  @return Copia segura del string
  @note Siempre usar esta función para obtener strings de la DLL
}
function SafeCopyDllString(dllString: PAnsiChar): AnsiString;

{
  Verifica si la DLL está disponible y cargada
  @return True si la DLL puede ser utilizada
}
function IsDllAvailable(): Boolean;

implementation

uses
  SysUtils, Windows;

// =============================================================================
// IMPLEMENTACIÓN DE FUNCIONES DE UTILIDAD
// =============================================================================

function DllResultToBool(dllResult: TDllResult): Boolean;
begin
  Result := (dllResult = SFTP_SUCCESS);
end;

function SafeCopyDllString(dllString: PAnsiChar): AnsiString;
begin
  if Assigned(dllString) then
    Result := AnsiString(dllString)
  else
    Result := '';
end;

function IsDllAvailable(): Boolean;
var
  DllHandle: HMODULE;
begin
  Result := False;
  try
    // Intentar cargar la DLL
    DllHandle := LoadLibrary(PChar(SFTP_DLL_NAME));
    if DllHandle <> 0 then
    begin
      Result := True;
      FreeLibrary(DllHandle);
    end;
  except
    Result := False;
  end;
end;

end.