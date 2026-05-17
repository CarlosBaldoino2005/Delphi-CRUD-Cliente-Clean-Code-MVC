# Cadastro de Clientes

Sistema Delphi VCL para cadastro completo de clientes usando Firebird, FireDAC, configuracao por INI, scripts versionados de banco e consulta de endereco por CEP.

## Funcionalidades

- Cadastro de cliente pessoa fisica ou juridica.
- Validacao de CPF, CNPJ, RG, inscricao estadual, e-mail, CEP, UF e campos obrigatorios.
- Filiacao do cliente com nome do pai e nome da mae para pessoa fisica.
- Tela principal aberta maximizada.
- Tela principal VCL com abas de consulta e cadastro.
- Cadastro com campos em linha, seguindo a ordem razao social, fantasia/apelido, CPF/CNPJ e RG/IE.
- Manutencao de clientes por duplo clique na grid, permitindo alterar ou excluir o cadastro.
- Enderecos em tela separada, permitindo varios registros por cliente.
- Cadastro de endereco com CEP mascarado no padrao `00000-000`.
- Estado e cidade em combos dependentes: ao selecionar a UF, aparecem somente as cidades daquele estado.
- Telefones em tela separada, permitindo celular, residencial e comercial.
- Apenas um telefone e um endereco podem ficar marcados como principal por cliente.
- Grades/listagens com linhas alternadas e selecao destacada.
- Pesquisa de endereco por CEP usando APIs publicas.
- Busca de sugestoes de CEP por UF, cidade e logradouro, tambem usando combos de estado/cidade.
- Banco Firebird criado/conectado automaticamente a partir do arquivo INI.
- Scripts SQL executados antes da tela abrir, com controle em `VERSAO_BANCO`.
- Log em arquivo de inicializacao, finalizacao e erros.
- Log no banco pela tabela `LOG_SISTEMA` quando a conexao estiver disponivel.

## Como abrir

1. Abra `CadastroCliente.dproj` no RAD Studio/Delphi.
2. Confirme que o Firebird esta instalado e rodando.
3. Compile para Windows.
4. Execute o sistema.

Na primeira execucao, o sistema cria `CadastroCliente.ini` ao lado do executavel com a configuracao padrao:

```ini
[Banco]
Servidor=localhost
Porta=3050
CaminhoBanco=<pasta_do_exe>\dados\CADASTRO_CLIENTE.FDB
Usuario=SYSDBA
Senha=masterkey
Charset=UTF8
```

## Banco de dados

Os scripts ficam em `scripts`. O primeiro script, `001_criar_estrutura.sql`, cria:

- `CLIENTES`: dados principais do cliente.
- `ENDERECOS_CLIENTE`: endereco vinculado ao cliente.
- `TELEFONES_CLIENTE`: telefones vinculados ao cliente.
- `LOG_SISTEMA`: eventos e erros do sistema.
- `VERSAO_BANCO`: criada pelo proprio atualizador para controlar scripts executados.

Todas as tabelas possuem chave primaria por `ID`. As tabelas filhas usam relacionamento com `CLIENTES`:

- `ENDERECOS_CLIENTE.ID_CLIENTE` referencia `CLIENTES.ID`.
- `TELEFONES_CLIENTE.ID_CLIENTE` referencia `CLIENTES.ID`.

`LOG_SISTEMA` e `VERSAO_BANCO` nao possuem relacionamento porque registram eventos gerais e controle tecnico do banco.

Sempre que precisar alterar o banco, crie um novo arquivo SQL com numeracao sequencial, por exemplo:

```text
002_adicionar_campo_exemplo.sql
```

O sistema executa apenas scripts ainda nao registrados em `VERSAO_BANCO`.

O script `002_adicionar_filiacao_cliente.sql` adiciona os campos `NOME_PAI` e `NOME_MAE`
na tabela `CLIENTES` para armazenar filiacao de pessoa fisica.

## Logs

Os logs em arquivo sao gravados na pasta `logs` ao lado do executavel. Cada linha registra:

- data e hora;
- tipo do evento;
- usuario do Windows;
- nome da maquina;
- IP local;
- mensagem do evento ou erro.

## Estrutura

```text
CadastroCliente.dpr
CadastroCliente.dproj
src/
  Model/
    CadastroCliente.Model.*
  View/
    CadastroCliente.View.*.pas
    CadastroCliente.View.*.dfm
  Controller/
    CadastroCliente.Controller.*
  Service/
    CadastroCliente.Service.CepApi.pas
    CadastroCliente.Service.Localidade.pas
  Database/
    CadastroCliente.Service.Configuracao.pas
    CadastroCliente.Service.Conexao.pas
    CadastroCliente.Service.AtualizacaoBanco.pas
  Tool/
    CadastroCliente.Service.Log.pas
scripts/
  001_criar_estrutura.sql
  002_adicionar_filiacao_cliente.sql
```

## Observacoes

O projeto de consulta de CEP original foi mantido sem alteracoes. As unidades necessarias foram adaptadas para o namespace `CadastroCliente` dentro deste novo projeto.

As informacoes de estado e cidade sao carregadas pela API publica do IBGE. Se a API estiver indisponivel, o sistema ainda carrega uma lista local de UFs para nao bloquear o cadastro.
