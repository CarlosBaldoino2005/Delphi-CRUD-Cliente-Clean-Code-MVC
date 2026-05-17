unit CadastroCliente.View.PesquisaCepForm;

interface

uses
  System.Classes,
  Vcl.Controls,
  Vcl.Forms,
  Vcl.Grids,
  Vcl.StdCtrls,
  CadastroCliente.Controller.Cep,
  CadastroCliente.Model.Cep,
  CadastroCliente.Service.Localidade;

type
  TFrmPesquisaCep = class(TForm)
    LblTitulo: TLabel;
    LblUF: TLabel;
    CmbUF: TComboBox;
    LblCidade: TLabel;
    CmbCidade: TComboBox;
    LblLogradouro: TLabel;
    EdtLogradouro: TEdit;
    BtnPesquisar: TButton;
    GridResultados: TStringGrid;
    BtnSelecionar: TButton;
    BtnCancelar: TButton;
    LblStatus: TLabel;
    procedure BtnCancelarClick(Sender: TObject);
    procedure BtnPesquisarClick(Sender: TObject);
    procedure BtnSelecionarClick(Sender: TObject);
    procedure CmbUFChange(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure GridResultadosDblClick(Sender: TObject);
  private
    FCepSelecionado: TCepInfo;
    FCepController: TCepController;
    FLocalidadeService: TLocalidadeService;
    // Evita que o OnChange da UF dispare enquanto a tela esta carregando dados.
    FCarregandoCidades: Boolean;

    function CidadeSelecionada: string;
    function LinhaSelecionadaValida: Boolean;
    function UFSelecionada: string;
    procedure CarregarCidades;
    procedure CarregarEstados;
    procedure ConfigurarGrid;
    procedure GuardarCepSelecionado;
    procedure PreencherResultadoNaGrid(const ACep: TCepInfo);
    procedure SelecionarCidade(const ACidade: string);
    procedure SelecionarUF(const AUF: string);
    procedure SetStatus(const AMensagem: string);
  public
    destructor Destroy; override;

    procedure DefinirLocalidadeInicial(const AUF, ACidade, ALogradouro: string);

    property CepSelecionado: TCepInfo read FCepSelecionado;
  end;

implementation

{$R *.dfm}

uses
  System.Generics.Collections,
  System.SysUtils,
  Vcl.Dialogs;

{ TFrmPesquisaCep }

procedure TFrmPesquisaCep.BtnCancelarClick(Sender: TObject);
begin
  // Ao cancelar, nao devolvemos endereco nenhum para a tela de cadastro.
  FreeAndNil(FCepSelecionado);
  ModalResult := mrCancel;
end;

procedure TFrmPesquisaCep.BtnPesquisarClick(Sender: TObject);
var
  LLista: TObjectList<TCepInfo>;
  LCep: TCepInfo;
begin
  try
    ConfigurarGrid;
    SetStatus('Pesquisando CEPs...');

    LLista := FCepController.BuscarPorEndereco(UFSelecionada, CidadeSelecionada, EdtLogradouro.Text);
    try
      for LCep in LLista do
        PreencherResultadoNaGrid(LCep);

      SetStatus(Format('%d resultado(s) encontrado(s).', [LLista.Count]));
    finally
      LLista.Free;
    end;
  except
    on E: Exception do
    begin
      SetStatus('Corrija os dados da pesquisa.');
      ShowMessage(E.Message);
    end;
  end;
end;

procedure TFrmPesquisaCep.BtnSelecionarClick(Sender: TObject);
begin
  GuardarCepSelecionado;
end;

procedure TFrmPesquisaCep.ConfigurarGrid;
begin
  GridResultados.RowCount := 2;
  GridResultados.FixedRows := 1;
  GridResultados.Cells[0, 0] := 'CEP';
  GridResultados.Cells[1, 0] := 'Logradouro';
  GridResultados.Cells[2, 0] := 'Bairro';
  GridResultados.Cells[3, 0] := 'Cidade';
  GridResultados.Cells[4, 0] := 'UF';
  GridResultados.Cells[5, 0] := 'IBGE';
  GridResultados.Rows[1].Clear;
end;

procedure TFrmPesquisaCep.CarregarCidades;
var
  LCidades: TList<string>;
  LCidade: string;
begin
  FCarregandoCidades := True;
  try
    try
      // Cada UF tem sua propria lista de municipios, entao a cidade antiga precisa sair.
      CmbCidade.Clear;
      CmbCidade.ItemIndex := -1;

      if UFSelecionada = '' then
        Exit;

      // O IBGE devolve apenas municipios da UF selecionada.
      LCidades := FLocalidadeService.ListarCidadesPorUF(UFSelecionada);
      try
        for LCidade in LCidades do
          CmbCidade.Items.Add(LCidade);
      finally
        LCidades.Free;
      end;
    except
      on E: Exception do
        SetStatus('Nao foi possivel carregar cidades: ' + E.Message);
    end;
  finally
    FCarregandoCidades := False;
  end;
end;

procedure TFrmPesquisaCep.CarregarEstados;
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
      AdicionarUF('AC'); AdicionarUF('AL'); AdicionarUF('AP'); AdicionarUF('AM');
      AdicionarUF('BA'); AdicionarUF('CE'); AdicionarUF('DF'); AdicionarUF('ES');
      AdicionarUF('GO'); AdicionarUF('MA'); AdicionarUF('MT'); AdicionarUF('MS');
      AdicionarUF('MG'); AdicionarUF('PA'); AdicionarUF('PB'); AdicionarUF('PR');
      AdicionarUF('PE'); AdicionarUF('PI'); AdicionarUF('RJ'); AdicionarUF('RN');
      AdicionarUF('RS'); AdicionarUF('RO'); AdicionarUF('RR'); AdicionarUF('SC');
      AdicionarUF('SP'); AdicionarUF('SE'); AdicionarUF('TO');
      SetStatus('Estados carregados localmente. IBGE indisponivel: ' + E.Message);
    end;
  end;
end;

function TFrmPesquisaCep.CidadeSelecionada: string;
begin
  Result := '';
  if CmbCidade.ItemIndex >= 0 then
    Result := CmbCidade.Items[CmbCidade.ItemIndex];
end;

destructor TFrmPesquisaCep.Destroy;
begin
  FCepSelecionado.Free;
  FCepController.Free;
  FLocalidadeService.Free;
  inherited;
end;

procedure TFrmPesquisaCep.CmbUFChange(Sender: TObject);
begin
  if not FCarregandoCidades then
    CarregarCidades;
end;

procedure TFrmPesquisaCep.DefinirLocalidadeInicial(const AUF, ACidade,
  ALogradouro: string);
begin
  // O cadastro de endereco chama este metodo para abrir a pesquisa ja contextualizada.
  SelecionarUF(AUF);
  SelecionarCidade(ACidade);
  EdtLogradouro.Text := ALogradouro;
end;

procedure TFrmPesquisaCep.FormCreate(Sender: TObject);
begin
  FCepController := TCepController.Create;
  FLocalidadeService := TLocalidadeService.Create;
  FCepSelecionado := nil;
  ConfigurarGrid;
  CarregarEstados;
  SetStatus('Informe UF, cidade e logradouro para pesquisar.');
end;

procedure TFrmPesquisaCep.GridResultadosDblClick(Sender: TObject);
begin
  GuardarCepSelecionado;
end;

procedure TFrmPesquisaCep.GuardarCepSelecionado;
begin
  if not LinhaSelecionadaValida then
  begin
    ShowMessage('Selecione um endereco encontrado.');
    Exit;
  end;

  FreeAndNil(FCepSelecionado);
  FCepSelecionado := TCepInfo.Create;
  FCepSelecionado.Cep := GridResultados.Cells[0, GridResultados.Row];
  FCepSelecionado.Logradouro := GridResultados.Cells[1, GridResultados.Row];
  FCepSelecionado.Bairro := GridResultados.Cells[2, GridResultados.Row];
  FCepSelecionado.Localidade := GridResultados.Cells[3, GridResultados.Row];
  FCepSelecionado.UF := GridResultados.Cells[4, GridResultados.Row];
  FCepSelecionado.IBGE := GridResultados.Cells[5, GridResultados.Row];
  ModalResult := mrOk;
end;

function TFrmPesquisaCep.LinhaSelecionadaValida: Boolean;
begin
  Result := (GridResultados.Row > 0) and
    (Trim(GridResultados.Cells[0, GridResultados.Row]) <> '');
end;

procedure TFrmPesquisaCep.PreencherResultadoNaGrid(const ACep: TCepInfo);
var
  LLinha: Integer;
begin
  if (GridResultados.RowCount = 2) and (GridResultados.Cells[0, 1] = '') then
    LLinha := 1
  else
  begin
    LLinha := GridResultados.RowCount;
    GridResultados.RowCount := GridResultados.RowCount + 1;
  end;

  GridResultados.Cells[0, LLinha] := ACep.Cep;
  GridResultados.Cells[1, LLinha] := ACep.Logradouro;
  GridResultados.Cells[2, LLinha] := ACep.Bairro;
  GridResultados.Cells[3, LLinha] := ACep.Localidade;
  GridResultados.Cells[4, LLinha] := ACep.UF;
  GridResultados.Cells[5, LLinha] := ACep.IBGE;
end;

procedure TFrmPesquisaCep.SelecionarCidade(const ACidade: string);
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

procedure TFrmPesquisaCep.SelecionarUF(const AUF: string);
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

procedure TFrmPesquisaCep.SetStatus(const AMensagem: string);
begin
  LblStatus.Caption := AMensagem;
end;

function TFrmPesquisaCep.UFSelecionada: string;
var
  LTexto: string;
begin
  // O texto pode ser "SP - Sao Paulo"; a API de CEP precisa apenas da sigla.
  Result := '';
  if CmbUF.ItemIndex < 0 then
    Exit;

  LTexto := CmbUF.Items[CmbUF.ItemIndex];
  if Length(LTexto) >= 2 then
    Result := UpperCase(Copy(LTexto, 1, 2));
end;

end.
