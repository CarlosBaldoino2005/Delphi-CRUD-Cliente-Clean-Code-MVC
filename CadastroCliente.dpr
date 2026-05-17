program CadastroCliente;

uses
  System.SysUtils,
  FireDAC.Comp.UI,
  FireDAC.DApt,
  FireDAC.VCLUI.Wait,
  FireDAC.Stan.Async,
  Vcl.Forms,
  CadastroCliente.Service.Configuracao in 'src\Database\CadastroCliente.Service.Configuracao.pas',
  CadastroCliente.Service.Log in 'src\Tool\CadastroCliente.Service.Log.pas',
  CadastroCliente.Service.Conexao in 'src\Database\CadastroCliente.Service.Conexao.pas',
  CadastroCliente.Service.AtualizacaoBanco in 'src\Database\CadastroCliente.Service.AtualizacaoBanco.pas',
  CadastroCliente.Service.CepApi in 'src\Service\CadastroCliente.Service.CepApi.pas',
  CadastroCliente.Service.Localidade in 'src\Service\CadastroCliente.Service.Localidade.pas',
  CadastroCliente.Model.Configuracao in 'src\Model\CadastroCliente.Model.Configuracao.pas',
  CadastroCliente.Model.Cliente in 'src\Model\CadastroCliente.Model.Cliente.pas',
  CadastroCliente.Model.Cep in 'src\Model\CadastroCliente.Model.Cep.pas',
  CadastroCliente.Controller.Cep in 'src\Controller\CadastroCliente.Controller.Cep.pas',
  CadastroCliente.Controller.Cliente in 'src\Controller\CadastroCliente.Controller.Cliente.pas',
  CadastroCliente.View.MainForm in 'src\View\CadastroCliente.View.MainForm.pas' {FrmCadastroCliente},
  CadastroCliente.View.TelefonesForm in 'src\View\CadastroCliente.View.TelefonesForm.pas',
  CadastroCliente.View.EnderecosForm in 'src\View\CadastroCliente.View.EnderecosForm.pas',
  CadastroCliente.View.ManutencaoClienteForm in 'src\View\CadastroCliente.View.ManutencaoClienteForm.pas',
  CadastroCliente.View.PesquisaCepForm in 'src\View\CadastroCliente.View.PesquisaCepForm.pas';

var
  LConfiguracaoService: TConfiguracaoService;
  LConexaoService: TConexaoService;
  LAtualizacaoBancoService: TAtualizacaoBancoService;

begin
  LConfiguracaoService := nil;
  LConexaoService := nil;
  LAtualizacaoBancoService := nil;

  try
    try
      Application.Initialize;
      Application.MainFormOnTaskbar := True;

      TLogService.Inicializar;
      TLogService.RegistrarInicioSistema;

      LConfiguracaoService := TConfiguracaoService.Create;
      LConexaoService := TConexaoService.Create(LConfiguracaoService.Configuracao);
      LConexaoService.Conectar;

      LAtualizacaoBancoService := TAtualizacaoBancoService.Create(
        LConexaoService.Conexao,
        LConexaoService.BancoNovo);
      LAtualizacaoBancoService.ExecutarAtualizacoes;
      TLogService.HabilitarGravacaoBanco;

      TLogService.Registrar('TELA', 'Criando tela principal.');
      // Na VCL, CreateForm registra a janela como MainForm; sem isso o Application.Run encerra.
      Application.CreateForm(TFrmCadastroCliente, FrmCadastroCliente);
      if not Assigned(FrmCadastroCliente) then
        raise Exception.Create('Nao foi possivel criar a tela principal.');

      TLogService.Registrar('TELA', 'Definindo conexao da tela principal.');
      FrmCadastroCliente.DefinirConexao(LConexaoService.Conexao);
      TLogService.Registrar('TELA', 'Abrindo tela principal.');
      FrmCadastroCliente.WindowState := wsMaximized;
      FrmCadastroCliente.Show;
      Application.Run;
    except
      on E: Exception do
      begin
        TLogService.RegistrarErro('Erro durante a execucao do sistema: ' + E.Message);
        raise;
      end;
    end;
  finally
    TLogService.RegistrarFimSistema;
    LAtualizacaoBancoService.Free;
    LConexaoService.Free;
    LConfiguracaoService.Free;
  end;
end.
