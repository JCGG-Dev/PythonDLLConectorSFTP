unit MainForm;

{
  Formulario principal para la aplicación de pruebas SFTP
  Interfaz completa para probar todas las funcionalidades de la DLL
  
  Proyecto: DLL Conector SFTP
  Versión: 1.0.0
  Compatible con: Delphi 7
}

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, StdCtrls, ExtCtrls, ComCtrls, Buttons, Menus, ImgList,
  SFTPConnector, TestConfig;

type
  TfrmMain = class(TForm)
    // =============================================================================
    // CONTROLES DE CONEXIÓN
    // =============================================================================
    grpConnection: TGroupBox;
    lblServer: TLabel;
    lblPort: TLabel;
    lblUsername: TLabel;
    lblPassword: TLabel;
    lblTimeout: TLabel;
    edtServer: TEdit;
    edtPort: TEdit;
    edtUsername: TEdit;
    edtPassword: TEdit;
    edtTimeout: TEdit;
    btnConnect: TButton;
    btnDisconnect: TButton;
    lblStatus: TLabel;
    pnlStatus: TPanel;
    
    // =============================================================================
    // CONTROLES DE OPERACIONES SFTP
    // =============================================================================
    grpOperations: TGroupBox;
    
    // Navegación
    grpNavigation: TGroupBox;
    lblCurrentDir: TLabel;
    edtCurrentDir: TEdit;
    btnGetCurrentDir: TButton;
    lblChangeDir: TLabel;
    edtChangeDir: TEdit;
    btnChangeDir: TButton;
    btnListDir: TButton;
    
    // Transferencia de archivos
    grpFileTransfer: TGroupBox;
    lblLocalFile: TLabel;
    edtLocalFile: TEdit;
    btnBrowseLocal: TButton;
    lblRemoteFile: TLabel;
    edtRemoteFile: TEdit;
    btnUpload: TButton;
    btnDownload: TButton;
    
    // Gestión de archivos
    grpFileManagement: TGroupBox;
    lblRemotePath: TLabel;
    edtRemotePath: TEdit;
    btnCreateDir: TButton;
    btnDeleteFile: TButton;
    btnDeleteDir: TButton;
    lblOldPath: TLabel;
    edtOldPath: TEdit;
    lblNewPath: TLabel;
    edtNewPath: TEdit;
    btnRename: TButton;
    btnFileExists: TButton;
    btnFileInfo: TButton;
    
    // =============================================================================
    // CONTROLES DE INFORMACIÓN Y LOGGING
    // =============================================================================
    grpInformation: TGroupBox;
    memoLog: TMemo;
    btnClearLog: TButton;
    btnSaveLog: TButton;
    btnGetVersion: TButton;
    btnGetLastError: TButton;
    btnClearError: TButton;
    
    // Lista de archivos remotos
    grpRemoteFiles: TGroupBox;
    lstRemoteFiles: TListBox;
    btnRefreshFiles: TButton;
    
    // Barra de estado
    StatusBar: TStatusBar;
    
    // Diálogos
    dlgOpenFile: TOpenDialog;
    dlgSaveFile: TSaveDialog;
    
    // Menú principal
    MainMenu: TMainMenu;
    mnuFile: TMenuItem;
    mnuFileExit: TMenuItem;
    mnuHelp: TMenuItem;
    mnuHelpAbout: TMenuItem;
    mnuTools: TMenuItem;
    mnuToolsCreateTestFile: TMenuItem;
    mnuToolsLoadConfig: TMenuItem;
    mnuToolsSaveConfig: TMenuItem;
    Sep1: TMenuItem;
    mnuToolsRunAllTests: TMenuItem;
    
    // Timer para actualización de estado
    tmrUpdate: TTimer;
    
    // =============================================================================
    // EVENTOS DEL FORMULARIO
    // =============================================================================
    procedure FormCreate(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    
    // =============================================================================
    // EVENTOS DE CONEXIÓN
    // =============================================================================
    procedure btnConnectClick(Sender: TObject);
    procedure btnDisconnectClick(Sender: TObject);
    
    // =============================================================================
    // EVENTOS DE NAVEGACIÓN
    // =============================================================================
    procedure btnGetCurrentDirClick(Sender: TObject);
    procedure btnChangeDirClick(Sender: TObject);
    procedure btnListDirClick(Sender: TObject);
    procedure btnRefreshFilesClick(Sender: TObject);
    
    // =============================================================================
    // EVENTOS DE TRANSFERENCIA
    // =============================================================================
    procedure btnBrowseLocalClick(Sender: TObject);
    procedure btnUploadClick(Sender: TObject);
    procedure btnDownloadClick(Sender: TObject);
    
    // =============================================================================
    // EVENTOS DE GESTIÓN DE ARCHIVOS
    // =============================================================================
    procedure btnCreateDirClick(Sender: TObject);
    procedure btnDeleteFileClick(Sender: TObject);
    procedure btnDeleteDirClick(Sender: TObject);
    procedure btnRenameClick(Sender: TObject);
    procedure btnFileExistsClick(Sender: TObject);
    procedure btnFileInfoClick(Sender: TObject);
    
    // =============================================================================
    // EVENTOS DE INFORMACIÓN Y UTILIDAD
    // =============================================================================
    procedure btnClearLogClick(Sender: TObject);
    procedure btnSaveLogClick(Sender: TObject);
    procedure btnGetVersionClick(Sender: TObject);
    procedure btnGetLastErrorClick(Sender: TObject);
    procedure btnClearErrorClick(Sender: TObject);
    
    // =============================================================================
    // EVENTOS DE MENÚ
    // =============================================================================
    procedure mnuFileExitClick(Sender: TObject);
    procedure mnuHelpAboutClick(Sender: TObject);
    procedure mnuToolsCreateTestFileClick(Sender: TObject);
    procedure mnuToolsLoadConfigClick(Sender: TObject);
    procedure mnuToolsSaveConfigClick(Sender: TObject);
    procedure mnuToolsRunAllTestsClick(Sender: TObject);
    
    // =============================================================================
    // EVENTOS DE TIMER
    // =============================================================================
    procedure tmrUpdateTimer(Sender: TObject);
    
    // =============================================================================
    // EVENTOS DE LISTA DE ARCHIVOS
    // =============================================================================
    procedure lstRemoteFilesDblClick(Sender: TObject);

  private
    FConfig: TTestConfig;
    FIsConnected: Boolean;
    
    // Métodos privados
    procedure LoadConfiguration;
    procedure SaveConfiguration;
    procedure UpdateConnectionStatus;
    procedure UpdateControlsState;
    procedure AddToLog(const Message: string; const LogType: string = 'INFO');
    procedure ShowDllError;
    procedure CreateDefaultTestFile;
    procedure ParseAndDisplayFileList(const DataReceived: string);
    function ConfirmAction(const Message: string): Boolean;
    procedure RunComprehensiveTest;
    procedure TestBasicOperations;
    procedure TestFileOperations;
    procedure TestErrorHandling;

  public
    // Métodos públicos si son necesarios
  end;

var
  frmMain: TfrmMain;

implementation

{$R *.dfm}

uses
  Math; // Solo unidades disponibles en Delphi 7

// =============================================================================
// EVENTOS DEL FORMULARIO
// =============================================================================

procedure TfrmMain.FormCreate(Sender: TObject);
begin
  // Inicializar estado
  FIsConnected := False;
  
  // Verificar disponibilidad de la DLL
  if not IsDllAvailable then
  begin
    ShowMessage('Error: No se pudo cargar la DLL SFTP Connector.' + #13#10 +
                'Verifique que el archivo sftp_connector.dll esté en el directorio de la aplicación.');
    AddToLog('ERROR: DLL SFTP Connector no disponible', 'ERROR');
  end
  else
  begin
    AddToLog('DLL SFTP Connector cargada correctamente', 'INFO');
  end;
  
  // Cargar configuración
  LoadConfiguration;
  
  // Actualizar controles
  UpdateControlsState;
  UpdateConnectionStatus;
  
  // Configurar timer
  tmrUpdate.Interval := REFRESH_INTERVAL;
  tmrUpdate.Enabled := True;
  
  // Mostrar versión de la DLL
  try
    btnGetVersionClick(nil);
  except
    AddToLog('No se pudo obtener la versión de la DLL', 'WARNING');
  end;
  
  AddToLog('Aplicación de pruebas SFTP iniciada', 'INFO');
end;

procedure TfrmMain.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  // Cerrar conexión si está activa
  if FIsConnected then
  begin
    try
      CloseConnection();
      AddToLog('Conexión cerrada al salir de la aplicación', 'INFO');
    except
      AddToLog('Error al cerrar conexión durante la salida', 'ERROR');
    end;
  end;
  
  // Guardar configuración
  SaveConfiguration;
  
  AddToLog('Aplicación cerrada', 'INFO');
end;

// =============================================================================
// EVENTOS DE CONEXIÓN
// =============================================================================

procedure TfrmMain.btnConnectClick(Sender: TObject);
var
  Result: TDllResult;
  Server, Username, Password: PAnsiChar;
  Port, Timeout: Integer;
begin
  try
    // Obtener parámetros de conexión
    Server := PAnsiChar(AnsiString(edtServer.Text));
    Port := StrToIntDef(edtPort.Text, DEFAULT_PORT);
    Username := PAnsiChar(AnsiString(edtUsername.Text));
    Password := PAnsiChar(AnsiString(edtPassword.Text));
    Timeout := StrToIntDef(edtTimeout.Text, DEFAULT_TIMEOUT);
    
    AddToLog('Intentando conectar a ' + edtServer.Text + ':' + edtPort.Text, 'INFO');
    
    // Intentar conexión
    Result := EstablishConnection(Server, Port, Username, Password, Timeout);
    
    if DllResultToBool(Result) then
    begin
      FIsConnected := True;
      AddToLog('✓ Conexión establecida exitosamente', 'SUCCESS');
      
      // Obtener directorio inicial
      btnGetCurrentDirClick(nil);
      
      // Listar archivos iniciales
      btnListDirClick(nil);
    end
    else
    begin
      FIsConnected := False;
      AddToLog('✗ Error al establecer conexión', 'ERROR');
      ShowDllError;
    end;
    
    UpdateControlsState;
    UpdateConnectionStatus;
    
  except
    on E: Exception do
    begin
      AddToLog('Excepción durante la conexión: ' + E.Message, 'ERROR');
      FIsConnected := False;
      UpdateControlsState;
    end;
  end;
end;

procedure TfrmMain.btnDisconnectClick(Sender: TObject);
var
  Result: TDllResult;
begin
  try
    AddToLog('Cerrando conexión...', 'INFO');
    
    Result := CloseConnection();
    
    if DllResultToBool(Result) then
    begin
      AddToLog('✓ Conexión cerrada exitosamente', 'SUCCESS');
    end
    else
    begin
      AddToLog('⚠ Warning al cerrar conexión', 'WARNING');
      ShowDllError;
    end;
    
    FIsConnected := False;
    UpdateControlsState;
    UpdateConnectionStatus;
    
    // Limpiar lista de archivos
    lstRemoteFiles.Clear;
    edtCurrentDir.Text := '';
    
  except
    on E: Exception do
    begin
      AddToLog('Excepción al cerrar conexión: ' + E.Message, 'ERROR');
    end;
  end;
end;

// =============================================================================
// EVENTOS DE NAVEGACIÓN  
// =============================================================================

procedure TfrmMain.btnGetCurrentDirClick(Sender: TObject);
var
  CurrentDir: PAnsiChar;
  DirString: string;
begin
  if not FIsConnected then
  begin
    AddToLog('No hay conexión activa', 'WARNING');
    Exit;
  end;
  
  try
    CurrentDir := GetCurrentDirectory();
    DirString := SafeCopyDllString(CurrentDir);
    
    edtCurrentDir.Text := DirString;
    AddToLog('Directorio actual: ' + DirString, 'INFO');
    
  except
    on E: Exception do
    begin
      AddToLog('Error obteniendo directorio actual: ' + E.Message, 'ERROR');
      ShowDllError;
    end;
  end;
end;

procedure TfrmMain.btnChangeDirClick(Sender: TObject);
var
  Result: TDllResult;
  RemotePath: PAnsiChar;
begin
  if not FIsConnected then
  begin
    AddToLog('No hay conexión activa', 'WARNING');
    Exit;
  end;
  
  if edtChangeDir.Text = '' then
  begin
    AddToLog('Especifique un directorio para cambiar', 'WARNING');
    Exit;
  end;
  
  try
    RemotePath := PAnsiChar(AnsiString(edtChangeDir.Text));
    
    AddToLog('Cambiando a directorio: ' + edtChangeDir.Text, 'INFO');
    
    Result := ChangeDirectory(RemotePath);
    
    if DllResultToBool(Result) then
    begin
      AddToLog('✓ Directorio cambiado exitosamente', 'SUCCESS');
      
      // Actualizar directorio actual y listar archivos
      btnGetCurrentDirClick(nil);
      btnListDirClick(nil);
    end
    else
    begin
      AddToLog('✗ Error al cambiar directorio', 'ERROR');
      ShowDllError;
    end;
    
  except
    on E: Exception do
    begin
      AddToLog('Excepción al cambiar directorio: ' + E.Message, 'ERROR');
    end;
  end;
end;

procedure TfrmMain.btnListDirClick(Sender: TObject);
var
  DirectoryData: PAnsiChar;
  DataString: string;
begin
  if not FIsConnected then
  begin
    AddToLog('No hay conexión activa', 'WARNING');
    Exit;
  end;
  
  try
    AddToLog('Listando archivos del directorio actual...', 'INFO');
    
    DirectoryData := ListDirectory(PAnsiChar(''));
    DataString := SafeCopyDllString(DirectoryData);
    
    if DataString <> '' then
    begin
      AddToLog('✓ Lista de archivos obtenida', 'SUCCESS');
      ParseAndDisplayFileList(DataString);
    end
    else
    begin
      AddToLog('✗ Error al obtener lista de archivos', 'ERROR');
      ShowDllError;
    end;
    
  except
    on E: Exception do
    begin
      AddToLog('Excepción al listar archivos: ' + E.Message, 'ERROR');
    end;
  end;
end;

procedure TfrmMain.btnRefreshFilesClick(Sender: TObject);
begin
  btnListDirClick(Sender);
end;

// =============================================================================
// EVENTOS DE TRANSFERENCIA
// =============================================================================

procedure TfrmMain.btnBrowseLocalClick(Sender: TObject);
begin
  if dlgOpenFile.Execute then
  begin
    edtLocalFile.Text := dlgOpenFile.FileName;
    AddToLog('Archivo local seleccionado: ' + dlgOpenFile.FileName, 'INFO');
  end;
end;

procedure TfrmMain.btnUploadClick(Sender: TObject);
var
  Result: TDllResult;
  LocalPath, RemotePath: PAnsiChar;
begin
  if not FIsConnected then
  begin
    AddToLog('No hay conexión activa', 'WARNING');
    Exit;
  end;
  
  if (edtLocalFile.Text = '') or (edtRemoteFile.Text = '') then
  begin
    AddToLog('Especifique rutas local y remota para la subida', 'WARNING');
    Exit;
  end;
  
  if not SysUtils.FileExists(edtLocalFile.Text) then
  begin
    AddToLog('El archivo local no existe: ' + edtLocalFile.Text, 'ERROR');
    Exit;
  end;
  
  try
    LocalPath := PAnsiChar(AnsiString(edtLocalFile.Text));
    RemotePath := PAnsiChar(AnsiString(edtRemoteFile.Text));
    
    AddToLog('Subiendo archivo: ' + edtLocalFile.Text + ' -> ' + edtRemoteFile.Text, 'INFO');
    
    Result := UploadFile(LocalPath, RemotePath);
    
    if DllResultToBool(Result) then
    begin
      AddToLog('✓ Archivo subido exitosamente', 'SUCCESS');
      
      // Actualizar lista de archivos
      btnListDirClick(nil);
    end
    else
    begin
      AddToLog('✗ Error al subir archivo', 'ERROR');
      ShowDllError;
    end;
    
  except
    on E: Exception do
    begin
      AddToLog('Excepción al subir archivo: ' + E.Message, 'ERROR');
    end;
  end;
end;

procedure TfrmMain.btnDownloadClick(Sender: TObject);
var
  Result: TDllResult;
  LocalPath, RemotePath: PAnsiChar;
begin
  if not FIsConnected then
  begin
    AddToLog('No hay conexión activa', 'WARNING');
    Exit;
  end;
  
  if (edtLocalFile.Text = '') or (edtRemoteFile.Text = '') then
  begin
    AddToLog('Especifique rutas local y remota para la descarga', 'WARNING');
    Exit;
  end;
  
  try
    LocalPath := PAnsiChar(AnsiString(edtLocalFile.Text));
    RemotePath := PAnsiChar(AnsiString(edtRemoteFile.Text));
    
    AddToLog('Descargando archivo: ' + edtRemoteFile.Text + ' -> ' + edtLocalFile.Text, 'INFO');
    
    Result := DownloadFile(RemotePath, LocalPath);
    
    if DllResultToBool(Result) then
    begin
      AddToLog('✓ Archivo descargado exitosamente', 'SUCCESS');
      
      if SysUtils.FileExists(edtLocalFile.Text) then
      begin
        AddToLog('Archivo local creado: ' + edtLocalFile.Text, 'INFO');
      end;
    end
    else
    begin
      AddToLog('✗ Error al descargar archivo', 'ERROR');
      ShowDllError;
    end;
    
  except
    on E: Exception do
    begin
      AddToLog('Excepción al descargar archivo: ' + E.Message, 'ERROR');
    end;
  end;
end;

// =============================================================================
// MÉTODOS PRIVADOS DE UTILIDAD
// =============================================================================

procedure TfrmMain.LoadConfiguration;
begin
  FConfig := GetDefaultConfig();
  
  // Cargar en la interfaz
  edtServer.Text := FConfig.Connection.Server;
  edtPort.Text := IntToStr(FConfig.Connection.Port);
  edtUsername.Text := FConfig.Connection.Username;
  edtPassword.Text := FConfig.Connection.Password;
  edtTimeout.Text := IntToStr(FConfig.Connection.Timeout);
end;

procedure TfrmMain.SaveConfiguration;
begin
  // Actualizar configuración desde la interfaz
  FConfig.Connection.Server := edtServer.Text;
  FConfig.Connection.Port := StrToIntDef(edtPort.Text, DEFAULT_PORT);
  FConfig.Connection.Username := edtUsername.Text;
  FConfig.Connection.Password := edtPassword.Text;
  FConfig.Connection.Timeout := StrToIntDef(edtTimeout.Text, DEFAULT_TIMEOUT);
end;

procedure TfrmMain.UpdateConnectionStatus;
begin
  if FIsConnected then
  begin
    pnlStatus.Color := clGreen;
    pnlStatus.Caption := 'CONECTADO';
    StatusBar.Panels[0].Text := 'Estado: Conectado a ' + edtServer.Text;
  end
  else
  begin
    pnlStatus.Color := clRed;
    pnlStatus.Caption := 'DESCONECTADO';
    StatusBar.Panels[0].Text := 'Estado: Sin conexión';
  end;
end;

procedure TfrmMain.UpdateControlsState;
begin
  // Controles de conexión
  btnConnect.Enabled := not FIsConnected;
  btnDisconnect.Enabled := FIsConnected;
  
  // Controles de operaciones SFTP
  grpNavigation.Enabled := FIsConnected;
  grpFileTransfer.Enabled := FIsConnected;
  grpFileManagement.Enabled := FIsConnected;
  grpRemoteFiles.Enabled := FIsConnected;
end;

procedure TfrmMain.AddToLog(const Message: string; const LogType: string = 'INFO');
var
  Timestamp: string;
  LogLine: string;
begin
  Timestamp := FormatDateTime('hh:nn:ss', Now);
  LogLine := '[' + Timestamp + '] [' + LogType + '] ' + Message;
  
  memoLog.Lines.Add(LogLine);
  
  // Mantener límite de líneas
  while memoLog.Lines.Count > FConfig.LogMaxLines do
    memoLog.Lines.Delete(0);
  
  // Hacer scroll al final
  memoLog.SelStart := Length(memoLog.Text);
  memoLog.Perform(EM_SCROLLCARET, 0, 0);
  
  // Actualizar barra de estado
  StatusBar.Panels[1].Text := 'Última actividad: ' + Timestamp;
  
  Application.ProcessMessages;
end;

procedure TfrmMain.ShowDllError;
var
  ErrorMsg: PAnsiChar;
  ErrorString: string;
begin
  try
    ErrorMsg := GetLastError();
    ErrorString := SafeCopyDllString(ErrorMsg);
    
    if ErrorString <> '' then
    begin
      AddToLog('Error DLL: ' + ErrorString, 'ERROR');
    end;
  except
    AddToLog('No se pudo obtener el error de la DLL', 'ERROR');
  end;
end;

procedure TfrmMain.CreateDefaultTestFile;
begin
  if CreateTestFile(FConfig.LocalTestFile) then
  begin
    AddToLog('Archivo de prueba creado: ' + FConfig.LocalTestFile, 'SUCCESS');
    edtLocalFile.Text := FConfig.LocalTestFile;
  end
  else
  begin
    AddToLog('Error al crear archivo de prueba', 'ERROR');
  end;
end;

procedure TfrmMain.ParseAndDisplayFileList(const DataReceived: string);
var
  I: Integer;
  FileName: string;
  FileSize: string;
  IsDir: Boolean;
  ModifiedTime: string;
  Permissions: string;
  ListItem: string;
begin
  lstRemoteFiles.Clear;
  
  try
    // Nota: Implementación simplificada para Delphi 7
    // La DLL devuelve datos estructurados que procesamos aquí
    
    if (DataReceived = '[]') or (DataReceived = '') then
    begin
      lstRemoteFiles.Items.Add('(Directorio vacío)');
      AddToLog('Directorio vacío', 'INFO');
      Exit;
    end;
    
    // Implementación simplificada - parseo básico de datos estructurados
    // En una versión completa se implementaría un parser más sofisticado
    AddToLog('Datos recibidos: ' + Copy(DataReceived, 1, 100) + '...', 'DEBUG');
    lstRemoteFiles.Items.Add('Datos: ' + DataReceived);
    
  except
    on E: Exception do
    begin
      AddToLog('Error parseando lista de archivos: ' + E.Message, 'ERROR');
      lstRemoteFiles.Items.Add('Error: ' + E.Message);
    end;
  end;
end;

function TfrmMain.ConfirmAction(const Message: string): Boolean;
begin
  Result := MessageDlg(Message, mtConfirmation, [mbYes, mbNo], 0) = mrYes;
end;

// =============================================================================
// EVENTOS DE GESTIÓN DE ARCHIVOS  
// =============================================================================

procedure TfrmMain.btnCreateDirClick(Sender: TObject);
var
  Result: TDllResult;
  RemotePath: PAnsiChar;
begin
  if not FIsConnected then
  begin
    AddToLog('No hay conexión activa', 'WARNING');
    Exit;
  end;
  
  if edtRemotePath.Text = '' then
  begin
    AddToLog('Especifique una ruta para crear el directorio', 'WARNING');
    Exit;
  end;
  
  try
    RemotePath := PAnsiChar(AnsiString(edtRemotePath.Text));
    
    AddToLog('Creando directorio: ' + edtRemotePath.Text, 'INFO');
    
    Result := SFTPConnector.CreateDirectory(RemotePath);
    
    if DllResultToBool(Result) then
    begin
      AddToLog('✓ Directorio creado exitosamente', 'SUCCESS');
      btnListDirClick(nil); // Actualizar lista
    end
    else
    begin
      AddToLog('✗ Error al crear directorio', 'ERROR');
      ShowDllError;
    end;
    
  except
    on E: Exception do
    begin
      AddToLog('Excepción al crear directorio: ' + E.Message, 'ERROR');
    end;
  end;
end;

procedure TfrmMain.btnDeleteFileClick(Sender: TObject);
var
  Result: TDllResult;
  RemotePath: PAnsiChar;
begin
  if not FIsConnected then
  begin
    AddToLog('No hay conexión activa', 'WARNING');
    Exit;
  end;
  
  if edtRemotePath.Text = '' then
  begin
    AddToLog('Especifique una ruta de archivo para eliminar', 'WARNING');
    Exit;
  end;
  
  if not ConfirmAction('¿Está seguro de eliminar el archivo: ' + edtRemotePath.Text + '?') then
    Exit;
  
  try
    RemotePath := PAnsiChar(AnsiString(edtRemotePath.Text));
    
    AddToLog('Eliminando archivo: ' + edtRemotePath.Text, 'INFO');
    
    Result := SFTPConnector.DeleteFile(RemotePath);
    
    if DllResultToBool(Result) then
    begin
      AddToLog('✓ Archivo eliminado exitosamente', 'SUCCESS');
      btnListDirClick(nil); // Actualizar lista
    end
    else
    begin
      AddToLog('✗ Error al eliminar archivo', 'ERROR');
      ShowDllError;
    end;
    
  except
    on E: Exception do
    begin
      AddToLog('Excepción al eliminar archivo: ' + E.Message, 'ERROR');
    end;
  end;
end;

procedure TfrmMain.btnDeleteDirClick(Sender: TObject);
var
  Result: TDllResult;
  RemotePath: PAnsiChar;
begin
  if not FIsConnected then
  begin
    AddToLog('No hay conexión activa', 'WARNING');
    Exit;
  end;
  
  if edtRemotePath.Text = '' then
  begin
    AddToLog('Especifique una ruta de directorio para eliminar', 'WARNING');
    Exit;
  end;
  
  if not ConfirmAction('¿Está seguro de eliminar el directorio: ' + edtRemotePath.Text + '?') then
    Exit;
  
  try
    RemotePath := PAnsiChar(AnsiString(edtRemotePath.Text));
    
    AddToLog('Eliminando directorio: ' + edtRemotePath.Text, 'INFO');
    
    Result := SFTPConnector.DeleteDirectory(RemotePath);
    
    if DllResultToBool(Result) then
    begin
      AddToLog('✓ Directorio eliminado exitosamente', 'SUCCESS');
      btnListDirClick(nil); // Actualizar lista
    end
    else
    begin
      AddToLog('✗ Error al eliminar directorio', 'ERROR');
      ShowDllError;
    end;
    
  except
    on E: Exception do
    begin
      AddToLog('Excepción al eliminar directorio: ' + E.Message, 'ERROR');
    end;
  end;
end;

procedure TfrmMain.btnRenameClick(Sender: TObject);
var
  Result: TDllResult;
  OldPath, NewPath: PAnsiChar;
begin
  if not FIsConnected then
  begin
    AddToLog('No hay conexión activa', 'WARNING');
    Exit;
  end;
  
  if (edtOldPath.Text = '') or (edtNewPath.Text = '') then
  begin
    AddToLog('Especifique rutas origen y destino para renombrar', 'WARNING');
    Exit;
  end;
  
  try
    OldPath := PAnsiChar(AnsiString(edtOldPath.Text));
    NewPath := PAnsiChar(AnsiString(edtNewPath.Text));
    
    AddToLog('Renombrando: ' + edtOldPath.Text + ' -> ' + edtNewPath.Text, 'INFO');
    
    Result := SFTPConnector.RenameFile(OldPath, NewPath);
    
    if DllResultToBool(Result) then
    begin
      AddToLog('✓ Archivo renombrado exitosamente', 'SUCCESS');
      btnListDirClick(nil); // Actualizar lista
    end
    else
    begin
      AddToLog('✗ Error al renombrar archivo', 'ERROR');
      ShowDllError;
    end;
    
  except
    on E: Exception do
    begin
      AddToLog('Excepción al renombrar archivo: ' + E.Message, 'ERROR');
    end;
  end;
end;

procedure TfrmMain.btnFileExistsClick(Sender: TObject);
var
  Result: TDllBoolean;
  RemotePath: PAnsiChar;
begin
  if not FIsConnected then
  begin
    AddToLog('No hay conexión activa', 'WARNING');
    Exit;
  end;
  
  if edtRemotePath.Text = '' then
  begin
    AddToLog('Especifique una ruta para verificar', 'WARNING');
    Exit;
  end;
  
  try
    RemotePath := PAnsiChar(AnsiString(edtRemotePath.Text));
    
    Result := SFTPConnector.FileExists(RemotePath);
    
    if DllResultToBool(Result) then
    begin
      AddToLog('✓ El archivo/directorio EXISTS: ' + edtRemotePath.Text, 'SUCCESS');
    end
    else
    begin
      AddToLog('✗ El archivo/directorio NO EXISTE: ' + edtRemotePath.Text, 'INFO');
    end;
    
  except
    on E: Exception do
    begin
      AddToLog('Excepción al verificar existencia: ' + E.Message, 'ERROR');
    end;
  end;
end;

procedure TfrmMain.btnFileInfoClick(Sender: TObject);
var
  FileInfoData: PAnsiChar;
  InfoString: string;
  RemotePath: PAnsiChar;
begin
  if not FIsConnected then
  begin
    AddToLog('No hay conexión activa', 'WARNING');
    Exit;
  end;
  
  if edtRemotePath.Text = '' then
  begin
    AddToLog('Especifique una ruta para obtener información', 'WARNING');
    Exit;
  end;
  
  try
    RemotePath := PAnsiChar(AnsiString(edtRemotePath.Text));
    
    FileInfoData := GetFileInfo(RemotePath);
    InfoString := SafeCopyDllString(FileInfoData);
    
    if InfoString <> '' then
    begin
      AddToLog('✓ Información del archivo obtenida', 'SUCCESS');
      AddToLog('Info archivo: ' + InfoString, 'INFO');
    end
    else
    begin
      AddToLog('✗ Error al obtener información del archivo', 'ERROR');
      ShowDllError;
    end;
    
  except
    on E: Exception do
    begin
      AddToLog('Excepción al obtener info del archivo: ' + E.Message, 'ERROR');
    end;
  end;
end;

// =============================================================================
// EVENTOS DE INFORMACIÓN Y UTILIDAD
// =============================================================================

procedure TfrmMain.btnClearLogClick(Sender: TObject);
begin
  memoLog.Clear;
  AddToLog('Log limpiado', 'INFO');
end;

procedure TfrmMain.btnSaveLogClick(Sender: TObject);
var
  TimeStamp: string;
begin
  dlgSaveFile.Filter := 'Archivos de texto (*.txt)|*.txt|Todos los archivos (*.*)|*.*';
  dlgSaveFile.DefaultExt := 'txt';
  // Crear timestamp compatible con Delphi 7
  TimeStamp := FormatDateTime('yyyymmdd_hhnnss', Now);
  dlgSaveFile.FileName := 'sftp_log_' + TimeStamp + '.txt';
  
  if dlgSaveFile.Execute then
  begin
    try
      memoLog.Lines.SaveToFile(dlgSaveFile.FileName);
      AddToLog('Log guardado en: ' + dlgSaveFile.FileName, 'SUCCESS');
    except
      on E: Exception do
        AddToLog('Error guardando log: ' + E.Message, 'ERROR');
    end;
  end;
end;

procedure TfrmMain.btnGetVersionClick(Sender: TObject);
var
  Version: PAnsiChar;
  VersionString: string;
begin
  try
    Version := GetVersion();
    VersionString := SafeCopyDllString(Version);
    
    AddToLog('Versión de DLL: ' + VersionString, 'INFO');
    StatusBar.Panels[2].Text := 'DLL v' + VersionString;
    
  except
    on E: Exception do
    begin
      AddToLog('Error obteniendo versión: ' + E.Message, 'ERROR');
    end;
  end;
end;

procedure TfrmMain.btnGetLastErrorClick(Sender: TObject);
begin
  ShowDllError;
end;

procedure TfrmMain.btnClearErrorClick(Sender: TObject);
begin
  try
    ClearLastError();
    AddToLog('Error de DLL limpiado', 'INFO');
  except
    on E: Exception do
    begin
      AddToLog('Error limpiando error de DLL: ' + E.Message, 'ERROR');
    end;
  end;
end;

// =============================================================================
// EVENTOS DE MENÚ
// =============================================================================

procedure TfrmMain.mnuFileExitClick(Sender: TObject);
begin
  Close;
end;

procedure TfrmMain.mnuHelpAboutClick(Sender: TObject);
begin
  ShowMessage('SFTP Connector - Aplicación de Pruebas' + #13#10 +
              'Versión: 1.0.0' + #13#10 +
              'Compatible con Delphi 7' + #13#10 + #13#10 +
              'Esta aplicación permite probar todas las funcionalidades' + #13#10 +
              'de la DLL SFTP Connector desarrollada en Python.' + #13#10 + #13#10 +
              'Funcionalidades incluidas:' + #13#10 +
              '• Conexión y desconexión SFTP' + #13#10 +
              '• Navegación de directorios' + #13#10 +
              '• Subida y descarga de archivos' + #13#10 +
              '• Gestión de archivos y directorios' + #13#10 +
              '• Información de archivos' + #13#10 +
              '• Logging completo de operaciones');
end;

procedure TfrmMain.mnuToolsCreateTestFileClick(Sender: TObject);
begin
  CreateDefaultTestFile;
end;

procedure TfrmMain.mnuToolsLoadConfigClick(Sender: TObject);
var
  ConfigFile: string;
begin
  dlgOpenFile.Filter := 'Archivos de configuración (*.ini)|*.ini|Todos los archivos (*.*)|*.*';
  dlgOpenFile.DefaultExt := 'ini';
  
  if dlgOpenFile.Execute then
  begin
    try
      FConfig := LoadConfigFromFile(dlgOpenFile.FileName);
      LoadConfiguration;
      AddToLog('Configuración cargada desde: ' + dlgOpenFile.FileName, 'SUCCESS');
    except
      on E: Exception do
        AddToLog('Error cargando configuración: ' + E.Message, 'ERROR');
    end;
  end;
end;

procedure TfrmMain.mnuToolsSaveConfigClick(Sender: TObject);
begin
  dlgSaveFile.Filter := 'Archivos de configuración (*.ini)|*.ini|Todos los archivos (*.*)|*.*';
  dlgSaveFile.DefaultExt := 'ini';
  dlgSaveFile.FileName := 'sftp_config.ini';
  
  if dlgSaveFile.Execute then
  begin
    try
      SaveConfiguration;
      SaveConfigToFile(FConfig, dlgSaveFile.FileName);
      AddToLog('Configuración guardada en: ' + dlgSaveFile.FileName, 'SUCCESS');
    except
      on E: Exception do
        AddToLog('Error guardando configuración: ' + E.Message, 'ERROR');
    end;
  end;
end;

procedure TfrmMain.mnuToolsRunAllTestsClick(Sender: TObject);
begin
  if not ConfirmAction('¿Ejecutar suite completa de pruebas?' + #13#10 +
                      'Esto realizará múltiples operaciones SFTP.') then
    Exit;
  
  RunComprehensiveTest;
end;

// =============================================================================
// EVENTOS DE TIMER
// =============================================================================

procedure TfrmMain.tmrUpdateTimer(Sender: TObject);
var
  CurrentlyConnected: Boolean;
begin
  try
    // Verificar estado de conexión periódicamente
    CurrentlyConnected := DllResultToBool(IsConnected());
    
    if CurrentlyConnected <> FIsConnected then
    begin
      FIsConnected := CurrentlyConnected;
      UpdateConnectionStatus;
      UpdateControlsState;
      
      if not FIsConnected then
      begin
        AddToLog('⚠ Conexión perdida detectada', 'WARNING');
        lstRemoteFiles.Clear;
        edtCurrentDir.Text := '';
      end;
    end;
    
  except
    // Ignorar errores del timer para evitar spam
  end;
end;

// =============================================================================
// EVENTOS DE LISTA DE ARCHIVOS
// =============================================================================

procedure TfrmMain.lstRemoteFilesDblClick(Sender: TObject);
var
  SelectedItem: string;
begin
  if lstRemoteFiles.ItemIndex >= 0 then
  begin
    SelectedItem := lstRemoteFiles.Items[lstRemoteFiles.ItemIndex];
    
    // Extraer nombre de archivo del elemento seleccionado
    // (implementación simplificada)
    edtRemotePath.Text := SelectedItem;
    edtRemoteFile.Text := SelectedItem;
    
    AddToLog('Archivo seleccionado: ' + SelectedItem, 'INFO');
  end;
end;

// =============================================================================
// MÉTODOS DE PRUEBAS COMPREHENSIVAS
// =============================================================================

procedure TfrmMain.RunComprehensiveTest;
begin
  AddToLog('=== INICIANDO SUITE COMPLETA DE PRUEBAS ===', 'INFO');
  
  try
    TestBasicOperations;
    TestFileOperations;
    TestErrorHandling;
    
    AddToLog('=== SUITE DE PRUEBAS COMPLETADA ===', 'SUCCESS');
    ShowMessage('Suite de pruebas completada. Revise el log para resultados detallados.');
    
  except
    on E: Exception do
    begin
      AddToLog('=== ERROR EN SUITE DE PRUEBAS: ' + E.Message + ' ===', 'ERROR');
    end;
  end;
end;

procedure TfrmMain.TestBasicOperations;
begin
  AddToLog('--- Probando operaciones básicas ---', 'INFO');
  
  // Test de versión
  btnGetVersionClick(nil);
  
  // Test de estado de conexión
  if not FIsConnected then
  begin
    AddToLog('⚠ No hay conexión activa para pruebas', 'WARNING');
    Exit;
  end;
  
  // Test de directorio actual
  btnGetCurrentDirClick(nil);
  
  // Test de listado de archivos
  btnListDirClick(nil);
  
  AddToLog('✓ Operaciones básicas completadas', 'SUCCESS');
end;

procedure TfrmMain.TestFileOperations;
var
  TestFileName: string;
begin
  AddToLog('--- Probando operaciones de archivos ---', 'INFO');
  
  if not FIsConnected then
  begin
    AddToLog('⚠ No hay conexión activa para pruebas de archivos', 'WARNING');
    Exit;
  end;
  
  // Crear nombre de archivo único compatible con Delphi 7
  TestFileName := 'test_' + FormatDateTime('yyyymmdd_hhnnss', Now) + '.txt';
  
  // Crear archivo de prueba local si no existe
  if not SysUtils.FileExists(FConfig.LocalTestFile) then
  begin
    CreateDefaultTestFile;
  end;
  
  if SysUtils.FileExists(FConfig.LocalTestFile) then
  begin
    // Configurar rutas para la prueba
    edtLocalFile.Text := FConfig.LocalTestFile;
    edtRemoteFile.Text := TestFileName;
    
    // Test de subida
    AddToLog('Probando subida de archivo...', 'INFO');
    btnUploadClick(nil);
    
    // Esperar un momento
    Sleep(1000);
    
    // Test de verificación de existencia
    edtRemotePath.Text := TestFileName;
    btnFileExistsClick(nil);
    
    // Test de información de archivo
    btnFileInfoClick(nil);
    
    // Test de descarga
    AddToLog('Probando descarga de archivo...', 'INFO');
    edtLocalFile.Text := 'downloaded_' + TestFileName;
    btnDownloadClick(nil);
    
    // Limpiar - eliminar archivo de prueba
    AddToLog('Limpiando archivo de prueba...', 'INFO');
    edtRemotePath.Text := TestFileName;
    btnDeleteFileClick(nil);
  end
  else
  begin
    AddToLog('⚠ No se pudo crear archivo de prueba local', 'WARNING');
  end;
  
  AddToLog('✓ Operaciones de archivos completadas', 'SUCCESS');
end;

procedure TfrmMain.TestErrorHandling;
begin
  AddToLog('--- Probando manejo de errores ---', 'INFO');
  
  if not FIsConnected then
  begin
    AddToLog('⚠ No hay conexión activa para pruebas de errores', 'WARNING');
    Exit;
  end;
  
  // Test de archivo inexistente
  edtRemotePath.Text := 'archivo_que_no_existe_' + IntToStr(Random(9999)) + '.txt';
  btnFileExistsClick(nil);
  
  // Test de directorio inexistente
  edtChangeDir.Text := '/directorio/que/no/existe/' + IntToStr(Random(9999));
  AddToLog('Probando cambio a directorio inexistente...', 'INFO');
  btnChangeDirClick(nil);
  
  // Volver al directorio original
  edtChangeDir.Text := '/';
  btnChangeDirClick(nil);
  
  AddToLog('✓ Pruebas de manejo de errores completadas', 'SUCCESS');
end;

end.
