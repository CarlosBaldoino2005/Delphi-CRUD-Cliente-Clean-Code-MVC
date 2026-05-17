object FrmTelefonesCliente: TFrmTelefonesCliente
  Left = 0
  Top = 0
  Caption = 'Telefones do cliente'
  ClientHeight = 520
  ClientWidth = 760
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
    Caption = 'Telefones do cliente'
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
  object LblNumero: TLabel
    Left = 170
    Top = 56
    Width = 91
    Height = 13
    Caption = 'Numero do telefone'
  end
  object LblObservacao: TLabel
    Left = 344
    Top = 56
    Width = 61
    Height = 13
    Caption = 'Observacao'
  end
  object LblStatus: TLabel
    Left = 16
    Top = 488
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
      'Celular'
      'Residencial'
      'Comercial')
  end
  object EdtNumero: TEdit
    Left = 170
    Top = 72
    Width = 150
    Height = 21
    MaxLength = 15
    TabOrder = 1
    TextHint = '(99) 99999-9999'
    OnChange = EdtNumeroChange
    OnKeyPress = SomenteNumerosKeyPress
  end
  object EdtObservacao: TEdit
    Left = 344
    Top = 72
    Width = 260
    Height = 21
    TabOrder = 2
  end
  object ChkPrincipal: TCheckBox
    Left = 624
    Top = 74
    Width = 120
    Height = 17
    Caption = 'Telefone principal'
    TabOrder = 3
  end
  object BtnNovo: TButton
    Left = 16
    Top = 112
    Width = 100
    Height = 28
    Caption = 'Novo telefone'
    TabOrder = 4
    OnClick = BtnNovoClick
  end
  object BtnSalvar: TButton
    Left = 128
    Top = 112
    Width = 100
    Height = 28
    Caption = 'Salvar telefone'
    TabOrder = 5
    OnClick = BtnSalvarClick
  end
  object BtnExcluir: TButton
    Left = 240
    Top = 112
    Width = 150
    Height = 28
    Caption = 'Excluir selecionado'
    TabOrder = 6
    OnClick = BtnExcluirClick
  end
  object GridTelefones: TStringGrid
    Left = 16
    Top = 160
    Width = 720
    Height = 310
    ColCount = 5
    DefaultRowHeight = 22
    FixedCols = 0
    Options = [goFixedVertLine, goFixedHorzLine, goVertLine, goHorzLine, goRowSelect, goThumbTracking]
    TabOrder = 7
    OnSelectCell = GridTelefonesSelectCell
    ColWidths = (
      64
      120
      150
      80
      280)
  end
end
