unit CadastroCliente.View.TelefonesForm;

interface

uses
  System.Classes,
  Vcl.Controls,
  Vcl.Forms,
  Vcl.Grids,
  Vcl.StdCtrls,
  FireDAC.Comp.Client;

type
  TFrmTelefonesCliente = class(TForm)
    LblTitulo: TLabel;
    LblTipo: TLabel;
    CmbTipo: TComboBox;
    LblNumero: TLabel;
    EdtNumero: TEdit;
    LblObservacao: TLabel;
    EdtObservacao: TEdit;
    ChkPrincipal: TCheckBox;
    BtnNovo: TButton;
    BtnSalvar: TButton;
    BtnExcluir: TButton;
    GridTelefones: TStringGrid;
    LblStatus: TLabel;
    procedure BtnExcluirClick(Sender: TObject);
    procedure BtnNovoClick(Sender: TObject);
    procedure BtnSalvarClick(Sender: TObject);
    procedure EdtNumeroChange(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure GridTelefonesSelectCell(Sender: TObject; ACol, ARow: Integer;
      var CanSelect: Boolean);
    procedure SomenteNumerosKeyPress(Sender: TObject; var Key: Char);
  private
    FConexao: TFDConnection;
    FClienteId: Integer;
    FTelefoneId: Integer;

    function ApenasDigitos(const AValor: string): string;
    function FormatarTelefone(const AValor: string): string;
    function TelefoneSelecionadoId: Integer;
    procedure CarregarTelefones;
    procedure ConfigurarGrid;
    procedure LimparCampos;
    procedure SalvarTelefone;
  public
    procedure Configurar(const AConexao: TFDConnection; const AClienteId: Integer);
  end;

implementation

{$R *.dfm}

uses
  System.SysUtils,
  Vcl.Dialogs;

{ TFrmTelefonesCliente }

function TFrmTelefonesCliente.ApenasDigitos(const AValor: string): string;
var
  LChar: Char;
begin
  Result := '';
  for LChar in AValor do
    if CharInSet(LChar, ['0'..'9']) then
      Result := Result + LChar;
end;

function TFrmTelefonesCliente.FormatarTelefone(const AValor: string): string;
var
  LDigitos: string;
begin
  LDigitos := Copy(ApenasDigitos(AValor), 1, 11);
  Result := LDigitos;

  // Formato com DDD: (99) 9999-9999 ou (99) 99999-9999.
  if Length(LDigitos) > 0 then
    Result := '(' + Copy(LDigitos, 1, 2);

  if Length(LDigitos) >= 2 then
    Result := Result + ') ';

  if Length(LDigitos) > 2 then
  begin
    if Length(LDigitos) <= 10 then
    begin
      Result := Result + Copy(LDigitos, 3, 4);
      if Length(LDigitos) > 6 then
        Result := Result + '-' + Copy(LDigitos, 7, 4);
    end
    else
    begin
      Result := Result + Copy(LDigitos, 3, 5);
      if Length(LDigitos) > 7 then
        Result := Result + '-' + Copy(LDigitos, 8, 4);
    end;
  end;
end;

procedure TFrmTelefonesCliente.BtnExcluirClick(Sender: TObject);
begin
  try
    FTelefoneId := TelefoneSelecionadoId;
    if FTelefoneId <= 0 then
      raise Exception.Create('Selecione um telefone para excluir.');

    FConexao.ExecSQL('delete from TELEFONES_CLIENTE where ID = :ID', [FTelefoneId]);
    LimparCampos;
    CarregarTelefones;
  except
    on E: Exception do
      ShowMessage(E.Message);
  end;
end;

procedure TFrmTelefonesCliente.BtnNovoClick(Sender: TObject);
begin
  LimparCampos;
end;

procedure TFrmTelefonesCliente.BtnSalvarClick(Sender: TObject);
begin
  try
    SalvarTelefone;
    CarregarTelefones;
  except
    on E: Exception do
      ShowMessage(E.Message);
  end;
end;

procedure TFrmTelefonesCliente.CarregarTelefones;
var
  LQuery: TFDQuery;
  LLinha: Integer;
begin
  ConfigurarGrid;
  LQuery := TFDQuery.Create(nil);
  try
    LQuery.Connection := FConexao;
    LQuery.SQL.Text :=
      'select ID, TIPO_TELEFONE, NUMERO, PRINCIPAL, OBSERVACAO ' +
      'from TELEFONES_CLIENTE where ID_CLIENTE = :ID_CLIENTE order by PRINCIPAL desc, TIPO_TELEFONE, NUMERO';
    LQuery.ParamByName('ID_CLIENTE').AsInteger := FClienteId;
    LQuery.Open;

    while not LQuery.Eof do
    begin
      // A primeira linha apos o cabecalho ja existe; usamos ela antes de criar novas.
      if (GridTelefones.RowCount = 2) and (GridTelefones.Cells[0, 1] = '') then
        LLinha := 1
      else
      begin
        LLinha := GridTelefones.RowCount;
        GridTelefones.RowCount := GridTelefones.RowCount + 1;
      end;
      GridTelefones.Cells[0, LLinha] := LQuery.FieldByName('ID').AsString;
      GridTelefones.Cells[1, LLinha] := LQuery.FieldByName('TIPO_TELEFONE').AsString;
      GridTelefones.Cells[2, LLinha] := FormatarTelefone(LQuery.FieldByName('NUMERO').AsString);
      if LQuery.FieldByName('PRINCIPAL').AsInteger = 1 then
        GridTelefones.Cells[3, LLinha] := 'Sim'
      else
        GridTelefones.Cells[3, LLinha] := 'Nao';
      GridTelefones.Cells[4, LLinha] := LQuery.FieldByName('OBSERVACAO').AsString;
      LQuery.Next;
    end;
  finally
    LQuery.Free;
  end;

  LblStatus.Caption := 'Selecione uma linha para alterar ou excluir.';
end;

procedure TFrmTelefonesCliente.Configurar(const AConexao: TFDConnection;
  const AClienteId: Integer);
begin
  FConexao := AConexao;
  FClienteId := AClienteId;
  CarregarTelefones;
end;

procedure TFrmTelefonesCliente.EdtNumeroChange(Sender: TObject);
var
  LTextoFormatado: string;
begin
  LTextoFormatado := FormatarTelefone(EdtNumero.Text);
  if EdtNumero.Text <> LTextoFormatado then
  begin
    EdtNumero.Text := LTextoFormatado;
    EdtNumero.SelStart := Length(EdtNumero.Text);
  end;
end;

procedure TFrmTelefonesCliente.ConfigurarGrid;
begin
  GridTelefones.RowCount := 2;
  GridTelefones.FixedRows := 1;
  GridTelefones.Cells[0, 0] := 'Codigo';
  GridTelefones.Cells[1, 0] := 'Tipo';
  GridTelefones.Cells[2, 0] := 'Numero';
  GridTelefones.Cells[3, 0] := 'Principal';
  GridTelefones.Cells[4, 0] := 'Observacao';
  GridTelefones.Rows[1].Clear;
end;

procedure TFrmTelefonesCliente.FormCreate(Sender: TObject);
begin
  FTelefoneId := 0;
  FClienteId := 0;
  CmbTipo.ItemIndex := 0;
  ConfigurarGrid;
end;

procedure TFrmTelefonesCliente.GridTelefonesSelectCell(Sender: TObject; ACol,
  ARow: Integer; var CanSelect: Boolean);
var
  LQuery: TFDQuery;
begin
  CanSelect := True;
  if ARow <= 0 then
    Exit;

  FTelefoneId := StrToIntDef(GridTelefones.Cells[0, ARow], 0);
  if FTelefoneId <= 0 then
    Exit;

  LQuery := TFDQuery.Create(nil);
  try
    LQuery.Connection := FConexao;
    LQuery.SQL.Text := 'select * from TELEFONES_CLIENTE where ID = :ID';
    LQuery.ParamByName('ID').AsInteger := FTelefoneId;
    LQuery.Open;

    if not LQuery.IsEmpty then
    begin
      CmbTipo.ItemIndex := CmbTipo.Items.IndexOf(LQuery.FieldByName('TIPO_TELEFONE').AsString);
      if CmbTipo.ItemIndex < 0 then
        CmbTipo.ItemIndex := 0;
      EdtNumero.Text := FormatarTelefone(LQuery.FieldByName('NUMERO').AsString);
      EdtObservacao.Text := LQuery.FieldByName('OBSERVACAO').AsString;
      ChkPrincipal.Checked := LQuery.FieldByName('PRINCIPAL').AsInteger = 1;
    end;
  finally
    LQuery.Free;
  end;
end;

procedure TFrmTelefonesCliente.LimparCampos;
begin
  FTelefoneId := 0;
  CmbTipo.ItemIndex := 0;
  EdtNumero.Text := '';
  EdtObservacao.Text := '';
  ChkPrincipal.Checked := False;
end;

procedure TFrmTelefonesCliente.SalvarTelefone;
var
  LNumero: string;
  LPrincipal: Integer;
begin
  LNumero := ApenasDigitos(EdtNumero.Text);
  if Length(LNumero) < 10 then
    raise Exception.Create('Informe o telefone com DDD. Exemplo: (51) 99999-9999.');

  LPrincipal := Ord(ChkPrincipal.Checked);
  FConexao.StartTransaction;
  try
    if LPrincipal = 1 then
      FConexao.ExecSQL('update TELEFONES_CLIENTE set PRINCIPAL = 0 where ID_CLIENTE = :ID_CLIENTE', [FClienteId]);

    if FTelefoneId = 0 then
      FConexao.ExecSQL(
        'insert into TELEFONES_CLIENTE (ID_CLIENTE, TIPO_TELEFONE, NUMERO, PRINCIPAL, OBSERVACAO) ' +
        'values (:ID_CLIENTE, :TIPO_TELEFONE, :NUMERO, :PRINCIPAL, :OBSERVACAO)',
        [FClienteId, CmbTipo.Items[CmbTipo.ItemIndex], LNumero, LPrincipal, Trim(EdtObservacao.Text)])
    else
      FConexao.ExecSQL(
        'update TELEFONES_CLIENTE set TIPO_TELEFONE = :TIPO_TELEFONE, NUMERO = :NUMERO, ' +
        'PRINCIPAL = :PRINCIPAL, OBSERVACAO = :OBSERVACAO where ID = :ID',
        [CmbTipo.Items[CmbTipo.ItemIndex], LNumero, LPrincipal, Trim(EdtObservacao.Text), FTelefoneId]);

    FConexao.Commit;
    LimparCampos;
  except
    FConexao.Rollback;
    raise;
  end;
end;

function TFrmTelefonesCliente.TelefoneSelecionadoId: Integer;
begin
  Result := 0;
  if (GridTelefones.Row > 0) and (Trim(GridTelefones.Cells[0, GridTelefones.Row]) <> '') then
    Result := StrToIntDef(GridTelefones.Cells[0, GridTelefones.Row], 0);
end;

procedure TFrmTelefonesCliente.SomenteNumerosKeyPress(Sender: TObject;
  var Key: Char);
begin
  // Permite numeros e teclas de controle, como Backspace.
  if not CharInSet(Key, ['0'..'9', #8]) then
    Key := #0;
end;

end.
