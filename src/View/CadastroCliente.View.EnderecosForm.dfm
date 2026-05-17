object FrmEnderecosCliente: TFrmEnderecosCliente
  Left = 0
  Top = 0
  Caption = 'Enderecos do cliente'
  ClientHeight = 620
  ClientWidth = 980
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Tahoma'
  Font.Style = []
  Position = poOwnerFormCenter
  OnCreate = FormCreate
  object LblTitulo: TLabel
    Left = 16
    Top = 16
    Width = 151
    Height = 19
    Caption = 'Enderecos do cliente'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -16
    Font.Name = 'Tahoma'
    Font.Style = [fsBold]
    ParentFont = False
  end
  object LblTipo: TLabel
    Left = 16
    Top = 56
    Width = 20
    Height = 13
    Caption = 'Tipo'
  end
  object LblCep: TLabel
    Left = 170
    Top = 56
    Width = 19
    Height = 13
    Caption = 'CEP'
  end
  object LblLogradouro: TLabel
    Left = 16
    Top = 108
    Width = 55
    Height = 13
    Caption = 'Logradouro'
  end
  object LblNumero: TLabel
    Left = 460
    Top = 108
    Width = 37
    Height = 13
    Caption = 'Numero'
  end
  object LblComplemento: TLabel
    Left = 570
    Top = 108
    Width = 70
    Height = 13
    Caption = 'Complemento'
  end
  object LblBairro: TLabel
    Left = 16
    Top = 160
    Width = 28
    Height = 13
    Caption = 'Bairro'
  end
  object LblCidade: TLabel
    Left = 270
    Top = 160
    Width = 33
    Height = 13
    Caption = 'Cidade'
  end
  object LblUF: TLabel
    Left = 570
    Top = 160
    Width = 13
    Height = 13
    Caption = 'UF'
  end
  object LblIBGE: TLabel
    Left = 650
    Top = 160
    Width = 57
    Height = 13
    Caption = 'Codigo IBGE'
  end
  object LblStatus: TLabel
    Left = 16
    Top = 590
    Width = 211
    Height = 13
    Caption = 'Selecione uma linha para alterar ou excluir.'
  end
  object CmbTipo: TComboBox
    Left = 16
    Top = 72
    Width = 135
    Height = 21
    Style = csDropDownList
    TabOrder = 0
    Items.Strings = (
      'Pessoal'
      'Empresa'
      'Entrega'
      'Cobranca')
  end
  object EdtCep: TEdit
    Left = 170
    Top = 72
    Width = 120
    Height = 21
    MaxLength = 9
    TabOrder = 1
    OnChange = EdtCepChange
    OnKeyPress = SomenteNumerosKeyPress
  end
  object BtnPesquisarCep: TButton
    Left = 306
    Top = 70
    Width = 105
    Height = 25
    Caption = 'Pesquisar CEP'
    TabOrder = 2
    OnClick = BtnPesquisarCepClick
  end
  object BtnPesquisarEndereco: TButton
    Left = 430
    Top = 70
    Width = 145
    Height = 25
    Caption = 'Pesquisar por endereco'
    TabOrder = 3
    OnClick = BtnPesquisarEnderecoClick
  end
  object EdtLogradouro: TEdit
    Left = 16
    Top = 124
    Width = 420
    Height = 21
    TabOrder = 4
  end
  object EdtNumero: TEdit
    Left = 460
    Top = 124
    Width = 90
    Height = 21
    TabOrder = 5
  end
  object EdtComplemento: TEdit
    Left = 570
    Top = 124
    Width = 240
    Height = 21
    TabOrder = 6
  end
  object EdtBairro: TEdit
    Left = 16
    Top = 176
    Width = 230
    Height = 21
    TabOrder = 7
  end
  object CmbCidade: TComboBox
    Left = 270
    Top = 176
    Width = 270
    Height = 21
    Style = csDropDownList
    TabOrder = 8
  end
  object CmbUF: TComboBox
    Left = 570
    Top = 176
    Width = 140
    Height = 21
    Style = csDropDownList
    TabOrder = 9
    OnChange = CmbUFChange
  end
  object EdtIBGE: TEdit
    Left = 730
    Top = 176
    Width = 160
    Height = 21
    TabOrder = 10
  end
  object ChkPrincipal: TCheckBox
    Left = 16
    Top = 216
    Width = 130
    Height = 17
    Caption = 'Endereco principal'
    TabOrder = 11
  end
  object BtnNovo: TButton
    Left = 16
    Top = 252
    Width = 110
    Height = 28
    Caption = 'Novo endereco'
    TabOrder = 12
    OnClick = BtnNovoClick
  end
  object BtnSalvar: TButton
    Left = 140
    Top = 252
    Width = 110
    Height = 28
    Caption = 'Salvar endereco'
    TabOrder = 13
    OnClick = BtnSalvarClick
  end
  object BtnExcluir: TButton
    Left = 264
    Top = 252
    Width = 150
    Height = 28
    Caption = 'Excluir selecionado'
    TabOrder = 14
    OnClick = BtnExcluirClick
  end
  object GridEnderecos: TStringGrid
    Left = 16
    Top = 300
    Width = 940
    Height = 270
    ColCount = 8
    DefaultRowHeight = 22
    FixedCols = 0
    Options = [goFixedVertLine, goFixedHorzLine, goVertLine, goHorzLine, goRowSelect, goThumbTracking]
    TabOrder = 15
    OnSelectCell = GridEnderecosSelectCell
    ColWidths = (
      64
      90
      80
      250
      70
      180
      50
      80)
  end
end
