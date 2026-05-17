unit CadastroCliente.Model.Cliente;

interface

uses
  System.SysUtils;

type
  // Dados principais do cliente cadastrados pelo usuario.
  TCliente = class
  private
    FId: Integer;
    FTipoPessoa: string;
    FNomeRazaoSocial: string;
    FNomeFantasia: string;
    FCpfCnpj: string;
    FRgIe: string;
    FNomePai: string;
    FNomeMae: string;
    FDataNascimento: TDateTime;
    FEmail: string;
    FTelefone: string;
    FCelular: string;
    FObservacoes: string;
    FAtivo: Boolean;
  public
    constructor Create;

    property Id: Integer read FId write FId;
    property TipoPessoa: string read FTipoPessoa write FTipoPessoa;
    property NomeRazaoSocial: string read FNomeRazaoSocial write FNomeRazaoSocial;
    property NomeFantasia: string read FNomeFantasia write FNomeFantasia;
    property CpfCnpj: string read FCpfCnpj write FCpfCnpj;
    property RgIe: string read FRgIe write FRgIe;
    property NomePai: string read FNomePai write FNomePai;
    property NomeMae: string read FNomeMae write FNomeMae;
    property DataNascimento: TDateTime read FDataNascimento write FDataNascimento;
    property Email: string read FEmail write FEmail;
    property Telefone: string read FTelefone write FTelefone;
    property Celular: string read FCelular write FCelular;
    property Observacoes: string read FObservacoes write FObservacoes;
    property Ativo: Boolean read FAtivo write FAtivo;
  end;

  // Dados de endereco vinculados ao cliente.
  TEnderecoCliente = class
  private
    FId: Integer;
    FIdCliente: Integer;
    FCep: string;
    FLogradouro: string;
    FNumero: string;
    FComplemento: string;
    FBairro: string;
    FCidade: string;
    FUF: string;
    FCodigoIBGE: string;
    FTipoEndereco: string;
    FPrincipal: Boolean;
  public
    property Id: Integer read FId write FId;
    property IdCliente: Integer read FIdCliente write FIdCliente;
    property Cep: string read FCep write FCep;
    property Logradouro: string read FLogradouro write FLogradouro;
    property Numero: string read FNumero write FNumero;
    property Complemento: string read FComplemento write FComplemento;
    property Bairro: string read FBairro write FBairro;
    property Cidade: string read FCidade write FCidade;
    property UF: string read FUF write FUF;
    property CodigoIBGE: string read FCodigoIBGE write FCodigoIBGE;
    property TipoEndereco: string read FTipoEndereco write FTipoEndereco;
    property Principal: Boolean read FPrincipal write FPrincipal;
  end;

  // Telefone vinculado ao cliente. Um cliente pode ter varios telefones.
  TTelefoneCliente = class
  private
    FId: Integer;
    FIdCliente: Integer;
    FTipoTelefone: string;
    FNumero: string;
    FObservacao: string;
    FPrincipal: Boolean;
  public
    property Id: Integer read FId write FId;
    property IdCliente: Integer read FIdCliente write FIdCliente;
    property TipoTelefone: string read FTipoTelefone write FTipoTelefone;
    property Numero: string read FNumero write FNumero;
    property Observacao: string read FObservacao write FObservacao;
    property Principal: Boolean read FPrincipal write FPrincipal;
  end;

  // Junta cliente e endereco para a tela salvar tudo em uma unica acao.
  TCadastroCliente = class
  private
    FCliente: TCliente;
    FEndereco: TEnderecoCliente;
  public
    constructor Create;
    destructor Destroy; override;

    property Cliente: TCliente read FCliente;
    property Endereco: TEnderecoCliente read FEndereco;
  end;

implementation

{ TCliente }

constructor TCliente.Create;
begin
  inherited Create;
  // Um cliente novo sempre comeca ativo para evitar cadastro desabilitado sem querer.
  FAtivo := True;
end;

{ TCadastroCliente }

constructor TCadastroCliente.Create;
begin
  inherited Create;
  // Cada cadastro possui seus proprios objetos para evitar dados compartilhados.
  FCliente := TCliente.Create;
  FEndereco := TEnderecoCliente.Create;
end;

destructor TCadastroCliente.Destroy;
begin
  FEndereco.Free;
  FCliente.Free;
  inherited;
end;

end.
