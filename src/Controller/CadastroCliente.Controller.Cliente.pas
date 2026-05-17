unit CadastroCliente.Controller.Cliente;

interface

uses
  System.Generics.Collections,
  CadastroCliente.Model.Cliente,
  FireDAC.Comp.Client;

type
  // Controller responsavel por validar e persistir clientes no Firebird.
  TClienteController = class
  private
    FConexao: TFDConnection;

    function ApenasDigitos(const AValor: string): string;
    function ClienteExisteComDocumento(const ADocumento: string; const AIdAtual: Integer): Boolean;
    function ValidarCpf(const ACpf: string): Boolean;
    function ValidarCnpj(const ACnpj: string): Boolean;
    function ValidarInscricaoEstadual(const AInscricaoEstadual: string): Boolean;
    function ValidarRg(const ARg: string): Boolean;
    procedure CarregarEndereco(const ACadastro: TCadastroCliente);
    procedure ValidarCadastro(const ACadastro: TCadastroCliente);
  public
    constructor Create(const AConexao: TFDConnection);

    function CarregarCliente(const AId: Integer): TCadastroCliente;
    function ListarClientes(const AFiltro: string): TObjectList<TCadastroCliente>;
    function Salvar(const ACadastro: TCadastroCliente): Integer;
    procedure Excluir(const AId: Integer);
  end;

implementation

uses
  System.SysUtils,
  CadastroCliente.Service.Log,
  FireDAC.DApt;

{ TClienteController }

function TClienteController.ApenasDigitos(const AValor: string): string;
var
  LChar: Char;
begin
  Result := '';
  for LChar in AValor do
    if CharInSet(LChar, ['0'..'9']) then
      Result := Result + LChar;
end;

procedure TClienteController.CarregarEndereco(const ACadastro: TCadastroCliente);
var
  LQuery: TFDQuery;
begin
  LQuery := TFDQuery.Create(nil);
  try
    LQuery.Connection := FConexao;
    LQuery.SQL.Text := 'select first 1 * from ENDERECOS_CLIENTE where ID_CLIENTE = :ID_CLIENTE order by ID';
    LQuery.ParamByName('ID_CLIENTE').AsInteger := ACadastro.Cliente.Id;
    LQuery.Open;

    if not LQuery.IsEmpty then
    begin
      ACadastro.Endereco.Id := LQuery.FieldByName('ID').AsInteger;
      ACadastro.Endereco.IdCliente := LQuery.FieldByName('ID_CLIENTE').AsInteger;
      ACadastro.Endereco.Cep := LQuery.FieldByName('CEP').AsString;
      ACadastro.Endereco.Logradouro := LQuery.FieldByName('LOGRADOURO').AsString;
      ACadastro.Endereco.Numero := LQuery.FieldByName('NUMERO').AsString;
      ACadastro.Endereco.Complemento := LQuery.FieldByName('COMPLEMENTO').AsString;
      ACadastro.Endereco.Bairro := LQuery.FieldByName('BAIRRO').AsString;
      ACadastro.Endereco.Cidade := LQuery.FieldByName('CIDADE').AsString;
      ACadastro.Endereco.UF := LQuery.FieldByName('UF').AsString;
      ACadastro.Endereco.CodigoIBGE := LQuery.FieldByName('CODIGO_IBGE').AsString;
    end;
  finally
    LQuery.Free;
  end;
end;

function TClienteController.CarregarCliente(const AId: Integer): TCadastroCliente;
var
  LQuery: TFDQuery;
