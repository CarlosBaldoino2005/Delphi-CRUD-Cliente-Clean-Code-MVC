unit CadastroCliente.Model.Cep;

interface

uses
  System.JSON,
  System.SysUtils;

type
  // Modelo simples para transportar os dados de endereco vindos das APIs de CEP.
  TCepInfo = class
  private
    FCep: string;
    FLogradouro: string;
    FComplemento: string;
    FBairro: string;
    FLocalidade: string;
    FUF: string;
    FIBGE: string;
  public
    class function FromJson(const AJson: TJSONObject): TCepInfo; static;

    property Cep: string read FCep write FCep;
    property Logradouro: string read FLogradouro write FLogradouro;
    property Complemento: string read FComplemento write FComplemento;
    property Bairro: string read FBairro write FBairro;
    property Localidade: string read FLocalidade write FLocalidade;
    property UF: string read FUF write FUF;
    property IBGE: string read FIBGE write FIBGE;
  end;

implementation

function JsonString(const AJson: TJSONObject; const AName: string): string;
var
  LValue: TJSONValue;
begin
  // Retorna vazio quando o campo nao existe, evitando erro ao preencher a tela.
  Result := '';
  if not Assigned(AJson) then
    Exit;

  LValue := AJson.GetValue(AName);
  if Assigned(LValue) and not (LValue is TJSONNull) then
    Result := LValue.Value;
end;

{ TCepInfo }

class function TCepInfo.FromJson(const AJson: TJSONObject): TCepInfo;
begin
  Result := TCepInfo.Create;
  Result.Cep := JsonString(AJson, 'cep');
  Result.Logradouro := JsonString(AJson, 'logradouro');
  Result.Complemento := JsonString(AJson, 'complemento');
  Result.Bairro := JsonString(AJson, 'bairro');
  Result.Localidade := JsonString(AJson, 'localidade');
  Result.UF := JsonString(AJson, 'uf');
  Result.IBGE := JsonString(AJson, 'ibge');
end;

end.
