unit CadastroCliente.View.ManutencaoClienteForm;

interface

uses
  System.Classes,
  Vcl.Controls,
  Vcl.Forms,
  Vcl.StdCtrls,
  CadastroCliente.Controller.Cliente,
  CadastroCliente.Model.Cliente,
  FireDAC.Comp.Client;

type
  TFrmManutencaoCliente = class(TForm)
    LblTitulo: TLabel;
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
    LblEmail: TLabel;
    EdtEmail: TEdit;
    ChkAtivo: TCheckBox;
    LblObservacoes: TLabel;
    MemoObservacoes: TMemo;
    BtnSalvar: TButton;
    BtnExcluir: TButton;
    LblStatus: TLabel;
    procedure BtnExcluirClick(Sender: TObject);
    procedure BtnSalvarClick(Sender: TObject);
    procedure CmbTipoPessoaChange(Sender: TObject);
    procedure EdtCpfCnpjChange(Sender: TObject);
    procedure EdtNascimentoChange(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure SomenteNumerosKeyPress(Sender: TObject; var Key: Char);
  private
    FAlterouDados: Boolean;
    FClienteController: TClienteController;
    FConexao: TFDConnection;
    FIdCliente: Integer;

    procedure AtualizarCamposPessoaFisica;
    procedure CarregarCliente;
    procedure MontarCadastro(const ACadastro: TCadastroCliente);
    procedure PreencherFormulario(const ACadastro: TCadastroCliente);
    procedure SetStatus(const AMensagem: string);
  public
    destructor Destroy; override;

    procedure Configurar(const AConexao: TFDConnection; const AIdCliente: Integer);

    property AlterouDados: Boolean read FAlterouDados;
  end;

implementation

{$R *.dfm}

uses
  System.SysUtils,
  Vcl.Dialogs,
  CadastroCliente.Service.Log;

function DataTextoParaValor(const ATexto: string): TDateTime;
var
  LFormatSettings: TFormatSettings;
begin
  Result := 0;
  if Trim(ATexto) = '' then
    Exit;

  // A tela aceita somente o formato brasileiro para evitar ambiguidade.
  LFormatSettings := TFormatSettings.Create('pt-BR');
  LFormatSettings.ShortDateFormat := 'dd/mm/yyyy';
  LFormatSettings.DateSeparator := '/';

  if not TryStrToDate(Trim(ATexto), Result, LFormatSettings) then
    raise Exception.Create('Informe a data no formato dd/mm/aaaa.');
end;

function DataValorParaTexto(const AData: TDateTime): string;
begin
  if AData > 0 then
    Result := FormatDateTime('dd/mm/yyyy', AData)
  else
    Result := '';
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

{ TFrmManutencaoCliente }

procedure TFrmManutencaoCliente.AtualizarCamposPessoaFisica;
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

procedure TFrmManutencaoCliente.BtnExcluirClick(Sender: TObject);
begin
  try
    if FIdCliente <= 0 then
      raise Exception.Create('Cliente invalido para exclusao.');

    FClienteController.Excluir(FIdCliente);
    FAlterouDados := True;
    SetStatus('Cliente excluido com sucesso.');
    Close;
  except
    on E: Exception do
    begin
      TLogService.RegistrarErro(E.Message);
      ShowMessage(E.Message);
    end;
  end;
end;

procedure TFrmManutencaoCliente.BtnSalvarClick(Sender: TObject);
var
  LCadastro: TCadastroCliente;
begin
  LCadastro := TCadastroCliente.Create;
  try
    try
      MontarCadastro(LCadastro);
      FClienteController.Salvar(LCadastro);
      FAlterouDados := True;
      SetStatus('Cliente alterado com sucesso.');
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

procedure TFrmManutencaoCliente.CarregarCliente;
var
  LCadastro: TCadastroCliente;
begin
  LCadastro := FClienteController.CarregarCliente(FIdCliente);
  try
    PreencherFormulario(LCadastro);
  finally
    LCadastro.Free;
  end;
end;

procedure TFrmManutencaoCliente.CmbTipoPessoaChange(Sender: TObject);
begin
  AtualizarCamposPessoaFisica;
end;

procedure TFrmManutencaoCliente.EdtCpfCnpjChange(Sender: TObject);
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

procedure TFrmManutencaoCliente.EdtNascimentoChange(Sender: TObject);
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

procedure TFrmManutencaoCliente.Configurar(const AConexao: TFDConnection;
  const AIdCliente: Integer);
begin
  FConexao := AConexao;
  FIdCliente := AIdCliente;
  FreeAndNil(FClienteController);
  FClienteController := TClienteController.Create(FConexao);
  CarregarCliente;
end;

destructor TFrmManutencaoCliente.Destroy;
begin
  FClienteController.Free;
  inherited;
end;

procedure TFrmManutencaoCliente.FormCreate(Sender: TObject);
begin
  FAlterouDados := False;
  FIdCliente := 0;
  CmbTipoPessoa.ItemIndex := 0;
  AtualizarCamposPessoaFisica;
  SetStatus('Aguardando cliente.');
end;

procedure TFrmManutencaoCliente.MontarCadastro(const ACadastro: TCadastroCliente);
begin
  ACadastro.Cliente.Id := FIdCliente;
  if CmbTipoPessoa.ItemIndex = 0 then
    ACadastro.Cliente.TipoPessoa := 'F'
  else
    ACadastro.Cliente.TipoPessoa := 'J';

  ACadastro.Cliente.NomeRazaoSocial := EdtNome.Text;
  ACadastro.Cliente.NomeFantasia := EdtFantasia.Text;
  ACadastro.Cliente.CpfCnpj := EdtCpfCnpj.Text;
  ACadastro.Cliente.RgIe := EdtRgIe.Text;
  ACadastro.Cliente.NomePai := EdtNomePai.Text;
  ACadastro.Cliente.NomeMae := EdtNomeMae.Text;
  ACadastro.Cliente.DataNascimento := DataTextoParaValor(EdtNascimento.Text);
  ACadastro.Cliente.Email := EdtEmail.Text;
  ACadastro.Cliente.Observacoes := MemoObservacoes.Text;
  ACadastro.Cliente.Ativo := ChkAtivo.Checked;
end;

procedure TFrmManutencaoCliente.PreencherFormulario(
  const ACadastro: TCadastroCliente);
begin
  if ACadastro.Cliente.TipoPessoa = 'J' then
    CmbTipoPessoa.ItemIndex := 1
  else
    CmbTipoPessoa.ItemIndex := 0;

  EdtNome.Text := ACadastro.Cliente.NomeRazaoSocial;
  EdtFantasia.Text := ACadastro.Cliente.NomeFantasia;
  EdtCpfCnpj.Text := ACadastro.Cliente.CpfCnpj;
  EdtRgIe.Text := ACadastro.Cliente.RgIe;
  EdtNomePai.Text := ACadastro.Cliente.NomePai;
  EdtNomeMae.Text := ACadastro.Cliente.NomeMae;
  EdtNascimento.Text := DataValorParaTexto(ACadastro.Cliente.DataNascimento);
  EdtEmail.Text := ACadastro.Cliente.Email;
  ChkAtivo.Checked := ACadastro.Cliente.Ativo;
  MemoObservacoes.Text := ACadastro.Cliente.Observacoes;
  AtualizarCamposPessoaFisica;
  SetStatus('Cliente carregado para manutencao.');
end;

procedure TFrmManutencaoCliente.SetStatus(const AMensagem: string);
begin
  LblStatus.Caption := AMensagem;
end;

procedure TFrmManutencaoCliente.SomenteNumerosKeyPress(Sender: TObject;
  var Key: Char);
begin
  // Permite numeros e teclas de controle, como Backspace.
  if not CharInSet(Key, ['0'..'9', #8]) then
    Key := #0;
end;

end.
