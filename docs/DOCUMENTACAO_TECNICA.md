# Documentacao Tecnica

## Fluxo de inicializacao

1. `CadastroCliente.dpr` inicializa a aplicacao VCL.
2. `TLogService` cria a pasta `logs` e registra a inicializacao.
3. `TConfiguracaoService` cria ou le `CadastroCliente.ini`.
4. `TConexaoService` configura FireDAC e conecta no Firebird.
5. `TAtualizacaoBancoService` cria `VERSAO_BANCO` e executa scripts pendentes.
6. `TFrmCadastroCliente` abre a tela principal, recebe a conexao ativa e carrega a grid de clientes.

## Camadas

- `src\Model`: objetos simples que representam configuracao, cliente, endereco e CEP.
- `src\View`: interface VCL com formularios `.dfm`.
- `src\Controller`: regras de validacao, consulta e persistencia.
- `src\Service`: servicos de negocio e APIs externas, como consulta de CEP e localidades do IBGE.
- `src\Database`: INI, conexao Firebird e atualizacao do banco.
- `src\Tool`: utilitarios tecnicos, como log.

## Telefones e enderecos

Telefones e enderecos ficam em telas separadas da tela principal. Cada cliente pode ter varios telefones e varios enderecos.

Regras principais:

- `TELEFONES_CLIENTE.PRINCIPAL`: somente um telefone principal por cliente.
- `ENDERECOS_CLIENTE.PRINCIPAL`: somente um endereco principal por cliente.
- Ao marcar um novo registro como principal, os outros registros do mesmo cliente sao desmarcados.
- As telas usam listagens com linhas alternadas e selecao destacada.
- CEP e exibido como `00000-000` no campo de cadastro e na grid, mas e salvo somente com os 8 digitos.
- UF e cidade usam combos dependentes. A troca da UF recarrega a lista de cidades pela API do IBGE.
- Quando o endereco vem de uma consulta de CEP ou de uma linha salva, a tela seleciona automaticamente a UF e a cidade correspondentes.

## Consulta de CEP e localidades

`TCepController` concentra as consultas de CEP e busca por endereco. A busca por endereco usa UF, cidade e logradouro para retornar sugestoes em `TFrmPesquisaCep`.

`TLocalidadeService` consulta a API publica do IBGE para listar estados e municipios. As telas `TFrmEnderecosCliente` e `TFrmPesquisaCep` usam esse servico para manter os combos de UF e cidade sincronizados.

Se a consulta de estados falhar, as telas usam uma lista local de UFs como fallback. A lista de cidades continua dependendo da UF selecionada e exibe uma mensagem de status se nao puder ser carregada.

## Tela principal e manutencao

A tela principal usa `TPageControl` com abas de consulta e cadastro. O formulario inicia por razao social ou nome completo, nome fantasia ou apelido, CPF/CNPJ, RG/inscricao estadual, tipo de pessoa, filiacao para pessoa fisica, data e observacoes.

Os campos de telefone, celular, e-mail e endereco nao ficam mais no cadastro direto da tela principal. Telefones e enderecos sao gerenciados nas telas especificas, usando o cliente selecionado na grid.

A grid de consulta mostra as informacoes mais importantes do cadastro. Um duplo clique abre `TFrmManutencaoCliente`, onde o usuario pode alterar ou excluir o cliente selecionado.

As telas de cliente, manutencao, telefones e enderecos foram migradas para VCL com arquivos `.dfm`. As grids visuais usam `TStringGrid`, mantendo os IDs nas primeiras colunas para localizar os registros selecionados.

## Validacoes

Antes de salvar, o controller valida:

- tipo de pessoa;
- nome ou razao social;
- CPF ou CNPJ real;
- formato de RG para pessoa fisica quando preenchido;
- formato de inscricao estadual para pessoa juridica quando preenchida;
- duplicidade de documento;
- e-mail basico quando preenchido na tela de manutencao;
- CEP com 8 digitos, exibido ao usuario no formato `00000-000`;
- logradouro, numero, cidade e UF.

Datas digitadas pelo usuario seguem `dd/mm/aaaa`.
CPF/CNPJ e telefones tambem usam mascara visual nas telas e continuam sendo normalizados antes de validacao e gravacao.

## Atualizacao de banco

Scripts em `scripts/*.sql` sao ordenados pelo nome. Cada script executado e registrado em `VERSAO_BANCO`, impedindo repeticao na proxima abertura do sistema.

O script `002_adicionar_filiacao_cliente.sql` adiciona `CLIENTES.NOME_PAI` e `CLIENTES.NOME_MAE`.

Para futuras alteracoes, crie arquivos novos como `003_nome_da_mudanca.sql`.

## Chaves e relacionamentos

Todas as tabelas tecnicas e de negocio possuem chave primaria:

- `CLIENTES.ID`
- `ENDERECOS_CLIENTE.ID`
- `TELEFONES_CLIENTE.ID`
- `LOG_SISTEMA.ID`
- `VERSAO_BANCO.ID`

Relacionamentos:

- `ENDERECOS_CLIENTE.ID_CLIENTE` referencia `CLIENTES.ID`.
- `TELEFONES_CLIENTE.ID_CLIENTE` referencia `CLIENTES.ID`.

As tabelas `LOG_SISTEMA` e `VERSAO_BANCO` nao possuem FK porque nao pertencem ao cadastro de um cliente especifico.