begin
  Result := TCadastroCliente.Create;
  try
    LQuery := TFDQuery.Create(nil);
    try
      LQuery.Connection := FConexao;
      LQuery.SQL.Text := 'select * from CLIENTES where ID = :ID';
      LQuery.ParamByName('ID').AsInteger := AId;
      LQuery.Open;

      if LQuery.IsEmpty then
        raise Exception.Create('Cliente nao encontrado.');

      Result.Cliente.Id := LQuery.FieldByName('ID').AsInteger;
      Result.Cliente.TipoPessoa := LQuery.FieldByName('TIPO_PESSOA').AsString;
      Result.Cliente.NomeRazaoSocial := LQuery.FieldByName('NOME_RAZAO_SOCIAL').AsString;
      Result.Cliente.NomeFantasia := LQuery.FieldByName('NOME_FANTASIA').AsString;
      Result.Cliente.CpfCnpj := LQuery.FieldByName('CPF_CNPJ').AsString;
      Result.Cliente.RgIe := LQuery.FieldByName('RG_IE').AsString;
      Result.Cliente.NomePai := LQuery.FieldByName('NOME_PAI').AsString;
      Result.Cliente.NomeMae := LQuery.FieldByName('NOME_MAE').AsString;
      if not LQuery.FieldByName('DATA_NASCIMENTO').IsNull then
        Result.Cliente.DataNascimento := LQuery.FieldByName('DATA_NASCIMENTO').AsDateTime;
      Result.Cliente.Email := LQuery.FieldByName('EMAIL').AsString;
      Result.Cliente.Observacoes := LQuery.FieldByName('OBSERVACOES').AsString;
      Result.Cliente.Ativo := LQuery.FieldByName('ATIVO').AsInteger = 1;
    finally
      LQuery.Free;
    end;

    CarregarEndereco(Result);
  except
    on E: Exception do
    begin
      TLogService.RegistrarErro('Funcao TClienteController.CarregarCliente: ' + E.Message);
      Result.Free;
      raise;
    end;
  end;
end;

function TClienteController.ClienteExisteComDocumento(const ADocumento: string;
  const AIdAtual: Integer): Boolean;
var
  LQuery: TFDQuery;
begin
  LQuery := TFDQuery.Create(nil);
  try
    LQuery.Connection := FConexao;
    LQuery.SQL.Text :=
      'select count(*) as TOTAL from CLIENTES where CPF_CNPJ = :CPF_CNPJ and ID <> :ID';
    LQuery.ParamByName('CPF_CNPJ').AsString := ADocumento;
    LQuery.ParamByName('ID').AsInteger := AIdAtual;
    LQuery.Open;
    Result := LQuery.FieldByName('TOTAL').AsInteger > 0;
  finally
    LQuery.Free;
  end;
end;

constructor TClienteController.Create(const AConexao: TFDConnection);
begin
  inherited Create;
  FConexao := AConexao;
end;

procedure TClienteController.Excluir(const AId: Integer);
begin
  if AId <= 0 then
    raise Exception.Create('Selecione um cliente para excluir.');

  FConexao.ExecSQL('delete from CLIENTES where ID = :ID', [AId]);
end;

function TClienteController.ListarClientes(const AFiltro: string): TObjectList<TCadastroCliente>;
var
  LQuery: TFDQuery;
  LCadastro: TCadastroCliente;
  LFiltro: string;
