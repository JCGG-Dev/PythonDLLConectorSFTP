unit TestConfig;

{
  Configuración de pruebas para la aplicación SFTP Tester
  Contiene configuraciones predeterminadas para testing
  
  Proyecto: DLL Conector SFTP  
  Versión: 1.0.0
  Compatible con: Delphi 7
}

interface

const
  // Configuración del servidor SFTP público para pruebas
  DEFAULT_SERVER = 'test.rebex.net';     // Servidor SFTP público gratuito
  DEFAULT_PORT = 22;                     // Puerto estándar SFTP
  DEFAULT_USER = 'demo';                 // Usuario de prueba
  DEFAULT_PASSWORD = 'password';         // Contraseña de prueba
  DEFAULT_TIMEOUT = 30;                  // Timeout por defecto en segundos
  
  // Configuración alternativa (comentada)
  // Si el servidor público no está disponible, se pueden usar estas configuraciones:
  {
  ALT_SERVER = 'demo.wftpserver.com';
  ALT_PORT = 2222;
  ALT_USER = 'demo';
  ALT_PASSWORD = 'demo';
  }
  
  // Rutas de prueba
  TEST_UPLOAD_FILE = 'test_upload.txt';  // Archivo local para probar subida
  TEST_DOWNLOAD_FILE = 'test_download.txt'; // Archivo para probar descarga
  TEST_REMOTE_DIR = 'test_directory';     // Directorio para crear/eliminar
  
  // Configuración de interfaz
  DEFAULT_LOG_LINES = 1000;              // Máximo número de líneas en log
  REFRESH_INTERVAL = 1000;               // Intervalo de actualización en ms

type
  // Configuración de conexión
  TConnectionConfig = record
    Server: string;
    Port: Integer;
    Username: string;
    Password: string;
    Timeout: Integer;
  end;
  
  // Configuración de pruebas
  TTestConfig = record
    Connection: TConnectionConfig;
    LocalTestFile: string;
    RemoteTestFile: string;
    TestDirectory: string;
    LogMaxLines: Integer;
  end;

// Funciones de configuración
function GetDefaultConfig(): TTestConfig;
function GetAlternativeConfig(): TTestConfig;
procedure SaveConfigToFile(const Config: TTestConfig; const FileName: string);
function LoadConfigFromFile(const FileName: string): TTestConfig;
function CreateTestFile(const FileName: string; const Content: string = ''): Boolean;

implementation

uses
  SysUtils, IniFiles;

// =============================================================================
// FUNCIONES DE CONFIGURACIÓN
// =============================================================================

function GetDefaultConfig(): TTestConfig;
begin
  // Configuración por defecto usando servidor público
  Result.Connection.Server := DEFAULT_SERVER;
  Result.Connection.Port := DEFAULT_PORT;
  Result.Connection.Username := DEFAULT_USER;
  Result.Connection.Password := DEFAULT_PASSWORD;
  Result.Connection.Timeout := DEFAULT_TIMEOUT;
  
  Result.LocalTestFile := TEST_UPLOAD_FILE;
  Result.RemoteTestFile := TEST_DOWNLOAD_FILE;
  Result.TestDirectory := TEST_REMOTE_DIR;
  Result.LogMaxLines := DEFAULT_LOG_LINES;
end;

function GetAlternativeConfig(): TTestConfig;
begin
  // Configuración alternativa (personalizable)
  Result := GetDefaultConfig();
  
  // Modificar valores si se necesita configuración alternativa
  // Result.Connection.Server := ALT_SERVER;
  // Result.Connection.Port := ALT_PORT;
  // Result.Connection.Username := ALT_USER;
  // Result.Connection.Password := ALT_PASSWORD;
end;

procedure SaveConfigToFile(const Config: TTestConfig; const FileName: string);
var
  IniFile: TIniFile;
