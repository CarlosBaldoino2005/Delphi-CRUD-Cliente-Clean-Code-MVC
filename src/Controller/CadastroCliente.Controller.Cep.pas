unit CadastroCliente.Controller.Cep;

interface

uses
  System.Generics.Collections,
  CadastroCliente.Model.Cep,
  CadastroCliente.Service.CepApi;

type
  // Controller com validacoes simples antes de chamar as APIs de CEP.
  TCepController = class
  private
    FCepApi: TCepApiService;

    function ApenasDigitos(const AValor: string): string;
  public
    constructor Create;
    destructor Destroy; override;

    function ConsultarCep(const ACep: string): TCepInfo;
    function BuscarPorEndereco(const AUF, ACidade, ALogradouro: string): TObjectList<TCepInfo>;
  end;

implementation

uses
  System.SysUtils;

function TCepController.ApenasDigitos(const AValor: string): string;
var
  LChar: Char;
begin
  Result := '';
  for LChar in AValor do
    if CharInSet(LChar, ['0'..'9']) then
      Result := Result + LChar;
end;

function TCepController.BuscarPorEndereco(const AUF, ACidade,
  ALogradouro: string): TObjectList<TCepInfo>;
begin
  if Length(Trim(AUF)) <> 2 then
    raise Exception.Create('Informe a UF com 2 letras.');

  if Trim(ACidade) = '' then
    raise Exception.Create('Informe a cidade.');

  if Length(Trim(ALogradouro)) < 3 then
    raise Exception.Create('Informe pelo menos 3 caracteres do logradouro.');

  Result := FCepApi.BuscarPorEndereco(UpperCase(Trim(AUF)), Trim(ACidade), Trim(ALogradouro));
end;

function TCepController.ConsultarCep(const ACep: string): TCepInfo;
var
  LCep: string;
begin
  LCep := ApenasDigitos(ACep);
  if Length(LCep) <> 8 then
    raise Exception.Create('Informe um CEP com 8 digitos.');

  Result := FCepApi.BuscarPorCep(LCep);
end;

constructor TCepController.Create;
begin
  inherited Create;
  FCepApi := TCepApiService.Create;
end;

destructor TCepController.Destroy;
begin
  FCepApi.Free;
  inherited;
end;

end.
