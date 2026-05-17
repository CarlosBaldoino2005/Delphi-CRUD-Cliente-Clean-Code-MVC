unit CadastroCliente.View.EnderecosForm;

interface

uses
  System.Classes,
  Vcl.Controls,
  Vcl.Forms,
  Vcl.Grids,
  Vcl.StdCtrls,
  CadastroCliente.Controller.Cep,
  CadastroCliente.Model.Cep,
  CadastroCliente.Service.Localidade,
  FireDAC.Comp.Client;

type
  TFrmEnderecosCliente = class(TForm)
    LblTitulo: TLabel;
    LblTipo: TLabel;
    CmbTipo: TComboBox;
    LblCep: TLabel;
    EdtCep: TEdit;
    BtnPesquisarCep: TButton;
    BtnPesquisarEndereco: TButton;
    LblLogradouro: TLabel;
    EdtLogradouro: TEdit;
    LblNumero: TLabel;
    EdtNumero: TEdit;
    LblComplemento: TLabel;
    EdtComplemento: TEdit;
    LblBairro: TLabel;
    EdtBairro: TEdit;
    LblCidade: TLabel;
    CmbCidade: TComboBox;
    LblUF: TLabel;
    CmbUF: TComboBox;
    LblIBGE: TLabel;
    EdtIBGE: TEdit;
    ChkPrincipal: TCheckBox;
    BtnNovo: TButton;
    BtnSalvar: TButton;
    BtnExcluir: TButton;
    GridEnderecos: TStringGrid;
    LblStatus: TLabel;
    procedure BtnExcluirClick(Sender: TObject);
    procedure BtnNovoClick(Sender: TObject);
    procedure BtnPesquisarCepClick(Sender: TObject);
    procedure BtnPesquisarEnderecoClick(Sender: TObject);
    procedure BtnSalvarClick(Sender: TObject);
    procedure CmbUFChange(Sender: TObject);
    procedure EdtCepChange(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure GridEnderecosSelectCell(Sender: TObject; ACol, ARow: Integer;
      var CanSelect: Boolean);
    procedure SomenteNumerosKeyPress(Sender: TObject; var Key: Char);
  private
    FConexao: TFDConnection;
    FCepController: TCepController;
    FLocalidadeService: TLocalidadeService;
    FClienteId: Integer;
    FEnderecoId: Integer;
    // Evita que o evento do combo rode enquanto a propria tela esta carregando cidades.
    FCarregandoCidades: Boolean;
    // Evita loop no OnChange quando a tela aplica a mascara do CEP automaticamente.
    FFormatandoCep: Boolean;

    function ApenasDigitos(const AValor: string): string;
    function CidadeSelecionada: string;
    function EnderecoSelecionadoId: Integer;
    function FormatarCep(const AValor: string): string;
    function UFSelecionada: string;
    procedure CarregarEnderecos;
    procedure CarregarEstados;
    procedure CarregarCidades;
    procedure ConfigurarGrid;
    procedure LimparCampos;
    procedure PreencherEnderecoSelecionado(const ACep: TCepInfo);
    procedure SalvarEndereco;
    procedure SelecionarCidade(const ACidade: string);
    procedure SelecionarUF(const AUF: string);
  public
    destructor Destroy; override;
    procedure Configurar(const AConexao: TFDConnection; const AClienteId: Integer);
  end;

implementation

{$R *.dfm}

uses
  System.Generics.Collections,
  System.SysUtils,
  Vcl.Dialogs,
  CadastroCliente.View.PesquisaCepForm;

{ TFrmEnderecosCliente }

function TFrmEnderecosCliente.ApenasDigitos(const AValor: string): string;
var
  LChar: Char;
begin
  // Normaliza campos mascarados antes de consultar API ou gravar no banco.
  Result := '';
  for LChar in AValor do
    if CharInSet(LChar, ['0'..'9']) then
      Result := Result + LChar;
end;

procedure TFrmEnderecosCliente.BtnExcluirClick(Sender: TObject);
begin
  try
    FEnderecoId := EnderecoSelecionadoId;
    if FEnderecoId <= 0 then
      raise Exception.Create('Selecione um endereco para excluir.');

    FConexao.ExecSQL('delete from ENDERECOS_CLIENTE where ID = :ID', [FEnderecoId]);
    LimparCampos;
    CarregarEnderecos;
  except
    on E: Exception do
      ShowMessage(E.Message);
  end;
end;

procedure TFrmEnderecosCliente.BtnNovoClick(Sender: TObject);
begin
  LimparCampos;
end;

procedure TFrmEnderecosCliente.BtnPesquisarCepClick(Sender: TObject);
var
  LCep: TCepInfo;
begin
  try
    LCep := FCepController.ConsultarCep(EdtCep.Text);
    try
      EdtCep.Text := FormatarCep(LCep.Cep);
      EdtLogradouro.Text := LCep.Logradouro;
      EdtComplemento.Text := LCep.Complemento;
      EdtBairro.Text := LCep.Bairro;
      SelecionarUF(LCep.UF);
      SelecionarCidade(LCep.Localidade);
      EdtIBGE.Text := LCep.IBGE;
    finally
      LCep.Free;
    end;
  except
    on E: Exception do
      ShowMessage(E.Message);
  end;
end;

procedure TFrmEnderecosCliente.BtnPesquisarEnderecoClick(Sender: TObject);
var
  LForm: TFrmPesquisaCep;
begin
  LForm := TFrmPesquisaCep.Create(Self);
  try
    // A pesquisa abre preenchida com os dados ja escolhidos, se existirem.
    LForm.DefinirLocalidadeInicial(UFSelecionada, CidadeSelecionada, EdtLogradouro.Text);

    if (LForm.ShowModal = mrOk) and Assigned(LForm.CepSelecionado) then
      PreencherEnderecoSelecionado(LForm.CepSelecionado);
  finally
    LForm.Free;
  end;
end;

procedure TFrmEnderecosCliente.CarregarCidades;
var
  LCidades: TList<string>;
  LCidade: string;
begin
  FCarregandoCidades := True;
  try
    try
      // Ao trocar a UF, limpamos a cidade para nao manter municipio de outro estado.
      CmbCidade.Clear;
      CmbCidade.ItemIndex := -1;

      if UFSelecionada = '' then
        Exit;

      // Busca somente municipios da UF escolhida, deixando a escolha do usuario mais segura.
      LCidades := FLocalidadeService.ListarCidadesPorUF(UFSelecionada);
      try
        for LCidade in LCidades do
          CmbCidade.Items.Add(LCidade);
      finally
        LCidades.Free;
      end;
    except
      on E: Exception do
        LblStatus.Caption := 'Nao foi possivel carregar cidades: ' + E.Message;
    end;
  finally
    FCarregandoCidades := False;
  end;
end;

procedure TFrmEnderecosCliente.BtnSalvarClick(Sender: TObject);
begin
  try
    SalvarEndereco;
    CarregarEnderecos;
  except
    on E: Exception do
      ShowMessage(E.Message);
  end;
end;

procedure TFrmEnderecosCliente.CarregarEnderecos;
var
  LQuery: TFDQuery;
  LLinha: Integer;
begin
  ConfigurarGrid;
  LQuery := TFDQuery.Create(nil);
  try
    LQuery.Connection := FConexao;
    LQuery.SQL.Text :=
      'select ID, TIPO_ENDERECO, CEP, LOGRADOURO, NUMERO, CIDADE, UF, PRINCIPAL ' +
      'from ENDERECOS_CLIENTE where ID_CLIENTE = :ID_CLIENTE order by PRINCIPAL desc, TIPO_ENDERECO, LOGRADOURO';
    LQuery.ParamByName('ID_CLIENTE').AsInteger := FClienteId;
    LQuery.Open;

    while not LQuery.Eof do
    begin
      // A primeira linha apos o cabecalho ja existe; usamos ela antes de criar novas.
      if (GridEnderecos.RowCount = 2) and (GridEnderecos.Cells[0, 1] = '') then
        LLinha := 1
      else
      begin
        LLinha := GridEnderecos.RowCount;
        GridEnderecos.RowCount := GridEnderecos.RowCount + 1;
      end;
      GridEnderecos.Cells[0, LLinha] := LQuery.FieldByName('ID').AsString;
      GridEnderecos.Cells[1, LLinha] := LQuery.FieldByName('TIPO_ENDERECO').AsString;
      GridEnderecos.Cells[2, LLinha] := FormatarCep(LQuery.FieldByName('CEP').AsString);
      GridEnderecos.Cells[3, LLinha] := LQuery.FieldByName('LOGRADOURO').AsString;
      GridEnderecos.Cells[4, LLinha] := LQuery.FieldByName('NUMERO').AsString;
      GridEnderecos.Cells[5, LLinha] := LQuery.FieldByName('CIDADE').AsString;
      GridEnderecos.Cells[6, LLinha] := LQuery.FieldByName('UF').AsString;
      if LQuery.FieldByName('PRINCIPAL').AsInteger = 1 then
        GridEnderecos.Cells[7, LLinha] := 'Sim'
      else
        GridEnderecos.Cells[7, LLinha] := 'Nao';
      LQuery.Next;
    end;
  finally
    LQuery.Free;
  end;

  LblStatus.Caption := 'Selecione uma linha para alterar ou excluir.';
end;

procedure TFrmEnderecosCliente.CarregarEstados;
var
  LEstados: TList<TEstadoInfo>;
  LEstado: TEstadoInfo;

  procedure AdicionarUF(const AUF: string);
  begin
    CmbUF.Items.Add(AUF);
  end;

begin
  CmbUF.Clear;
  try
    LEstados := FLocalidadeService.ListarEstados;
    try
      for LEstado in LEstados do
        CmbUF.Items.Add(Format('%s - %s', [LEstado.UF, LEstado.Nome]));
    finally
      LEstados.Free;
    end;
  except
    on E: Exception do
    begin
      // Fallback local para permitir uso do sistema mesmo se o IBGE estiver fora.
      AdicionarUF('AC'); AdicionarUF('AL'); AdicionarUF('AP'); AdicionarUF('AM');
      AdicionarUF('BA'); AdicionarUF('CE'); AdicionarUF('DF'); AdicionarUF('ES');
      AdicionarUF('GO'); AdicionarUF('MA'); AdicionarUF('MT'); AdicionarUF('MS');
      AdicionarUF('MG'); AdicionarUF('PA'); AdicionarUF('PB'); AdicionarUF('PR');
      AdicionarUF('PE'); AdicionarUF('PI'); AdicionarUF('RJ'); AdicionarUF('RN');
      AdicionarUF('RS'); AdicionarUF('RO'); AdicionarUF('RR'); AdicionarUF('SC');
      AdicionarUF('SP'); AdicionarUF('SE'); AdicionarUF('TO');
      LblStatus.Caption := 'Estados carregados localmente. IBGE indisponivel: ' + E.Message;
    end;
  end;
end;

function TFrmEnderecosCliente.CidadeSelecionada: string;
begin
  Result := '';
  if CmbCidade.ItemIndex >= 0 then
    Result := CmbCidade.Items[CmbCidade.ItemIndex];
end;

procedure TFrmEnderecosCliente.CmbUFChange(Sender: TObject);
begin
  if not FCarregandoCidades then
    CarregarCidades;
end;

procedure TFrmEnderecosCliente.Configurar(const AConexao: TFDConnection;
  const AClienteId: Integer);
begin
  FConexao := AConexao;
  FClienteId := AClienteId;
  CarregarEnderecos;
end;

procedure TFrmEnderecosCliente.ConfigurarGrid;
begin
  GridEnderecos.RowCount := 2;
  GridEnderecos.FixedRows := 1;
  GridEnderecos.Cells[0, 0] := 'Codigo';
  GridEnderecos.Cells[1, 0] := 'Tipo';
  GridEnderecos.Cells[2, 0] := 'CEP';
  GridEnderecos.Cells[3, 0] := 'Logradouro';
  GridEnderecos.Cells[4, 0] := 'Numero';
  GridEnderecos.Cells[5, 0] := 'Cidade';
  GridEnderecos.Cells[6, 0] := 'UF';
  GridEnderecos.Cells[7, 0] := 'Principal';
  GridEnderecos.Rows[1].Clear;
end;

destructor TFrmEnderecosCliente.Destroy;
begin
  FLocalidadeService.Free;
  FCepController.Free;
  inherited;
end;

function TFrmEnderecosCliente.EnderecoSelecionadoId: Integer;
begin
  Result := 0;
  if (GridEnderecos.Row > 0) and (Trim(GridEnderecos.Cells[0, GridEnderecos.Row]) <> '') then
    Result := StrToIntDef(GridEnderecos.Cells[0, GridEnderecos.Row], 0);
end;

procedure TFrmEnderecosCliente.EdtCepChange(Sender: TObject);
var
  LTextoFormatado: string;
begin
  if FFormatandoCep then
    Exit;

  FFormatandoCep := True;
  try
    // Mantem o usuario digitando apenas numeros, exibindo o CEP no padrao 00000-000.
    LTextoFormatado := FormatarCep(EdtCep.Text);
    if EdtCep.Text <> LTextoFormatado then
    begin
      EdtCep.Text := LTextoFormatado;
      EdtCep.SelStart := Length(EdtCep.Text);
    end;
  finally
    FFormatandoCep := False;
  end;
end;

procedure TFrmEnderecosCliente.FormCreate(Sender: TObject);
begin
  FEnderecoId := 0;
  FClienteId := 0;
  FFormatandoCep := False;
  FCepController := TCepController.Create;
  FLocalidadeService := TLocalidadeService.Create;
  CmbTipo.ItemIndex := 0;
  ConfigurarGrid;
  CarregarEstados;
end;

procedure TFrmEnderecosCliente.GridEnderecosSelectCell(Sender: TObject; ACol,
  ARow: Integer; var CanSelect: Boolean);
var
  LQuery: TFDQuery;
begin
  CanSelect := True;
  if ARow <= 0 then
    Exit;

  FEnderecoId := StrToIntDef(GridEnderecos.Cells[0, ARow], 0);
  if FEnderecoId <= 0 then
    Exit;

  LQuery := TFDQuery.Create(nil);
  try
    LQuery.Connection := FConexao;
    LQuery.SQL.Text := 'select * from ENDERECOS_CLIENTE where ID = :ID';
    LQuery.ParamByName('ID').AsInteger := FEnderecoId;
    LQuery.Open;

    if not LQuery.IsEmpty then
    begin
      CmbTipo.ItemIndex := CmbTipo.Items.IndexOf(LQuery.FieldByName('TIPO_ENDERECO').AsString);
      if CmbTipo.ItemIndex < 0 then
        CmbTipo.ItemIndex := 0;
      EdtCep.Text := FormatarCep(LQuery.FieldByName('CEP').AsString);
      EdtLogradouro.Text := LQuery.FieldByName('LOGRADOURO').AsString;
      EdtNumero.Text := LQuery.FieldByName('NUMERO').AsString;
      EdtComplemento.Text := LQuery.FieldByName('COMPLEMENTO').AsString;
      EdtBairro.Text := LQuery.FieldByName('BAIRRO').AsString;
      SelecionarUF(LQuery.FieldByName('UF').AsString);
      SelecionarCidade(LQuery.FieldByName('CIDADE').AsString);
      EdtIBGE.Text := LQuery.FieldByName('CODIGO_IBGE').AsString;
      ChkPrincipal.Checked := LQuery.FieldByName('PRINCIPAL').AsInteger = 1;
    end;
  finally
    LQuery.Free;
  end;
end;

procedure TFrmEnderecosCliente.LimparCampos;
begin
  FEnderecoId := 0;
  CmbTipo.ItemIndex := 0;
  EdtCep.Text := '';
  EdtLogradouro.Text := '';
  EdtNumero.Text := '';
  EdtComplemento.Text := '';
  EdtBairro.Text := '';
  CmbCidade.ItemIndex := -1;
  CmbUF.ItemIndex := -1;
  CmbCidade.Clear;
  EdtIBGE.Text := '';
  ChkPrincipal.Checked := False;
end;

procedure TFrmEnderecosCliente.PreencherEnderecoSelecionado(const ACep: TCepInfo);
begin
  EdtCep.Text := FormatarCep(ACep.Cep);
  EdtLogradouro.Text := ACep.Logradouro;
  EdtBairro.Text := ACep.Bairro;
  SelecionarUF(ACep.UF);
  SelecionarCidade(ACep.Localidade);
  EdtIBGE.Text := ACep.IBGE;
  LblStatus.Caption := 'Endereco preenchido pelo CEP selecionado.';
end;

function TFrmEnderecosCliente.FormatarCep(const AValor: string): string;
var
  LDigitos: string;
begin
  LDigitos := Copy(ApenasDigitos(AValor), 1, 8);
  Result := LDigitos;

  if Length(LDigitos) > 5 then
    Result := Copy(LDigitos, 1, 5) + '-' + Copy(LDigitos, 6, 3);
end;

procedure TFrmEnderecosCliente.SalvarEndereco;
var
  LPrincipal: Integer;
begin
  if Length(ApenasDigitos(EdtCep.Text)) <> 8 then
    raise Exception.Create('Informe um CEP com 8 digitos.');

  if Trim(EdtLogradouro.Text) = '' then
    raise Exception.Create('Informe o logradouro.');

  if Trim(EdtNumero.Text) = '' then
    raise Exception.Create('Informe o numero.');

  if CidadeSelecionada = '' then
    raise Exception.Create('Informe a cidade.');

  if Length(UFSelecionada) <> 2 then
    raise Exception.Create('Informe a UF com 2 letras.');

  LPrincipal := Ord(ChkPrincipal.Checked);
  FConexao.StartTransaction;
  try
    if LPrincipal = 1 then
      FConexao.ExecSQL('update ENDERECOS_CLIENTE set PRINCIPAL = 0 where ID_CLIENTE = :ID_CLIENTE', [FClienteId]);

    if FEnderecoId = 0 then
      FConexao.ExecSQL(
        'insert into ENDERECOS_CLIENTE (ID_CLIENTE, TIPO_ENDERECO, CEP, LOGRADOURO, NUMERO, COMPLEMENTO, BAIRRO, CIDADE, UF, CODIGO_IBGE, PRINCIPAL) ' +
        'values (:ID_CLIENTE, :TIPO_ENDERECO, :CEP, :LOGRADOURO, :NUMERO, :COMPLEMENTO, :BAIRRO, :CIDADE, :UF, :CODIGO_IBGE, :PRINCIPAL)',
        [FClienteId, CmbTipo.Items[CmbTipo.ItemIndex], ApenasDigitos(EdtCep.Text), Trim(EdtLogradouro.Text),
         Trim(EdtNumero.Text), Trim(EdtComplemento.Text), Trim(EdtBairro.Text), CidadeSelecionada,
         UFSelecionada, Trim(EdtIBGE.Text), LPrincipal])
    else
      FConexao.ExecSQL(
        'update ENDERECOS_CLIENTE set TIPO_ENDERECO = :TIPO_ENDERECO, CEP = :CEP, LOGRADOURO = :LOGRADOURO, ' +
        'NUMERO = :NUMERO, COMPLEMENTO = :COMPLEMENTO, BAIRRO = :BAIRRO, CIDADE = :CIDADE, UF = :UF, ' +
        'CODIGO_IBGE = :CODIGO_IBGE, PRINCIPAL = :PRINCIPAL where ID = :ID',
        [CmbTipo.Items[CmbTipo.ItemIndex], ApenasDigitos(EdtCep.Text), Trim(EdtLogradouro.Text),
         Trim(EdtNumero.Text), Trim(EdtComplemento.Text), Trim(EdtBairro.Text), CidadeSelecionada,
         UFSelecionada, Trim(EdtIBGE.Text), LPrincipal, FEnderecoId]);

    FConexao.Commit;
    LimparCampos;
  except
    FConexao.Rollback;
    raise;
  end;
end;

procedure TFrmEnderecosCliente.SelecionarCidade(const ACidade: string);
var
  I: Integer;
begin
  for I := 0 to CmbCidade.Items.Count - 1 do
    if SameText(CmbCidade.Items[I], ACidade) then
    begin
      CmbCidade.ItemIndex := I;
      Exit;
    end;

  if Trim(ACidade) <> '' then
  begin
    CmbCidade.Items.Add(ACidade);
    CmbCidade.ItemIndex := CmbCidade.Items.Count - 1;
  end;
end;

procedure TFrmEnderecosCliente.SelecionarUF(const AUF: string);
var
  I: Integer;
  LUF: string;
begin
  LUF := UpperCase(Trim(AUF));
  if LUF = '' then
    Exit;

  for I := 0 to CmbUF.Items.Count - 1 do
    if SameText(Copy(CmbUF.Items[I], 1, 2), LUF) then
    begin
      FCarregandoCidades := True;
      try
        CmbUF.ItemIndex := I;
      finally
        FCarregandoCidades := False;
      end;
      CarregarCidades;
      Exit;
    end;

  CmbUF.Items.Add(LUF);
  FCarregandoCidades := True;
  try
    CmbUF.ItemIndex := CmbUF.Items.Count - 1;
  finally
    FCarregandoCidades := False;
  end;
  CarregarCidades;
end;

procedure TFrmEnderecosCliente.SomenteNumerosKeyPress(Sender: TObject;
  var Key: Char);
begin
  // Permite apagar, mas bloqueia letras e simbolos no campo CEP.
  if not CharInSet(Key, ['0'..'9', #8]) then
    Key := #0;
end;

function TFrmEnderecosCliente.UFSelecionada: string;
var
  LTexto: string;
begin
  // O texto do combo pode vir como "SP - Sao Paulo"; a busca usa apenas os 2 primeiros caracteres.
  Result := '';
  if CmbUF.ItemIndex < 0 then
    Exit;

  LTexto := CmbUF.Items[CmbUF.ItemIndex];
  if Length(LTexto) >= 2 then
    Result := UpperCase(Copy(LTexto, 1, 2));
end;

end.