begin
  Result := TObjectList<TCadastroCliente>.Create(True);
  try
    LQuery := TFDQuery.Create(nil);
    try
      LQuery.Connection := FConexao;
      LFiltro := '%' + AFiltro.Trim.ToUpper + '%';

      LQuery.SQL.Text :=
        'select ID, TIPO_PESSOA, NOME_RAZAO_SOCIAL, NOME_FANTASIA, CPF_CNPJ, RG_IE, ATIVO ' +
        'from CLIENTES ' +
        'where (:FILTRO = ''%%'') or (upper(NOME_RAZAO_SOCIAL) like :FILTRO) or (CPF_CNPJ like :FILTRO) ' +
        'order by NOME_RAZAO_SOCIAL';
      LQuery.ParamByName('FILTRO').AsString := LFiltro;
      LQuery.Open;

      while not LQuery.Eof do
      begin
        LCadastro := TCadastroCliente.Create;
        LCadastro.Cliente.Id := LQuery.FieldByName('ID').AsInteger;
        LCadastro.Cliente.TipoPessoa := LQuery.FieldByName('TIPO_PESSOA').AsString;
        LCadastro.Cliente.NomeRazaoSocial := LQuery.FieldByName('NOME_RAZAO_SOCIAL').AsString;
        LCadastro.Cliente.NomeFantasia := LQuery.FieldByName('NOME_FANTASIA').AsString;
        LCadastro.Cliente.CpfCnpj := LQuery.FieldByName('CPF_CNPJ').AsString;
        LCadastro.Cliente.RgIe := LQuery.FieldByName('RG_IE').AsString;
        LCadastro.Cliente.Ativo := LQuery.FieldByName('ATIVO').AsInteger = 1;
        Result.Add(LCadastro);
        LQuery.Next;
      end;
    finally
      LQuery.Free;
    end;
  except
    on E: Exception do
    begin
      TLogService.RegistrarErro('Funcao TClienteController.ListarClientes: ' + E.Message);
      Result.Free;
      raise;
    end;
  end;
end;

function TClienteController.Salvar(const ACadastro: TCadastroCliente): Integer;
var
  LQuery: TFDQuery;
begin
  ValidarCadastro(ACadastro);
  Result := ACadastro.Cliente.Id;

  FConexao.StartTransaction;
  try
    LQuery := TFDQuery.Create(nil);
    try
      LQuery.Connection := FConexao;
      if ACadastro.Cliente.Id = 0 then
      begin
        LQuery.SQL.Text :=
          'insert into CLIENTES (TIPO_PESSOA, NOME_RAZAO_SOCIAL, NOME_FANTASIA, CPF_CNPJ, RG_IE, ' +
          'NOME_PAI, NOME_MAE, DATA_NASCIMENTO, EMAIL, OBSERVACOES, ATIVO) ' +
          'values (:TIPO_PESSOA, :NOME_RAZAO_SOCIAL, :NOME_FANTASIA, :CPF_CNPJ, :RG_IE, ' +
          ':NOME_PAI, :NOME_MAE, :DATA_NASCIMENTO, :EMAIL, :OBSERVACOES, :ATIVO) returning ID';
        LQuery.ParamByName('TIPO_PESSOA').AsString := ACadastro.Cliente.TipoPessoa;
        LQuery.ParamByName('NOME_RAZAO_SOCIAL').AsString := ACadastro.Cliente.NomeRazaoSocial.Trim;
        LQuery.ParamByName('NOME_FANTASIA').AsString := ACadastro.Cliente.NomeFantasia.Trim;
        LQuery.ParamByName('CPF_CNPJ').AsString := ApenasDigitos(ACadastro.Cliente.CpfCnpj);
        LQuery.ParamByName('RG_IE').AsString := ACadastro.Cliente.RgIe.Trim;
        LQuery.ParamByName('NOME_PAI').AsString := ACadastro.Cliente.NomePai.Trim;
        LQuery.ParamByName('NOME_MAE').AsString := ACadastro.Cliente.NomeMae.Trim;
        if ACadastro.Cliente.DataNascimento > 0 then
          LQuery.ParamByName('DATA_NASCIMENTO').AsDate := ACadastro.Cliente.DataNascimento
        else
          LQuery.ParamByName('DATA_NASCIMENTO').Clear;
        LQuery.ParamByName('EMAIL').AsString := ACadastro.Cliente.Email.Trim;
        LQuery.ParamByName('OBSERVACOES').AsString := ACadastro.Cliente.Observacoes.Trim;
        LQuery.ParamByName('ATIVO').AsInteger := Ord(ACadastro.Cliente.Ativo);
        LQuery.Open;
        Result := LQuery.FieldByName('ID').AsInteger;
        ACadastro.Cliente.Id := Result;
      end
      else
      begin
        LQuery.SQL.Text :=
          'update CLIENTES set TIPO_PESSOA = :TIPO_PESSOA, NOME_RAZAO_SOCIAL = :NOME_RAZAO_SOCIAL, ' +
          'NOME_FANTASIA = :NOME_FANTASIA, CPF_CNPJ = :CPF_CNPJ, RG_IE = :RG_IE, ' +
          'NOME_PAI = :NOME_PAI, NOME_MAE = :NOME_MAE, DATA_NASCIMENTO = :DATA_NASCIMENTO, EMAIL = :EMAIL, ' +
          'OBSERVACOES = :OBSERVACOES, ATIVO = :ATIVO, ATUALIZADO_EM = current_timestamp ' +
          'where ID = :ID';
        LQuery.ParamByName('ID').AsInteger := ACadastro.Cliente.Id;
        LQuery.ParamByName('TIPO_PESSOA').AsString := ACadastro.Cliente.TipoPessoa;
        LQuery.ParamByName('NOME_RAZAO_SOCIAL').AsString := ACadastro.Cliente.NomeRazaoSocial.Trim;
        LQuery.ParamByName('NOME_FANTASIA').AsString := ACadastro.Cliente.NomeFantasia.Trim;
        LQuery.ParamByName('CPF_CNPJ').AsString := ApenasDigitos(ACadastro.Cliente.CpfCnpj);
        LQuery.ParamByName('RG_IE').AsString := ACadastro.Cliente.RgIe.Trim;
        LQuery.ParamByName('NOME_PAI').AsString := ACadastro.Cliente.NomePai.Trim;
        LQuery.ParamByName('NOME_MAE').AsString := ACadastro.Cliente.NomeMae.Trim;
        if ACadastro.Cliente.DataNascimento > 0 then
          LQuery.ParamByName('DATA_NASCIMENTO').AsDate := ACadastro.Cliente.DataNascimento
        else
          LQuery.ParamByName('DATA_NASCIMENTO').Clear;
        LQuery.ParamByName('EMAIL').AsString := ACadastro.Cliente.Email.Trim;
        LQuery.ParamByName('OBSERVACOES').AsString := ACadastro.Cliente.Observacoes.Trim;
        LQuery.ParamByName('ATIVO').AsInteger := Ord(ACadastro.Cliente.Ativo);
        LQuery.ExecSQL;
      end;
    finally
      LQuery.Free;
    end;

    FConexao.Commit;
  except
    on E: Exception do
    begin
      FConexao.Rollback;
      TLogService.RegistrarErro('Funcao TClienteController.Salvar: ' + E.Message);
      raise;
    end;
  end;
