object frmMain: TfrmMain
  Left = 192
  Top = 107
  Width = 1024
  Height = 768
  Caption = 'SFTP Connector - Aplicaci'#243'n de Pruebas v1.0.0'
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'MS Sans Serif'
  Font.Style = []
  Menu = MainMenu
  OldCreateOrder = False
  Position = poScreenCenter
  WindowState = wsMaximized
  OnClose = FormClose
  OnCreate = FormCreate
  DesignSize = (
    1016
    722)
  PixelsPerInch = 96
  TextHeight = 13
  object grpConnection: TGroupBox
    Left = 8
    Top = 8
    Width = 1000
    Height = 120
    Anchors = [akLeft, akTop, akRight]
    Caption = ' Configuraci'#243'n de Conexi'#243'n SFTP '
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -11
    Font.Name = 'MS Sans Serif'
    Font.Style = [fsBold]
    ParentFont = False
    TabOrder = 0
    DesignSize = (
      1000
      120)
    object lblServer: TLabel
      Left = 16
      Top = 24
      Width = 46
      Height = 13
      Caption = 'Servidor:'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -11
      Font.Name = 'MS Sans Serif'
      Font.Style = []
      ParentFont = False
    end
    object lblPort: TLabel
      Left = 280
      Top = 24
      Width = 37
      Height = 13
      Caption = 'Puerto:'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -11
      Font.Name = 'MS Sans Serif'
      Font.Style = []
      ParentFont = False
    end
    object lblUsername: TLabel
      Left = 16
      Top = 56
      Width = 39
      Height = 13
      Caption = 'Usuario:'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -11
      Font.Name = 'MS Sans Serif'
      Font.Style = []
      ParentFont = False
    end
    object lblPassword: TLabel
      Left = 280
      Top = 56
      Width = 63
      Height = 13
      Caption = 'Contrase'#241'a:'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -11
      Font.Name = 'MS Sans Serif'
      Font.Style = []
      ParentFont = False
    end
    object lblTimeout: TLabel
      Left = 540
      Top = 56
      Width = 91
      Height = 13
      Caption = 'Timeout (seg):'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -11
      Font.Name = 'MS Sans Serif'
      Font.Style = []
      ParentFont = False
    end
    object lblStatus: TLabel
      Left = 680
      Top = 24
      Width = 39
      Height = 13
      Caption = 'Estado:'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -11
      Font.Name = 'MS Sans Serif'
      Font.Style = []
      ParentFont = False
    end
    object edtServer: TEdit
      Left = 80
      Top = 20
      Width = 180
      Height = 21
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -11
      Font.Name = 'MS Sans Serif'
      Font.Style = []
      ParentFont = False
      TabOrder = 0
      Text = 'test.rebex.net'
    end
    object edtPort: TEdit
      Left = 330
      Top = 20
      Width = 60
      Height = 21
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -11
      Font.Name = 'MS Sans Serif'
      Font.Style = []
      ParentFont = False
      TabOrder = 1
      Text = '22'
    end
    object edtUsername: TEdit
      Left = 80
      Top = 52
      Width = 180
      Height = 21
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -11
      Font.Name = 'MS Sans Serif'
      Font.Style = []
      ParentFont = False
      TabOrder = 2
      Text = 'demo'
    end
    object edtPassword: TEdit
      Left = 350
      Top = 52
      Width = 180
      Height = 21
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -11
      Font.Name = 'MS Sans Serif'
      Font.Style = []
      ParentFont = False
      PasswordChar = '*'
      TabOrder = 3
      Text = 'password'
    end
    object edtTimeout: TEdit
      Left = 640
      Top = 52
      Width = 60
      Height = 21
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -11
      Font.Name = 'MS Sans Serif'
      Font.Style = []
      ParentFont = False
      TabOrder = 4
      Text = '30'
    end
    object btnConnect: TButton
      Left = 720
      Top = 48
      Width = 75
      Height = 25
      Caption = 'Conectar'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -11
      Font.Name = 'MS Sans Serif'
      Font.Style = []
      ParentFont = False
      TabOrder = 5
      OnClick = btnConnectClick
    end
    object btnDisconnect: TButton
      Left = 808
      Top = 48
      Width = 75
      Height = 25
      Caption = 'Desconectar'
      Enabled = False
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -11
      Font.Name = 'MS Sans Serif'
      Font.Style = []
      ParentFont = False
      TabOrder = 6
      OnClick = btnDisconnectClick
    end
    object pnlStatus: TPanel
      Left = 720
      Top = 20
      Width = 100
      Height = 21
      Alignment = taCenter
      BevelOuter = bvLowered
      Caption = 'DESCONECTADO'
      Color = clRed
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -11
      Font.Name = 'MS Sans Serif'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 7
    end
  end
  object grpOperations: TGroupBox
    Left = 8
    Top = 136
    Width = 1000
    Height = 520
    Anchors = [akLeft, akTop, akRight, akBottom]
    Caption = ' Operaciones SFTP '
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -11
    Font.Name = 'MS Sans Serif'
    Font.Style = [fsBold]
    ParentFont = False
    TabOrder = 1
    DesignSize = (
      1000
      520)
    object grpNavigation: TGroupBox
      Left = 16
      Top = 20
      Width = 480
      Height = 120
      Caption = ' Navegaci'#243'n de Directorios '
      Enabled = False
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -11
      Font.Name = 'MS Sans Serif'
      Font.Style = []
      ParentFont = False
      TabOrder = 0
      object lblCurrentDir: TLabel
        Left = 16
        Top = 24
        Width = 84
        Height = 13
        Caption = 'Directorio actual:'
      end
      object lblChangeDir: TLabel
        Left = 16
        Top = 56
        Width = 69
        Height = 13
        Caption = 'Cambiar a:'
      end
      object edtCurrentDir: TEdit
        Left = 110
        Top = 20
        Width = 280
        Height = 21
        Color = clInfoBk
        ReadOnly = True
        TabOrder = 0
      end
      object btnGetCurrentDir: TButton
        Left = 400
        Top = 18
        Width = 65
        Height = 25
        Caption = 'Obtener'
        TabOrder = 1
        OnClick = btnGetCurrentDirClick
      end
      object edtChangeDir: TEdit
        Left = 110
        Top = 52
        Width = 180
        Height = 21
        TabOrder = 2
      end
      object btnChangeDir: TButton
        Left = 300
        Top = 50
        Width = 65
        Height = 25
        Caption = 'Cambiar'
        TabOrder = 3
        OnClick = btnChangeDirClick
      end
      object btnListDir: TButton
        Left = 380
        Top = 50
        Width = 85
        Height = 25
        Caption = 'Listar Archivos'
        TabOrder = 4
        OnClick = btnListDirClick
      end
    end
    object grpFileTransfer: TGroupBox
      Left = 16
      Top = 150
      Width = 480
      Height = 120
      Caption = ' Transferencia de Archivos '
      Enabled = False
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -11
      Font.Name = 'MS Sans Serif'
      Font.Style = []
      ParentFont = False
      TabOrder = 1
      object lblLocalFile: TLabel
        Left = 16
        Top = 24
        Width = 68
        Height = 13
        Caption = 'Archivo local:'
      end
      object lblRemoteFile: TLabel
        Left = 16
        Top = 56
        Width = 76
        Height = 13
        Caption = 'Archivo remoto:'
      end
      object edtLocalFile: TEdit
        Left = 110
        Top = 20
        Width = 200
        Height = 21
        TabOrder = 0
      end
      object btnBrowseLocal: TButton
        Left = 320
        Top = 18
        Width = 60
        Height = 25
        Caption = 'Buscar...'
        TabOrder = 1
        OnClick = btnBrowseLocalClick
      end
      object edtRemoteFile: TEdit
        Left = 110
        Top = 52
        Width = 200
        Height = 21
        TabOrder = 2
      end
      object btnUpload: TButton
        Left = 320
        Top = 50
        Width = 60
        Height = 25
        Caption = 'Subir'
        TabOrder = 3
        OnClick = btnUploadClick
      end
      object btnDownload: TButton
        Left = 390
        Top = 50
        Width = 70
        Height = 25
        Caption = 'Descargar'
        TabOrder = 4
        OnClick = btnDownloadClick
      end
    end
    object grpFileManagement: TGroupBox
      Left = 16
      Top = 280
      Width = 480
      Height = 150
      Caption = ' Gesti'#243'n de Archivos y Directorios '
      Enabled = False
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -11
      Font.Name = 'MS Sans Serif'
      Font.Style = []
      ParentFont = False
      TabOrder = 2
      object lblRemotePath: TLabel
        Left = 16
        Top = 24
        Width = 64
        Height = 13
        Caption = 'Ruta remota:'
      end
      object lblOldPath: TLabel
        Left = 16
        Top = 88
        Width = 66
        Height = 13
        Caption = 'Ruta origen:'
      end
      object lblNewPath: TLabel
        Left = 16
        Top = 116
        Width = 69
        Height = 13
        Caption = 'Ruta destino:'
      end
      object edtRemotePath: TEdit
        Left = 90
        Top = 20
        Width = 280
        Height = 21
        TabOrder = 0
      end
      object btnCreateDir: TButton
        Left = 380
        Top = 18
        Width = 80
        Height = 25
        Caption = 'Crear Dir'
        TabOrder = 1
        OnClick = btnCreateDirClick
      end
      object btnDeleteFile: TButton
        Left = 90
        Top = 50
        Width = 90
        Height = 25
        Caption = 'Eliminar Archivo'
        TabOrder = 2
        OnClick = btnDeleteFileClick
      end
      object btnDeleteDir: TButton
        Left = 190
        Top = 50
        Width = 90
        Height = 25
        Caption = 'Eliminar Dir'
        TabOrder = 3
        OnClick = btnDeleteDirClick
      end
      object edtOldPath: TEdit
        Left = 90
        Top = 84
        Width = 180
        Height = 21
        TabOrder = 4
      end
      object edtNewPath: TEdit
        Left = 90
        Top = 112
        Width = 180
        Height = 21
        TabOrder = 5
      end
      object btnRename: TButton
        Left = 280
        Top = 98
        Width = 70
        Height = 25
        Caption = 'Renombrar'
        TabOrder = 6
        OnClick = btnRenameClick
      end
      object btnFileExists: TButton
        Left = 290
        Top = 50
        Width = 80
        Height = 25
        Caption = 'Existe?'
        TabOrder = 7
        OnClick = btnFileExistsClick
      end
      object btnFileInfo: TButton
        Left = 380
        Top = 50
        Width = 80
        Height = 25
        Caption = 'Info Archivo'
        TabOrder = 8
        OnClick = btnFileInfoClick
      end
    end
    object grpRemoteFiles: TGroupBox
      Left = 510
      Top = 20
      Width = 280
      Height = 200
      Anchors = [akLeft, akTop, akRight]
      Caption = ' Archivos Remotos '
      Enabled = False
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -11
      Font.Name = 'MS Sans Serif'
      Font.Style = []
      ParentFont = False
      TabOrder = 3
      DesignSize = (
        280
        200)
      object lstRemoteFiles: TListBox
        Left = 16
        Top = 20
        Width = 248
        Height = 140
        Anchors = [akLeft, akTop, akRight, akBottom]
        ItemHeight = 13
        TabOrder = 0
        OnDblClick = lstRemoteFilesDblClick
      end
      object btnRefreshFiles: TButton
        Left = 16
        Top = 168
        Width = 100
        Height = 25
        Caption = 'Actualizar Lista'
        TabOrder = 1
        OnClick = btnRefreshFilesClick
      end
    end
    object grpInformation: TGroupBox
      Left = 510
      Top = 230
      Width = 480
      Height = 280
      Anchors = [akLeft, akTop, akRight, akBottom]
      Caption = ' Informaci'#243'n y Registro de Actividad '
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -11
      Font.Name = 'MS Sans Serif'
      Font.Style = []
      ParentFont = False
      TabOrder = 4
      DesignSize = (
        480
        280)
      object memoLog: TMemo
        Left = 16
        Top = 20
        Width = 448
        Height = 220
        Anchors = [akLeft, akTop, akRight, akBottom]
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -11
        Font.Name = 'Courier New'
        Font.Size = 8
        ParentFont = False
        ReadOnly = True
        ScrollBars = ssBoth
        TabOrder = 0
        WordWrap = False
      end
      object btnClearLog: TButton
        Left = 16
        Top = 248
        Width = 75
        Height = 25
        Anchors = [akLeft, akBottom]
        Caption = 'Limpiar Log'
        TabOrder = 1
        OnClick = btnClearLogClick
      end
      object btnSaveLog: TButton
        Left = 100
        Top = 248
        Width = 75
        Height = 25
        Anchors = [akLeft, akBottom]
        Caption = 'Guardar Log'
        TabOrder = 2
        OnClick = btnSaveLogClick
      end
      object btnGetVersion: TButton
        Left = 190
        Top = 248
        Width = 75
        Height = 25
        Anchors = [akLeft, akBottom]
        Caption = 'Ver Versi'#243'n'
        TabOrder = 3
        OnClick = btnGetVersionClick
      end
      object btnGetLastError: TButton
        Left = 280
        Top = 248
        Width = 75
        Height = 25
        Anchors = [akLeft, akBottom]
        Caption = 'Ver Error'
        TabOrder = 4
        OnClick = btnGetLastErrorClick
      end
      object btnClearError: TButton
        Left = 365
        Top = 248
        Width = 75
        Height = 25
        Anchors = [akLeft, akBottom]
        Caption = 'Limpiar Error'
        TabOrder = 5
        OnClick = btnClearErrorClick
      end
    end
  end
  object StatusBar: TStatusBar
    Left = 0
    Top = 703
    Width = 1016
    Height = 19
    Panels = <
      item
        Text = 'Estado: Sin conexi'#243'n'
        Width = 300
      end
      item
        Text = #218'ltima actividad: --:--:--'
        Width = 200
      end
      item
        Text = 'DLL v?.?.?'
        Width = 100
      end
      item
        Width = 50
      end>
  end
  object dlgOpenFile: TOpenDialog
    DefaultExt = 'txt'
    Filter = 
      'Archivos de texto (*.txt)|*.txt|Todos los archivos (*.*)|*.*'
    Options = [ofHideReadOnly, ofFileMustExist, ofEnableSizing]
    Left = 48
    Top = 680
  end
  object dlgSaveFile: TSaveDialog
    DefaultExt = 'txt'
    Filter = 
      'Archivos de texto (*.txt)|*.txt|Todos los archivos (*.*)|*.*'
    Options = [ofOverwritePrompt, ofHideReadOnly, ofEnableSizing]
    Left = 88
    Top = 680
  end
  object MainMenu: TMainMenu
    Left = 128
    Top = 680
    object mnuFile: TMenuItem
      Caption = '&Archivo'
      object mnuFileExit: TMenuItem
        Caption = '&Salir'
        ShortCut = 32883
        OnClick = mnuFileExitClick
      end
    end
    object mnuTools: TMenuItem
      Caption = '&Herramientas'
      object mnuToolsCreateTestFile: TMenuItem
        Caption = 'Crear Archivo de &Prueba'
        OnClick = mnuToolsCreateTestFileClick
      end
      object Sep1: TMenuItem
        Caption = '-'
      end
      object mnuToolsLoadConfig: TMenuItem
        Caption = '&Cargar Configuraci'#243'n...'
        OnClick = mnuToolsLoadConfigClick
      end
      object mnuToolsSaveConfig: TMenuItem
        Caption = '&Guardar Configuraci'#243'n...'
        OnClick = mnuToolsSaveConfigClick
      end
      object mnuToolsRunAllTests: TMenuItem
        Caption = 'Ejecutar &Todas las Pruebas'
        OnClick = mnuToolsRunAllTestsClick
      end
    end
    object mnuHelp: TMenuItem
      Caption = 'A&yuda'
      object mnuHelpAbout: TMenuItem
        Caption = '&Acerca de...'
        OnClick = mnuHelpAboutClick
      end
    end
  end
  object tmrUpdate: TTimer
    Enabled = False
    Interval = 1000
    OnTimer = tmrUpdateTimer
    Left = 168
    Top = 680
  end
end