unit CadastroCliente.Service.Conexao;

interface

uses
  CadastroCliente.Model.Configuracao,
  FireDAC.Comp.UI,
  FireDAC.VCLUI.Wait,
  FireDAC.Comp.Client;

type
  // Mantem a conexao Firebird viva enquanto o sistema esta aberto.
  TConexaoService = class
  private
    FConfiguracao: TConfiguracaoBanco;
    FConexao: TFDConnection;
    FWaitCursor: TFDGUIxWaitCursor;
    FBancoNovo: Boolean;

    procedure ConfigurarConexao;
    procedure GarantirPastaBanco;
  public
    constructor Create(const AConfiguracao: TConfiguracaoBanco);
    destructor Destroy; override;

    procedure Conectar;

    property Conexao: TFDConnection read FConexao;
    property BancoNovo: Boolean read FBancoNovo;
  end;

implementation

uses
  System.IOUtils,
  System.SysUtils,
  CadastroCliente.Service.Log,
  FireDAC.Phys.FB,
  FireDAC.Stan.Async,
  FireDAC.Stan.Def,
  FireDAC.Stan.Error,
  FireDAC.Stan.Intf,
  FireDAC.Stan.Option,
  FireDAC.UI.Intf;

{ TConexaoService }

procedure TConexaoService.ConfigurarConexao;
begin
  FConexao.Params.Clear;
  FConexao.Params.Values['DriverID'] := 'FB';
  FConexao.Params.Values['Server'] := FConfiguracao.Servidor;
  FConexao.Params.Values['Port'] := FConfiguracao.Porta.ToString;
  FConexao.Params.Values['Database'] := FConfiguracao.CaminhoBanco;
  FConexao.Params.Values['User_Name'] := FConfiguracao.Usuario;
  FConexao.Params.Values['Password'] := FConfiguracao.Senha;
  FConexao.Params.Values['CharacterSet'] := FConfiguracao.Charset;
  FConexao.LoginPrompt := False;
end;

procedure TConexaoService.Conectar;
begin
  GarantirPastaBanco;
  ConfigurarConexao;

  try
    // FireDAC cria o arquivo do banco quando o driver Firebird aceita CreateDatabase.
    FBancoNovo := not TFile.Exists(FConfiguracao.CaminhoBanco);
    if FBancoNovo then
      FConexao.Params.Values['CreateDatabase'] := 'Yes';

    FConexao.Connected := True;
    TLogService.DefinirConexaoBanco(FConexao);
    TLogService.Registrar('BANCO', 'Conexao com Firebird aberta.');
  except
    on E: Exception do
    begin
      TLogService.RegistrarErro('Falha ao conectar/criar banco Firebird: ' + E.Message);
      raise;
    end;
  end;
end;

constructor TConexaoService.Create(const AConfiguracao: TConfiguracaoBanco);
begin
  inherited Create;
  FConfiguracao := AConfiguracao;
  // Este componente registra a factory visual que o FireDAC usa internamente.
  FWaitCursor := TFDGUIxWaitCursor.Create(nil);
  FWaitCursor.Provider := 'Forms';
  FConexao := TFDConnection.Create(nil);
end;

destructor TConexaoService.Destroy;
begin
  if Assigned(FConexao) and FConexao.Connected then
    FConexao.Connected := False;

  FConexao.Free;
  FWaitCursor.Free;
  inherited;
end;

procedure TConexaoService.GarantirPastaBanco;
var
  LCaminhoPasta: string;
begin
  LCaminhoPasta := ExtractFilePath(FConfiguracao.CaminhoBanco);
  if Trim(LCaminhoPasta) <> '' then
    TDirectory.CreateDirectory(LCaminhoPasta);
end;

end.
