object FrmCadastroCliente: TFrmCadastroCliente
  Left = 0
  Top = 0
  Caption = 'Cadastro de Clientes'
  ClientHeight = 720
  ClientWidth = 1120
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Tahoma'
  Font.Style = []
  OnCreate = FormCreate
  TextHeight = 13
  object PageControlPrincipal: TPageControl
    Left = 0
    Top = 0
    Width = 1120
    Height = 698
    ActivePage = TabConsulta
    Align = alClient
    TabOrder = 0
    object TabConsulta: TTabSheet
      Caption = 'Consulta'
      object LblTituloConsulta: TLabel
        Left = 16
        Top = 16
        Width = 169
        Height = 19
        Caption = 'Cadastro de Clientes'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -16
        Font.Name = 'Tahoma'
        Font.Style = [fsBold]
        ParentFont = False
      end
      object LblPesquisa: TLabel
        Left = 16
        Top = 52
        Width = 80
        Height = 13
        Caption = 'Pesquisar cliente'
      end
      object LblDicaConsulta: TLabel
        Left = 16
        Top = 635
        Width = 312
        Height = 13
        Caption = 
          'Use duplo clique em um cliente para alterar ou excluir o cadastr' +
          'o.'
      end
      object EdtPesquisa: TEdit
        Left = 16
        Top = 68
        Width = 449
        Height = 21
        TabOrder = 0
        TextHint = 'Digite nome, razao social ou CPF/CNPJ'
        OnChange = EdtPesquisaChange
      end
      object BtnAtualizarConsulta: TButton
        Left = 477
        Top = 66
        Width = 95
        Height = 25
        Caption = 'Atualizar'
        TabOrder = 1
        OnClick = BtnAtualizarConsultaClick
      end
      object BtnTelefones: TButton
        Left = 596
        Top = 66
        Width = 130
        Height = 25
        Caption = 'Gerenciar telefones'
        TabOrder = 2
        OnClick = BtnTelefonesClick
      end
      object BtnEnderecos: TButton
        Left = 734
        Top = 66
        Width = 130
        Height = 25
        Caption = 'Gerenciar enderecos'
        TabOrder = 3
        OnClick = BtnEnderecosClick
      end
      object GridClientes: TStringGrid
        Left = 16
        Top = 104
        Width = 1070
        Height = 520
        ColCount = 7
        DefaultRowHeight = 22
        FixedCols = 0
        Options = [goFixedVertLine, goFixedHorzLine, goVertLine, goHorzLine, goRowSelect, goThumbTracking]
        TabOrder = 4
        OnDblClick = GridClientesDblClick
        ColWidths = (
          64
          260
          190
          90
          150
          130
          100)
      end
    end
    object TabCadastro: TTabSheet
      Caption = 'Cadastro'
      ImageIndex = 1
      object LblTituloCadastro: TLabel
        Left = 16
        Top = 16
        Width = 169
        Height = 19
        Caption = 'Cadastro de Clientes'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -16
        Font.Name = 'Tahoma'
        Font.Style = [fsBold]
        ParentFont = False
      end
      object LblNome: TLabel
        Left = 16
        Top = 56
        Width = 106
        Height = 13
        Caption = '* Nome / Razao Social'
      end
      object LblFantasia: TLabel
        Left = 332
        Top = 56
        Width = 107
        Height = 13
        Caption = 'Nome fantasia/apelido'
      end
      object LblCpfCnpj: TLabel
        Left = 570
        Top = 56
        Width = 63
        Height = 13
        Caption = '* CPF / CNPJ'
      end
      object LblRgIe: TLabel
        Left = 738
        Top = 56
        Width = 96
        Height = 13
        Caption = 'RG / Inscr. Estadual'
      end
      object LblTipoPessoa: TLabel
        Left = 16
        Top = 108
        Width = 72
        Height = 13
        Caption = 'Tipo de pessoa'
      end
      object LblNomePai: TLabel
        Left = 222
        Top = 108
        Width = 59
        Height = 13
        Caption = 'Nome do pai'
      end
      object LblNomeMae: TLabel
        Left = 544
        Top = 108
        Width = 65
        Height = 13
        Caption = 'Nome da mae'
      end
      object LblNascimento: TLabel
        Left = 16
        Top = 160
        Width = 215
        Height = 13
        Caption = 'Data de nascimento/fundacao (dd/mm/aaaa)'
      end
      object LblObservacoes: TLabel
        Left = 16
        Top = 228
        Width = 63
        Height = 13
        Caption = 'Observacoes'
      end
      object EdtNome: TEdit
        Left = 16
        Top = 72
        Width = 300
        Height = 21
        TabOrder = 0
      end
      object EdtFantasia: TEdit
        Left = 332
        Top = 72
        Width = 220
        Height = 21
        TabOrder = 1
      end
      object EdtCpfCnpj: TEdit
        Left = 570
        Top = 72
        Width = 150
        Height = 21
        MaxLength = 18
        TabOrder = 2
        OnChange = EdtCpfCnpjChange
        OnKeyPress = SomenteNumerosKeyPress
      end
      object EdtRgIe: TEdit
        Left = 738
        Top = 72
        Width = 160
        Height = 21
        TabOrder = 3
      end
      object CmbTipoPessoa: TComboBox
        Left = 16
        Top = 124
        Width = 180
        Height = 21
        Style = csDropDownList
        TabOrder = 4
        OnChange = CmbTipoPessoaChange
        Items.Strings = (
          'Pessoa fisica'
          'Pessoa juridica')
      end
      object EdtNomePai: TEdit
        Left = 222
        Top = 124
        Width = 300
        Height = 21
        TabOrder = 5
      end
      object EdtNomeMae: TEdit
        Left = 544
        Top = 124
        Width = 300
        Height = 21
        TabOrder = 6
      end
      object EdtNascimento: TEdit
        Left = 16
        Top = 176
        Width = 210
        Height = 21
        MaxLength = 10
        TabOrder = 7
        TextHint = 'dd/mm/aaaa'
        OnChange = EdtNascimentoChange
        OnKeyPress = SomenteNumerosKeyPress
      end
      object ChkAtivo: TCheckBox
        Left = 248
        Top = 178
        Width = 97
        Height = 17
        Caption = 'Cliente ativo'
        Checked = True
        State = cbChecked
        TabOrder = 8
      end
      object MemoObservacoes: TMemo
        Left = 16
        Top = 244
        Width = 600
        Height = 100
        TabOrder = 9
      end
      object BtnSalvar: TButton
        Left = 16
        Top = 365
        Width = 120
        Height = 30
        Caption = 'Salvar cliente'
        TabOrder = 10
        OnClick = BtnSalvarClick
      end
    end
  end
  object StatusBarPrincipal: TStatusBar
    Left = 0
    Top = 698
    Width = 1120
    Height = 22
    Panels = <>
    SimplePanel = True
  end
end
