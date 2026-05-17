unit CadastroCliente.Model.Configuracao;

interface

type
  // Guarda as informacoes lidas do arquivo INI para abrir o banco Firebird.
  TConfiguracaoBanco = class
  private
    FServidor: string;
    FPorta: Integer;
    FCaminhoBanco: string;
    FUsuario: string;
    FSenha: string;
    FCharset: string;
  public
    property Servidor: string read FServidor write FServidor;
    property Porta: Integer read FPorta write FPorta;
    property CaminhoBanco: string read FCaminhoBanco write FCaminhoBanco;
    property Usuario: string read FUsuario write FUsuario;
    property Senha: string read FSenha write FSenha;
    property Charset: string read FCharset write FCharset;
  end;

implementation

end.