end;

procedure TClienteController.ValidarCadastro(const ACadastro: TCadastroCliente);
var
  LDocumento: string;
begin
  if ACadastro.Cliente.TipoPessoa.Trim = '' then
    raise Exception.Create('Selecione o tipo de pessoa.');

  if ACadastro.Cliente.NomeRazaoSocial.Trim = '' then
    raise Exception.Create('Informe o nome ou razao social do cliente.');

  LDocumento := ApenasDigitos(ACadastro.Cliente.CpfCnpj);
  if ACadastro.Cliente.TipoPessoa = 'F' then
  begin
    if not ValidarCpf(LDocumento) then
      raise Exception.Create('Informe um CPF valido.');

    if not ValidarRg(ACadastro.Cliente.RgIe) then
      raise Exception.Create('Informe um RG valido, usando apenas letras e numeros.');
  end
  else
  begin
    if not ValidarCnpj(LDocumento) then
      raise Exception.Create('Informe um CNPJ valido.');

    if not ValidarInscricaoEstadual(ACadastro.Cliente.RgIe) then
      raise Exception.Create('Informe uma inscricao estadual valida, usando apenas letras e numeros.');
  end;

  if ClienteExisteComDocumento(LDocumento, ACadastro.Cliente.Id) then
    raise Exception.Create('Ja existe outro cliente com este CPF/CNPJ.');

  if (ACadastro.Cliente.Email.Trim <> '') and
     ((Pos('@', ACadastro.Cliente.Email) = 0) or (Pos('.', ACadastro.Cliente.Email) = 0)) then
    raise Exception.Create('Informe um e-mail valido.');

  // Enderecos e telefones agora sao gerenciados em telas separadas.
