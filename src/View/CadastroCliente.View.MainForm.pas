unit CadastroCliente.View.MainForm;

interface

uses
  System.Classes,
  Vcl.ComCtrls,
  Vcl.Controls,
  Vcl.Forms,
  Vcl.Grids,
  Vcl.StdCtrls,
  CadastroCliente.Controller.Cliente,
  FireDAC.Comp.Client;

type
  TFrmCadastroCliente = class(TForm)
    PageControlPrincipal: TPageControl;
    TabConsulta: TTabSheet;
    TabCadastro: TTabSheet;
    LblTituloConsulta: TLabel;
    LblPesquisa: TLabel;
    EdtPesquisa: TEdit;
    BtnAtualizarConsulta: TButton;
    GridClientes: TStringGrid;
    LblDicaConsulta: TLabel;
    LblTituloCadastro: TLabel;
    LblNome: TLabel;
    EdtNome: TEdit;
    LblFantasia: TLabel;
    EdtFantasia: TEdit;
    LblCpfCnpj: TLabel;
    EdtCpfCnpj: TEdit;
    LblRgIe: TLabel;
    EdtRgIe: TEdit;
    LblTipoPessoa: TLabel;
    CmbTipoPessoa: TComboBox;
    LblNomePai: TLabel;
    EdtNomePai: TEdit;
    LblNomeMae: TLabel;
    EdtNomeMae: TEdit;
    LblNascimento: TLabel;
    EdtNascimento: TEdit;
    ChkAtivo: TCheckBox;
    LblObservacoes: TLabel;
    MemoObservacoes: TMemo;
    BtnSalvar: TButton;
    BtnTelefones: TButton;
    BtnEnderecos: TButton;
    StatusBarPrincipal: TStatusBar;
    procedure BtnAtualizarConsultaClick(Sender: TObject);
    procedure BtnEnderecosClick(Sender: TObject);
    procedure BtnSalvarClick(Sender: TObject);
    procedure BtnTelefonesClick(Sender: TObject);
    procedure CmbTipoPessoaChange(Sender: TObject);
    procedure EdtCpfCnpjChange(Sender: TObject);
    procedure EdtNascimentoChange(Sender: TObject);
    procedure EdtPesquisaChange(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure GridClientesDblClick(Sender: TObject);
    procedure SomenteNumerosKeyPress(Sender: TObject; var Key: Char);
  private
    FClienteController: TClienteController;
    FConexao: TFDConnection;

    function ClienteSelecionadoId: Integer;
    function TextoTipoPessoa(const ATipoPessoa: string): string;

    procedure AbrirManutencaoCliente;
    procedure AtualizarCamposPessoaFisica;
    procedure CarregarClientes;
    procedure ConfigurarGridClientes;
    procedure LimparFormulario;
    procedure MontarCadastro(const ACadastro: TObject);
    procedure SelecionarClienteNaGrid(const AIdCliente: Integer);
    procedure SetStatus(const AMensagem: string);
  public
    destructor Destroy; override;

    procedure DefinirConexao(const AConexao: TFDConnection);
  end;

var
  FrmCadastroCliente: TFrmCadastroCliente;

implementation

{$R *.dfm}

uses
  System.Generics.Collections,
  System.SysUtils,
  Vcl.Dialogs,
  CadastroCliente.Model.Cliente,
  CadastroCliente.Service.Log,
  CadastroCliente.View.EnderecosForm,
  CadastroCliente.View.ManutencaoClienteForm,
  CadastroCliente.View.TelefonesForm;

function DataTextoParaValor(const ATexto: string): TDateTime;
var
  LFormatSettings: TFormatSettings;
begin
  Result := 0;
  if Trim(ATexto) = '' then
    Exit;

  // A data digitada pelo usuario segue o formato brasileiro combinado.
  LFormatSettings := TFormatSettings.Create('pt-BR');
  LFormatSettings.ShortDateFormat := 'dd/mm/yyyy';
  LFormatSettings.DateSeparator := '/';

  if not TryStrToDate(Trim(ATexto), Result, LFormatSettings) then
    raise Exception.Create('Informe a data no formato dd/mm/aaaa.');
end;

function ApenasDigitos(const AValor: string): string;
var
  LChar: Char;
begin
  Result := '';
  for LChar in AValor do
    if CharInSet(LChar, ['0'..'9']) then
      Result := Result + LChar;
end;

function FormatarCpfCnpj(const AValor: string): string;
var
  LDigitos: string;
begin
  LDigitos := Copy(ApenasDigitos(AValor), 1, 14);
  Result := LDigitos;

  // CPF: 000.000.000-00. CNPJ: 00.000.000/0000-00.
  if Length(LDigitos) <= 11 then
  begin
    if Length(LDigitos) > 3 then
      Insert('.', Result, 4);
    if Length(LDigitos) > 6 then
      Insert('.', Result, 8);
    if Length(LDigitos) > 9 then
      Insert('-', Result, 12);
  end
  else
  begin
    if Length(LDigitos) > 2 then
      Insert('.', Result, 3);
    if Length(LDigitos) > 5 then
      Insert('.', Result, 7);
    if Length(LDigitos) > 8 then
      Insert('/', Result, 11);
    if Length(LDigitos) > 12 then
      Insert('-', Result, 16);
  end;
end;

function FormatarDataParcial(const AValor: string): string;
var
  LDigitos: string;
begin
  LDigitos := Copy(ApenasDigitos(AValor), 1, 8);
  Result := LDigitos;

  // Data no formato brasileiro: dd/mm/aaaa.
  if Length(LDigitos) > 2 then
    Insert('/', Result, 3);
  if Length(LDigitos) > 4 then
    Insert('/', Result, 6);
end;

{ TFrmCadastroCliente }

procedure TFrmCadastroCliente.AbrirManutencaoCliente;
var
  LForm: TFrmManutencaoCliente;
  LIdCliente: Integer;
begin
  LIdCliente := ClienteSelecionadoId;
  if LIdCliente <= 0 then
  begin
    ShowMessage('Selecione um cliente na grid para fazer a manutencao.');
    Exit;
  end;

  LForm := TFrmManutencaoCliente.Create(Self);
  try
    LForm.Configurar(FConexao, LIdCliente);
    LForm.ShowModal;
    if LForm.AlterouDados then
    begin
      CarregarClientes;
      SetStatus('Grid atualizada apos a manutencao do cliente.');
    end;
  finally
    LForm.Free;
  end;
end;

procedure TFrmCadastroCliente.AtualizarCamposPessoaFisica;
var
  LPessoaFisica: Boolean;
begin
  LPessoaFisica := CmbTipoPessoa.ItemIndex = 0;

  LblNomePai.Visible := LPessoaFisica;
  EdtNomePai.Visible := LPessoaFisica;
  LblNomeMae.Visible := LPessoaFisica;
  EdtNomeMae.Visible := LPessoaFisica;

  if not LPessoaFisica then
  begin
    EdtNomePai.Text := '';
    EdtNomeMae.Text := '';
  end;
end;

procedure TFrmCadastroCliente.BtnAtualizarConsultaClick(Sender: TObject);
begin
  CarregarClientes;
end;

procedure TFrmCadastroCliente.BtnEnderecosClick(Sender: TObject);
var
  LForm: TFrmEnderecosCliente;
  LIdCliente: Integer;
begin
  LIdCliente := ClienteSelecionadoId;
  if LIdCliente <= 0 then
  begin
    ShowMessage('Selecione um cliente na grid antes de gerenciar enderecos.');
    Exit;
  end;

  LForm := TFrmEnderecosCliente.Create(Self);
  try
    LForm.Configurar(FConexao, LIdCliente);
    LForm.ShowModal;
  finally
    LForm.Free;
  end;
end;

procedure TFrmCadastroCliente.BtnSalvarClick(Sender: TObject);
var
  LCadastro: TCadastroCliente;
  LIdClienteSalvo: Integer;
begin
  LCadastro := TCadastroCliente.Create;
  try
    try
      MontarCadastro(LCadastro);
      LIdClienteSalvo := FClienteController.Salvar(LCadastro);
      LimparFormulario;
      CarregarClientes;
      SelecionarClienteNaGrid(LIdClienteSalvo);
      PageControlPrincipal.ActivePage := TabConsulta;
      SetStatus('Cliente incluido com sucesso. Agora voce pode gerenciar telefones e enderecos.');
    except
      on E: Exception do
      begin
        TLogService.RegistrarErro(E.Message);
        ShowMessage(E.Message);
      end;
    end;
  finally
    LCadastro.Free;
  end;
end;

procedure TFrmCadastroCliente.BtnTelefonesClick(Sender: TObject);
var
  LForm: TFrmTelefonesCliente;
  LIdCliente: Integer;
begin
  LIdCliente := ClienteSelecionadoId;
  if LIdCliente <= 0 then
  begin
    ShowMessage('Selecione um cliente na grid antes de gerenciar telefones.');
    Exit;
  end;

  LForm := TFrmTelefonesCliente.Create(Self);
  try
    LForm.Configurar(FConexao, LIdCliente);
    LForm.ShowModal;
  finally
    LForm.Free;
  end;
end;

procedure TFrmCadastroCliente.CarregarClientes;
var
  LClientes: TObjectList<TCadastroCliente>;
  LCadastro: TCadastroCliente;
  LLinha: Integer;
begin
  if not Assigned(FClienteController) then
    Exit;

  ConfigurarGridClientes;
  LClientes := FClienteController.ListarClientes(EdtPesquisa.Text);
  try
    for LCadastro in LClientes do
    begin
      // A primeira linha apos o cabecalho ja existe; usamos ela antes de criar novas.
      if (GridClientes.RowCount = 2) and (GridClientes.Cells[0, 1] = '') then
        LLinha := 1
      else
      begin
        LLinha := GridClientes.RowCount;
        GridClientes.RowCount := GridClientes.RowCount + 1;
      end;
      GridClientes.Cells[0, LLinha] := LCadastro.Cliente.Id.ToString;
      GridClientes.Cells[1, LLinha] := LCadastro.Cliente.NomeRazaoSocial;
      GridClientes.Cells[2, LLinha] := LCadastro.Cliente.NomeFantasia;
      GridClientes.Cells[3, LLinha] := TextoTipoPessoa(LCadastro.Cliente.TipoPessoa);
      GridClientes.Cells[4, LLinha] := FormatarCpfCnpj(LCadastro.Cliente.CpfCnpj);
      GridClientes.Cells[5, LLinha] := LCadastro.Cliente.RgIe;
      if LCadastro.Cliente.Ativo then
        GridClientes.Cells[6, LLinha] := 'Ativo'
      else
        GridClientes.Cells[6, LLinha] := 'Inativo';
    end;

    SetStatus(Format('%d registro(s) encontrado(s).', [LClientes.Count]));
  finally
    LClientes.Free;
  end;
end;

function TFrmCadastroCliente.ClienteSelecionadoId: Integer;
begin
  Result := 0;
  if (GridClientes.Row > 0) and (Trim(GridClientes.Cells[0, GridClientes.Row]) <> '') then
    Result := StrToIntDef(GridClientes.Cells[0, GridClientes.Row], 0);
end;

procedure TFrmCadastroCliente.CmbTipoPessoaChange(Sender: TObject);
begin
  AtualizarCamposPessoaFisica;
end;

procedure TFrmCadastroCliente.ConfigurarGridClientes;
begin
  GridClientes.RowCount := 2;
  GridClientes.FixedRows := 1;
  GridClientes.Cells[0, 0] := 'Codigo';
  GridClientes.Cells[1, 0] := 'Razao social / nome';
  GridClientes.Cells[2, 0] := 'Fantasia / apelido';
  GridClientes.Cells[3, 0] := 'Tipo';
  GridClientes.Cells[4, 0] := 'CPF/CNPJ';
  GridClientes.Cells[5, 0] := 'RG/IE';
  GridClientes.Cells[6, 0] := 'Situacao';
  GridClientes.Rows[1].Clear;
end;

procedure TFrmCadastroCliente.DefinirConexao(const AConexao: TFDConnection);
begin
  FConexao := AConexao;
  FreeAndNil(FClienteController);
  FClienteController := TClienteController.Create(AConexao);
  CarregarClientes;
end;

destructor TFrmCadastroCliente.Destroy;
begin
  FClienteController.Free;
  inherited;
end;

procedure TFrmCadastroCliente.EdtPesquisaChange(Sender: TObject);
begin
  CarregarClientes;
end;

procedure TFrmCadastroCliente.EdtCpfCnpjChange(Sender: TObject);
var
  LTextoFormatado: string;
begin
  LTextoFormatado := FormatarCpfCnpj(EdtCpfCnpj.Text);
  if EdtCpfCnpj.Text <> LTextoFormatado then
  begin
    EdtCpfCnpj.Text := LTextoFormatado;
    EdtCpfCnpj.SelStart := Length(EdtCpfCnpj.Text);
  end;
end;

procedure TFrmCadastroCliente.EdtNascimentoChange(Sender: TObject);
var
  LTextoFormatado: string;
begin
  LTextoFormatado := FormatarDataParcial(EdtNascimento.Text);
  if EdtNascimento.Text <> LTextoFormatado then
  begin
    EdtNascimento.Text := LTextoFormatado;
    EdtNascimento.SelStart := Length(EdtNascimento.Text);
  end;
end;

procedure TFrmCadastroCliente.FormCreate(Sender: TObject);
begin
  PageControlPrincipal.ActivePage := TabConsulta;
  CmbTipoPessoa.ItemIndex := 0;
  ConfigurarGridClientes;
  AtualizarCamposPessoaFisica;
  SetStatus('Pronto.');
end;

procedure TFrmCadastroCliente.GridClientesDblClick(Sender: TObject);
begin
  AbrirManutencaoCliente;
end;

procedure TFrmCadastroCliente.LimparFormulario;
begin
  EdtNome.Text := '';
  EdtFantasia.Text := '';
  EdtCpfCnpj.Text := '';
  EdtRgIe.Text := '';
  CmbTipoPessoa.ItemIndex := 0;
  EdtNomePai.Text := '';
  EdtNomeMae.Text := '';
  EdtNascimento.Text := '';
  ChkAtivo.Checked := True;
  MemoObservacoes.Text := '';
  AtualizarCamposPessoaFisica;
end;

procedure TFrmCadastroCliente.MontarCadastro(const ACadastro: TObject);
var
  LCadastro: TCadastroCliente;
begin
  LCadastro := TCadastroCliente(ACadastro);
  LCadastro.Cliente.Id := 0;
  if CmbTipoPessoa.ItemIndex = 0 then
    LCadastro.Cliente.TipoPessoa := 'F'
  else
    LCadastro.Cliente.TipoPessoa := 'J';

  LCadastro.Cliente.NomeRazaoSocial := EdtNome.Text;
  LCadastro.Cliente.NomeFantasia := EdtFantasia.Text;
  LCadastro.Cliente.CpfCnpj := EdtCpfCnpj.Text;
  LCadastro.Cliente.RgIe := EdtRgIe.Text;
  LCadastro.Cliente.NomePai := EdtNomePai.Text;
  LCadastro.Cliente.NomeMae := EdtNomeMae.Text;
  LCadastro.Cliente.DataNascimento := DataTextoParaValor(EdtNascimento.Text);
  LCadastro.Cliente.Observacoes := MemoObservacoes.Text;
  LCadastro.Cliente.Ativo := ChkAtivo.Checked;
end;

procedure TFrmCadastroCliente.SelecionarClienteNaGrid(const AIdCliente: Integer);
var
  I: Integer;
begin
  for I := 1 to GridClientes.RowCount - 1 do
    if StrToIntDef(GridClientes.Cells[0, I], 0) = AIdCliente then
    begin
      GridClientes.Row := I;
      Exit;
    end;
end;

procedure TFrmCadastroCliente.SetStatus(const AMensagem: string);
begin
  StatusBarPrincipal.SimpleText := AMensagem;
end;

procedure TFrmCadastroCliente.SomenteNumerosKeyPress(Sender: TObject;
  var Key: Char);
begin
  // Permite numeros e teclas de controle, como Backspace.
  if not CharInSet(Key, ['0'..'9', #8]) then
    Key := #0;
end;

function TFrmCadastroCliente.TextoTipoPessoa(const ATipoPessoa: string): string;
begin
  if ATipoPessoa = 'J' then
    Result := 'Juridica'
  else
    Result := 'Fisica';
end;

end.