begin
  IniFile := TIniFile.Create(FileName);
  try
    // Guardar configuración de conexión
    IniFile.WriteString('Connection', 'Server', Config.Connection.Server);
    IniFile.WriteInteger('Connection', 'Port', Config.Connection.Port);
    IniFile.WriteString('Connection', 'Username', Config.Connection.Username);
    IniFile.WriteString('Connection', 'Password', Config.Connection.Password);
    IniFile.WriteInteger('Connection', 'Timeout', Config.Connection.Timeout);
    
    // Guardar configuración de archivos de prueba
    IniFile.WriteString('Files', 'LocalTestFile', Config.LocalTestFile);
    IniFile.WriteString('Files', 'RemoteTestFile', Config.RemoteTestFile);
    IniFile.WriteString('Files', 'TestDirectory', Config.TestDirectory);
    
    // Guardar configuración de interfaz
    IniFile.WriteInteger('Interface', 'LogMaxLines', Config.LogMaxLines);
  finally
    IniFile.Free;
  end;
end;

function LoadConfigFromFile(const FileName: string): TTestConfig;
var
  IniFile: TIniFile;
begin
  if not FileExists(FileName) then
  begin
    // Si no existe el archivo, devolver configuración por defecto
    Result := GetDefaultConfig();
    Exit;
  end;
  
  IniFile := TIniFile.Create(FileName);
  try
    // Cargar configuración de conexión
    Result.Connection.Server := IniFile.ReadString('Connection', 'Server', DEFAULT_SERVER);
    Result.Connection.Port := IniFile.ReadInteger('Connection', 'Port', DEFAULT_PORT);
    Result.Connection.Username := IniFile.ReadString('Connection', 'Username', DEFAULT_USER);
    Result.Connection.Password := IniFile.ReadString('Connection', 'Password', DEFAULT_PASSWORD);
    Result.Connection.Timeout := IniFile.ReadInteger('Connection', 'Timeout', DEFAULT_TIMEOUT);
    
    // Cargar configuración de archivos de prueba
    Result.LocalTestFile := IniFile.ReadString('Files', 'LocalTestFile', TEST_UPLOAD_FILE);
    Result.RemoteTestFile := IniFile.ReadString('Files', 'RemoteTestFile', TEST_DOWNLOAD_FILE);
    Result.TestDirectory := IniFile.ReadString('Files', 'TestDirectory', TEST_REMOTE_DIR);
    
    // Cargar configuración de interfaz
    Result.LogMaxLines := IniFile.ReadInteger('Interface', 'LogMaxLines', DEFAULT_LOG_LINES);
  finally
    IniFile.Free;
  end;
end;

function CreateTestFile(const FileName: string; const Content: string = ''): Boolean;
var
  FileHandle: TextFile;
  TestContent: string;
begin
  Result := False;
  
  try
    // Contenido por defecto si no se especifica
    if Content = '' then
    begin
      TestContent := 'Archivo de prueba para DLL SFTP Connector' + #13#10 +
                    'Creado el: ' + DateTimeToStr(Now) + #13#10 +
                    'Propósito: Validar funcionalidad de subida/descarga' + #13#10 +
                    #13#10 +
                    'Este archivo fue creado automáticamente por la aplicación' + #13#10 +
                    'de pruebas para verificar el correcto funcionamiento de' + #13#10 +
                    'las operaciones de transferencia SFTP.' + #13#10 +
                    #13#10 +
                    'Línea de prueba 1: Texto en español con acentos: áéíóúñ' + #13#10 +
                    'Línea de prueba 2: Caracteres especiales: !@#$%^&*()' + #13#10 +
                    'Línea de prueba 3: Números: 1234567890' + #13#10 +
                    #13#10 +
                    'Fin del archivo de prueba.';
    end
    else
      TestContent := Content;
    
    // Crear y escribir el archivo
    AssignFile(FileHandle, FileName);
    Rewrite(FileHandle);
    Write(FileHandle, TestContent);
    CloseFile(FileHandle);
    
    Result := FileExists(FileName);
  except
    on E: Exception do
    begin
      Result := False;
      // En una aplicación real, aquí se podría registrar el error
    end;
  end;
end;

end.