end;

function TClienteController.ValidarCnpj(const ACnpj: string): Boolean;
const
  PESO1: array[1..12] of Integer = (5, 4, 3, 2, 9, 8, 7, 6, 5, 4, 3, 2);
  PESO2: array[1..13] of Integer = (6, 5, 4, 3, 2, 9, 8, 7, 6, 5, 4, 3, 2);
var
  I, LSoma, LResto, LDigito1, LDigito2: Integer;
begin
  Result := False;
  if ACnpj.Length <> 14 then
    Exit;

  if StringOfChar(ACnpj[1], 14) = ACnpj then
    Exit;

  LSoma := 0;
  for I := 1 to 12 do
    LSoma := LSoma + (Ord(ACnpj[I]) - Ord('0')) * PESO1[I];
  LResto := LSoma mod 11;
  if LResto < 2 then LDigito1 := 0 else LDigito1 := 11 - LResto;

  LSoma := 0;
  for I := 1 to 13 do
    LSoma := LSoma + (Ord(ACnpj[I]) - Ord('0')) * PESO2[I];
  LResto := LSoma mod 11;
  if LResto < 2 then LDigito2 := 0 else LDigito2 := 11 - LResto;

  Result := ((Ord(ACnpj[13]) - Ord('0')) = LDigito1) and
    ((Ord(ACnpj[14]) - Ord('0')) = LDigito2);
end;

function TClienteController.ValidarCpf(const ACpf: string): Boolean;
var
  I, LSoma, LResto, LDigito1, LDigito2: Integer;
begin
  Result := False;
  if ACpf.Length <> 11 then
    Exit;

  if StringOfChar(ACpf[1], 11) = ACpf then
    Exit;

  LSoma := 0;
  for I := 1 to 9 do
    LSoma := LSoma + (Ord(ACpf[I]) - Ord('0')) * (11 - I);
  LResto := (LSoma * 10) mod 11;
  if LResto = 10 then LResto := 0;
  LDigito1 := LResto;

  LSoma := 0;
  for I := 1 to 10 do
    LSoma := LSoma + (Ord(ACpf[I]) - Ord('0')) * (12 - I);
  LResto := (LSoma * 10) mod 11;
  if LResto = 10 then LResto := 0;
  LDigito2 := LResto;

  Result := ((Ord(ACpf[10]) - Ord('0')) = LDigito1) and
    ((Ord(ACpf[11]) - Ord('0')) = LDigito2);
end;

function TClienteController.ValidarInscricaoEstadual(
  const AInscricaoEstadual: string): Boolean;
var
  LChar: Char;
  LValor: string;
begin
  LValor := AInscricaoEstadual.Trim.ToUpper;
  Result := LValor = '';
  if Result then
    Exit;

  // A IE varia por UF; aqui validamos o formato basico enquanto a UF nao faz parte desta tela.
  if (LValor.Length < 2) or (LValor.Length > 20) then
    Exit(False);

  for LChar in LValor do
    if not CharInSet(LChar, ['0'..'9', 'A'..'Z']) then
      Exit(False);

  Result := True;
end;

function TClienteController.ValidarRg(const ARg: string): Boolean;
var
  LChar: Char;
  LValor: string;
begin
  LValor := ARg.Trim.ToUpper;
  Result := LValor = '';
  if Result then
    Exit;

  // O RG nao tem calculo nacional unico, por isso validamos um formato seguro.
  if (LValor.Length < 4) or (LValor.Length > 20) then
    Exit(False);

  for LChar in LValor do
    if not CharInSet(LChar, ['0'..'9', 'A'..'Z']) then
      Exit(False);

  Result := True;
end;

end.
