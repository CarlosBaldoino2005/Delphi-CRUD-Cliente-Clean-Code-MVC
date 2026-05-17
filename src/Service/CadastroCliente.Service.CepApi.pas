unit CadastroCliente.Service.CepApi;

interface

uses
  System.Generics.Collections,
  CadastroCliente.Model.Cep;

type
  // Service que conversa com APIs publicas para localizar endereco por CEP ou por texto.
  TCepApiService = class
  public
    function BuscarPorCep(const ACep: string): TCepInfo;
    function BuscarPorEndereco(const AUF, ACidade, ALogradouro: string): TObjectList<TCepInfo>;
  end;

implementation

uses
  System.JSON,
  System.NetEncoding,
  System.Net.HttpClient,
  System.SysUtils;

const
  VIA_CEP_BASE_URL = 'https://viacep.com.br/ws';
  BRASIL_API_BASE_URL = 'https://brasilapi.com.br/api/cep/v2';

function EncodePathSegment(const AValue: string): string;
begin
  // Mantem a URL valida mesmo quando cidade ou rua possuem espacos e acentos.
  Result := TNetEncoding.URL.Encode(AValue.Trim).Replace('+', '%20');
end;

function JsonString(const AJson: TJSONObject; const AName: string): string;
var
  LValue: TJSONValue;
begin
  Result := '';
  if not Assigned(AJson) then
    Exit;

  LValue := AJson.GetValue(AName);
  if Assigned(LValue) and not (LValue is TJSONNull) then
    Result := LValue.Value;
end;

function HttpGet(const AUrl, AApiName: string): string;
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
      raise Exception.CreateFmt('%s retornou HTTP %d.', [AApiName, LResponse.StatusCode]);

    Result := LResponse.ContentAsString(TEncoding.UTF8);
  finally
    LClient.Free;
  end;
end;

function HasErro(const AJson: TJSONObject): Boolean;
var
  LValue: TJSONValue;
begin
  Result := False;
  if not Assigned(AJson) then
    Exit;

  LValue := AJson.GetValue('erro');
  Result := Assigned(LValue) and SameText(LValue.Value, 'true');
end;

function CepFromBrasilApiJson(const AJson: TJSONObject): TCepInfo;
begin
  Result := TCepInfo.Create;
  Result.Cep := JsonString(AJson, 'cep');
  Result.Logradouro := JsonString(AJson, 'street');
  Result.Bairro := JsonString(AJson, 'neighborhood');
  Result.Localidade := JsonString(AJson, 'city');
  Result.UF := JsonString(AJson, 'state');
end;

procedure AddIfHasCep(const ALista: TObjectList<TCepInfo>; const ACep: TCepInfo);
begin
  if Assigned(ACep) and (ACep.Cep.Trim <> '') then
    ALista.Add(ACep)
  else
    ACep.Free;
end;

function BuscarCepViaCep(const ACep: string): TCepInfo;
var
  LJsonValue: TJSONValue;
  LJsonObject: TJSONObject;
begin
  Result := nil;
  LJsonValue := TJSONObject.ParseJSONValue(HttpGet(
    Format('%s/%s/json/', [VIA_CEP_BASE_URL, EncodePathSegment(ACep)]), 'ViaCEP'));
  try
    if not (LJsonValue is TJSONObject) then
      raise Exception.Create('Resposta inesperada da API ViaCEP.');

    LJsonObject := TJSONObject(LJsonValue);
    if HasErro(LJsonObject) then
      raise Exception.Create('CEP nao encontrado na API ViaCEP.');

    Result := TCepInfo.FromJson(LJsonObject);
  finally
    LJsonValue.Free;
  end;
end;

function BuscarCepBrasilApi(const ACep: string): TCepInfo;
var
  LJsonValue: TJSONValue;
begin
  Result := nil;
  LJsonValue := TJSONObject.ParseJSONValue(HttpGet(
    Format('%s/%s', [BRASIL_API_BASE_URL, EncodePathSegment(ACep)]), 'BrasilAPI'));
  try
    if not (LJsonValue is TJSONObject) then
      raise Exception.Create('Resposta inesperada da API BrasilAPI.');

    Result := CepFromBrasilApiJson(TJSONObject(LJsonValue));
  finally
    LJsonValue.Free;
  end;
end;

{ TCepApiService }

function TCepApiService.BuscarPorCep(const ACep: string): TCepInfo;
var
  LUltimoErro: string;
begin
  try
    Exit(BuscarCepViaCep(ACep));
  except
    on E: Exception do
      LUltimoErro := E.Message;
  end;

  try
    Exit(BuscarCepBrasilApi(ACep));
  except
    on E: Exception do
      LUltimoErro := E.Message;
  end;

  raise Exception.Create('Nao foi possivel consultar o CEP. Ultimo erro: ' + LUltimoErro);
end;

function TCepApiService.BuscarPorEndereco(const AUF, ACidade,
  ALogradouro: string): TObjectList<TCepInfo>;
var
  LJsonValue: TJSONValue;
  LJsonArray: TJSONArray;
  LItem: TJSONValue;
  LUrl: string;
begin
  Result := TObjectList<TCepInfo>.Create(True);
  try
    // ViaCEP permite buscar CEPs informando UF, cidade e parte do logradouro.
    LUrl := Format('%s/%s/%s/%s/json/',
      [VIA_CEP_BASE_URL, EncodePathSegment(AUF), EncodePathSegment(ACidade), EncodePathSegment(ALogradouro)]);

    LJsonValue := TJSONObject.ParseJSONValue(HttpGet(LUrl, 'ViaCEP'));
    try
      if LJsonValue is TJSONObject then
      begin
        if HasErro(TJSONObject(LJsonValue)) then
          Exit;

        raise Exception.Create('Resposta inesperada da API ViaCEP.');
      end;

      if not (LJsonValue is TJSONArray) then
        raise Exception.Create('Resposta inesperada da API ViaCEP.');

      LJsonArray := TJSONArray(LJsonValue);
      for LItem in LJsonArray do
        if LItem is TJSONObject then
          AddIfHasCep(Result, TCepInfo.FromJson(TJSONObject(LItem)));
    finally
      LJsonValue.Free;
    end;
  except
    Result.Free;
    raise;
  end;
end;

end.
