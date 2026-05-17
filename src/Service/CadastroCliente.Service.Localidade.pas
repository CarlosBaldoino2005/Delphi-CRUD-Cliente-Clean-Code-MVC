unit CadastroCliente.Service.Localidade;

interface

uses
  System.Generics.Collections;

type
  // Guarda a sigla e o nome completo de um estado brasileiro.
  TEstadoInfo = record
    UF: string;
    Nome: string;
  end;

  // Busca estados e cidades na API publica do IBGE.
  TLocalidadeService = class
  public
    function ListarEstados: TList<TEstadoInfo>;
    function ListarCidadesPorUF(const AUF: string): TList<string>;
  end;

implementation

uses
  System.JSON,
  System.Net.HttpClient,
  System.SysUtils;

const
  IBGE_ESTADOS_URL = 'https://servicodados.ibge.gov.br/api/v1/localidades/estados?orderBy=nome';
  IBGE_CIDADES_URL = 'https://servicodados.ibge.gov.br/api/v1/localidades/estados/%s/municipios?orderBy=nome';

function HttpGet(const AUrl: string): string;
var
  LClient: THTTPClient;
  LResponse: IHTTPResponse;
begin
  LClient := THTTPClient.Create;
  try
    LClient.ConnectionTimeout := 5000;
    LClient.ResponseTimeout := 8000;
    LClient.UserAgent := 'CadastroCliente/1.0';
    LResponse := LClient.Get(AUrl);

    if LResponse.StatusCode <> 200 then
      raise Exception.CreateFmt('A API do IBGE retornou HTTP %d.', [LResponse.StatusCode]);

    Result := LResponse.ContentAsString(TEncoding.UTF8);
  finally
    LClient.Free;
  end;
end;

function JsonString(const AJson: TJSONObject; const AName: string): string;
var
  LValue: TJSONValue;
begin
  Result := '';
  LValue := AJson.GetValue(AName);
  if Assigned(LValue) and not (LValue is TJSONNull) then
    Result := LValue.Value;
end;

{ TLocalidadeService }

function TLocalidadeService.ListarCidadesPorUF(const AUF: string): TList<string>;
var
  LJsonValue: TJSONValue;
  LJsonArray: TJSONArray;
  LItem: TJSONValue;
  LNome: string;
begin
  Result := TList<string>.Create;
  try
    LJsonValue := TJSONObject.ParseJSONValue(HttpGet(Format(IBGE_CIDADES_URL, [UpperCase(Trim(AUF))])));
    try
      if not (LJsonValue is TJSONArray) then
        raise Exception.Create('Resposta inesperada da API do IBGE.');

      LJsonArray := TJSONArray(LJsonValue);
      for LItem in LJsonArray do
        if LItem is TJSONObject then
        begin
          LNome := JsonString(TJSONObject(LItem), 'nome');
          if LNome <> '' then
            Result.Add(LNome);
        end;
    finally
      LJsonValue.Free;
    end;
  except
    Result.Free;
    raise;
  end;
end;

function TLocalidadeService.ListarEstados: TList<TEstadoInfo>;
var
  LJsonValue: TJSONValue;
  LJsonArray: TJSONArray;
  LItem: TJSONValue;
  LEstado: TEstadoInfo;
begin
  Result := TList<TEstadoInfo>.Create;
  try
    LJsonValue := TJSONObject.ParseJSONValue(HttpGet(IBGE_ESTADOS_URL));
    try
      if not (LJsonValue is TJSONArray) then
        raise Exception.Create('Resposta inesperada da API do IBGE.');

      LJsonArray := TJSONArray(LJsonValue);
      for LItem in LJsonArray do
        if LItem is TJSONObject then
        begin
          LEstado.UF := JsonString(TJSONObject(LItem), 'sigla');
          LEstado.Nome := JsonString(TJSONObject(LItem), 'nome');
          if LEstado.UF <> '' then
            Result.Add(LEstado);
        end;
    finally
      LJsonValue.Free;
    end;
  except
    Result.Free;
    raise;
  end;
end;

end.
