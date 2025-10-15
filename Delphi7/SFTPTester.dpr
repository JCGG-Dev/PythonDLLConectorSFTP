program SFTPTester;

{
  Aplicación de pruebas para DLL SFTP Connector
  Compatible con Delphi 7 - Prueba todas las funcionalidades de la DLL
  
  Proyecto: DLL Conector SFTP
  Versión: 1.0.0
  Plataforma: Windows 32-bit
  Propósito: Validar funcionalidad y compatibilidad de la DLL Python con Delphi 7
}

uses
  Forms,
  MainForm in 'MainForm.pas' {frmMain},
  SFTPConnector in 'SFTPConnector.pas',
  TestConfig in 'TestConfig.pas';

{$R *.res}

begin
  Application.Initialize;
  Application.Title := 'SFTP Connector - Aplicación de Pruebas';
  Application.CreateForm(TfrmMain, frmMain);
  Application.Run;
end.