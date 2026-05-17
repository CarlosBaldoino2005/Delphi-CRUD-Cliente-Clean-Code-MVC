unit CadastroCliente.Service.Log;

interface

uses
  System.Classes,
  FireDAC.Comp.Client;

type
  // Centraliza os registros de erro, inicio e fim do sistema.
  TLogService = class
  private
    class var FConexao: TFDConnection;
    class var FCaminhoLog: string;
    class var FLogsPendentesBanco: TStringList;
    class var FBancoLiberadoParaLog: Boolean;

    class function BuscarIpLocal: string; static;
    class function NomeComputador: string; static;
    class function TabelaLogExiste: Boolean; static;
    class function UsuarioWindows: string; static;
    class procedure GravarArquivo(const ATipo, AMensagem: string); static;
    class function GravarBanco(const ATipo, AMensagem: string): Boolean; static;
  public
    class procedure Inicializar; static;
    class procedure DefinirConexaoBanco(const AConexao: TFDConnection); static;
    class procedure HabilitarGravacaoBanco; static;
    class procedure Registrar(const ATipo, AMensagem: string); static;
    class procedure RegistrarErro(const AMensagem: string); static;
    class procedure RegistrarInicioSistema; static;
    class procedure RegistrarFimSistema; static;
    class procedure SincronizarPendentesBanco; static;
  end;

implementation

uses
  System.IOUtils,
  System.SysUtils,
  FireDAC.DApt,
  Winapi.Windows;

{ TLogService }

class function TLogService.BuscarIpLocal: string;
begin
  // Evitamos consulta de DNS/local network na inicializacao para nao gerar debug output do Windows.
  Result := 'IP nao consultado';
end;

class procedure TLogService.DefinirConexaoBanco(const AConexao: TFDConnection);
begin
  // A conexao e opcional porque o log de inicializacao acontece antes do banco.
  FConexao := AConexao;
end;

class procedure TLogService.GravarArquivo(const ATipo, AMensagem: string);
var
  LTexto: string;
begin
  LTexto := FormatDateTime('dd/mm/yyyy hh:nn:ss', Now) + ' | ' +
    ATipo + ' | Usuario=' + UsuarioWindows + ' | Maquina=' + NomeComputador +
    ' | IP=' + BuscarIpLocal + ' | ' + AMensagem + sLineBreak;

  TFile.AppendAllText(FCaminhoLog, LTexto, TEncoding.UTF8);
end;

class function TLogService.GravarBanco(const ATipo, AMensagem: string): Boolean;
begin
  Result := False;

  if not Assigned(FConexao) or not FConexao.Connected then
    Exit;

  if not FBancoLiberadoParaLog then
    Exit;

  // Na primeira execucao o sistema conecta antes de criar LOG_SISTEMA.
  // Por isso conferimos a existencia da tabela antes de tentar gravar no banco.
  if not TabelaLogExiste then
    Exit;

  try
    FConexao.ExecSQL(
      'insert into LOG_SISTEMA (TIPO_EVENTO, MENSAGEM, USUARIO_WINDOWS, NOME_MAQUINA, IP_MAQUINA) ' +
      'values (:TIPO_EVENTO, :MENSAGEM, :USUARIO_WINDOWS, :NOME_MAQUINA, :IP_MAQUINA)',
      [ATipo, AMensagem, UsuarioWindows, NomeComputador, BuscarIpLocal]);
    Result := True;
  except
    // O log em arquivo continua sendo a fonte segura quando o banco ainda nao esta pronto.
  end;
end;

class procedure TLogService.Inicializar;
begin
  // O arquivo fica diretamente na pasta do executavel, como log-16-05-2026.log.
  FCaminhoLog := TPath.Combine(ExtractFilePath(ParamStr(0)),
    'log-' + FormatDateTime('dd-mm-yyyy', Date) + '.log');

  if not Assigned(FLogsPendentesBanco) then
    FLogsPendentesBanco := TStringList.Create;
end;

class procedure TLogService.HabilitarGravacaoBanco;
begin
  // Somente depois dos scripts terminarem a aplicacao pode gravar na tabela LOG_SISTEMA.
  FBancoLiberadoParaLog := True;
  SincronizarPendentesBanco;
end;

class function TLogService.NomeComputador: string;
var
  LBuffer: array[0..MAX_COMPUTERNAME_LENGTH] of Char;
  LTamanho: DWORD;
begin
  LTamanho := Length(LBuffer);
  if GetComputerName(LBuffer, LTamanho) then
    Result := LBuffer
  else
    Result := 'Maquina nao identificada';
end;

class procedure TLogService.Registrar(const ATipo, AMensagem: string);
begin
  if FCaminhoLog = '' then
    Inicializar;

  GravarArquivo(ATipo, AMensagem);

  if FBancoLiberadoParaLog then
    SincronizarPendentesBanco;

  // Se ainda nao der para gravar no banco, guarda para tentar novamente depois.
  if not GravarBanco(ATipo, AMensagem) and Assigned(FLogsPendentesBanco) then
    FLogsPendentesBanco.Add(ATipo + #9 + AMensagem);
end;

class procedure TLogService.RegistrarErro(const AMensagem: string);
begin
  Registrar('ERRO', AMensagem);
end;

class procedure TLogService.RegistrarFimSistema;
begin
  Registrar('FINALIZACAO', 'Sistema finalizado.');
end;

class procedure TLogService.RegistrarInicioSistema;
begin
  Registrar('INICIALIZACAO', 'Sistema iniciado.');
end;

class procedure TLogService.SincronizarPendentesBanco;
var
  I: Integer;
  LTipo: string;
  LMensagem: string;
  LSeparador: Integer;
begin
  if not Assigned(FLogsPendentesBanco) or (FLogsPendentesBanco.Count = 0) then
    Exit;

  if not FBancoLiberadoParaLog then
    Exit;

  if not Assigned(FConexao) or not FConexao.Connected or not TabelaLogExiste then
    Exit;

  I := 0;
  while I < FLogsPendentesBanco.Count do
  begin
    LSeparador := Pos(#9, FLogsPendentesBanco[I]);
    if LSeparador > 0 then
    begin
      LTipo := Copy(FLogsPendentesBanco[I], 1, LSeparador - 1);
      LMensagem := Copy(FLogsPendentesBanco[I], LSeparador + 1, MaxInt);

      if GravarBanco(LTipo, LMensagem) then
        FLogsPendentesBanco.Delete(I)
      else
        Inc(I);
    end
    else
      FLogsPendentesBanco.Delete(I);
  end;
end;

class function TLogService.TabelaLogExiste: Boolean;
begin
  Result := False;

  if not Assigned(FConexao) or not FConexao.Connected then
    Exit;

  try
    Result := FConexao.ExecSQLScalar(
      'select count(*) as TOTAL ' +
      'from RDB$RELATIONS ' +
      'where trim(RDB$RELATION_NAME) = :NOME_TABELA',
      ['LOG_SISTEMA']) > 0;
  except
    Result := False;
  end;
end;

class function TLogService.UsuarioWindows: string;
begin
  Result := GetEnvironmentVariable('USERNAME');
  if Trim(Result) = '' then
    Result := 'Usuario nao identificado';
end;

end.
