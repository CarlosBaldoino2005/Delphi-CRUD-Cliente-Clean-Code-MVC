unit CadastroCliente.Service.Configuracao;

interface

uses
  CadastroCliente.Model.Configuracao;

type
  // Service responsavel por criar e ler o arquivo INI do sistema.
  TConfiguracaoService = class
  private
    FConfiguracao: TConfiguracaoBanco;
    FCaminhoIni: string;

    function CaminhoExecutavel: string;
    procedure CriarIniPadrao;
    procedure LerIni;
  public
    constructor Create;
    destructor Destroy; override;

    property Configuracao: TConfiguracaoBanco read FConfiguracao;
    property CaminhoIni: string read FCaminhoIni;
  end;

implementation

uses
  System.Classes,
  System.IniFiles,
  System.IOUtils,
  System.SysUtils;

{ TConfiguracaoService }

function TConfiguracaoService.CaminhoExecutavel: string;
begin
  // ExtractFilePath garante que os arquivos fiquem junto do EXE compilado.
  Result := IncludeTrailingPathDelimiter(ExtractFilePath(ParamStr(0)));
end;

constructor TConfiguracaoService.Create;
begin
  inherited Create;
  FConfiguracao := TConfiguracaoBanco.Create;
  FCaminhoIni := TPath.Combine(CaminhoExecutavel, 'CadastroCliente.ini');

  if not TFile.Exists(FCaminhoIni) then
    CriarIniPadrao;

  LerIni;
end;

procedure TConfiguracaoService.CriarIniPadrao;
var
  LIni: TIniFile;
  LCaminhoDados: string;
begin
  // A pasta dados guarda o banco local quando o usuario nao alterar o INI.
  LCaminhoDados := TPath.Combine(CaminhoExecutavel, 'dados');
  TDirectory.CreateDirectory(LCaminhoDados);

  LIni := TIniFile.Create(FCaminhoIni);
  try
    LIni.WriteString('Banco', 'Servidor', 'localhost');
    LIni.WriteInteger('Banco', 'Porta', 3050);
    LIni.WriteString('Banco', 'CaminhoBanco', TPath.Combine(LCaminhoDados, 'CADASTRO_CLIENTE.FDB'));
    LIni.WriteString('Banco', 'Usuario', 'SYSDBA');
    LIni.WriteString('Banco', 'Senha', 'masterkey');
    LIni.WriteString('Banco', 'Charset', 'UTF8');
  finally
    LIni.Free;
  end;
end;

destructor TConfiguracaoService.Destroy;
begin
  FConfiguracao.Free;
  inherited;
end;

procedure TConfiguracaoService.LerIni;
var
  LIni: TIniFile;
begin
  LIni := TIniFile.Create(FCaminhoIni);
  try
    // Cada leitura possui um padrao para manter o sistema abrindo mesmo com chave ausente.
    FConfiguracao.Servidor := LIni.ReadString('Banco', 'Servidor', 'localhost');
    FConfiguracao.Porta := LIni.ReadInteger('Banco', 'Porta', 3050);
    FConfiguracao.CaminhoBanco := LIni.ReadString('Banco', 'CaminhoBanco',
      TPath.Combine(CaminhoExecutavel, 'dados\CADASTRO_CLIENTE.FDB'));
    FConfiguracao.Usuario := LIni.ReadString('Banco', 'Usuario', 'SYSDBA');
    FConfiguracao.Senha := LIni.ReadString('Banco', 'Senha', 'masterkey');
    FConfiguracao.Charset := LIni.ReadString('Banco', 'Charset', 'UTF8');
  finally
    LIni.Free;
  end;
end;

end.
