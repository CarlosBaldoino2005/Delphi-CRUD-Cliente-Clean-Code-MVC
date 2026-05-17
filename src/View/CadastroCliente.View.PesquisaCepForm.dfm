object FrmPesquisaCep: TFrmPesquisaCep
  Left = 0
  Top = 0
  BorderStyle = bsDialog
  Caption = 'Pesquisar CEP por endereco'
  ClientHeight = 520
  ClientWidth = 860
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
    Width = 181
    Height = 19
    Caption = 'Pesquisar CEP por endereco'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -16
    Font.Name = 'Tahoma'
    Font.Style = [fsBold]
    ParentFont = False
  end
  object LblUF: TLabel
    Left = 16
    Top = 56
    Width = 13
    Height = 13
    Caption = 'UF'
  end
  object LblCidade: TLabel
    Left = 172
    Top = 56
    Width = 33
    Height = 13
    Caption = 'Cidade'
  end
  object LblLogradouro: TLabel
    Left = 436
    Top = 56
    Width = 55
    Height = 13
    Caption = 'Logradouro'
  end
  object LblStatus: TLabel
    Left = 16
    Top = 488
    Width = 228
    Height = 13
    Caption = 'Informe UF, cidade e logradouro para pesquisar.'
  end
  object CmbUF: TComboBox
    Left = 16
    Top = 72
    Width = 140
    Height = 21
    Style = csDropDownList
    TabOrder = 0
    OnChange = CmbUFChange
  end
  object CmbCidade: TComboBox
    Left = 172
    Top = 72
    Width = 240
    Height = 21
    Style = csDropDownList
    TabOrder = 1
  end
  object EdtLogradouro: TEdit
    Left = 436
    Top = 72
    Width = 260
    Height = 21
    TabOrder = 2
  end
  object BtnPesquisar: TButton
    Left = 700
    Top = 70
    Width = 110
    Height = 25
    Caption = 'Pesquisar'
    TabOrder = 3
    OnClick = BtnPesquisarClick
  end
  object GridResultados: TStringGrid
    Left = 16
    Top = 112
    Width = 820
    Height = 320
    ColCount = 6
    DefaultRowHeight = 22
    FixedCols = 0
    Options = [goFixedVertLine, goFixedHorzLine, goVertLine, goHorzLine, goRowSelect, goThumbTracking]
    TabOrder = 4
    OnDblClick = GridResultadosDblClick
    ColWidths = (
      90
      280
      160
      150
      50
      80)
  end
  object BtnSelecionar: TButton
    Left = 16
    Top = 448
    Width = 120
    Height = 28
    Caption = 'Selecionar'
    TabOrder = 5
    OnClick = BtnSelecionarClick
  end
  object BtnCancelar: TButton
    Left = 152
    Top = 448
    Width = 100
    Height = 28
    Caption = 'Cancelar'
    TabOrder = 6
    OnClick = BtnCancelarClick
  end
end
