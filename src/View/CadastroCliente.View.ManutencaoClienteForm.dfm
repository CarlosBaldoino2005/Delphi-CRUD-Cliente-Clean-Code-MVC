object FrmManutencaoCliente: TFrmManutencaoCliente
  Left = 0
  Top = 0
  BorderStyle = bsDialog
  Caption = 'Manutencao do cliente'
  ClientHeight = 470
  ClientWidth = 930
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
    Width = 201
    Height = 19
    Caption = 'Alterar ou excluir cliente'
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
    Width = 115
    Height = 13
    Caption = '* Nome / Razao Social'
  end
  object LblFantasia: TLabel
    Left = 332
    Top = 56
    Width = 113
    Height = 13
    Caption = 'Nome fantasia/apelido'
  end
  object LblCpfCnpj: TLabel
    Left = 570
    Top = 56
    Width = 92
    Height = 13
    Caption = '* CNPJ/MF / CPF'
  end
  object LblRgIe: TLabel
    Left = 738
    Top = 56
    Width = 103
    Height = 13
    Caption = 'Inscr. Estadual / RG'
  end
  object LblTipoPessoa: TLabel
    Left = 16
    Top = 108
    Width = 77
    Height = 13
    Caption = 'Tipo de pessoa'
  end
  object LblNomePai: TLabel
    Left = 222
    Top = 108
    Width = 63
    Height = 13
    Caption = 'Nome do pai'
  end
  object LblNomeMae: TLabel
    Left = 544
    Top = 108
    Width = 68
    Height = 13
    Caption = 'Nome da mae'
  end
  object LblNascimento: TLabel
    Left = 16
    Top = 160
    Width = 210
    Height = 13
    Caption = 'Data de nascimento/fundacao (dd/mm/aaaa)'
  end
  object LblEmail: TLabel
    Left = 248
    Top = 160
    Width = 28
    Height = 13
    Caption = 'E-mail'
  end
  object LblObservacoes: TLabel
    Left = 16
    Top = 228
    Width = 62
    Height = 13
    Caption = 'Observacoes'
  end
  object LblStatus: TLabel
    Left = 16
    Top = 440
    Width = 90
    Height = 13
    Caption = 'Aguardando cliente.'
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
  object EdtEmail: TEdit
    Left = 248
    Top = 176
    Width = 300
    Height = 21
    TabOrder = 8
  end
  object ChkAtivo: TCheckBox
    Left = 570
    Top = 178
    Width = 97
    Height = 17
    Caption = 'Cliente ativo'
    TabOrder = 9
  end
  object MemoObservacoes: TMemo
    Left = 16
    Top = 244
    Width = 600
    Height = 110
    TabOrder = 10
  end
  object BtnSalvar: TButton
    Left = 16
    Top = 376
    Width = 130
    Height = 30
    Caption = 'Salvar alteracoes'
    TabOrder = 11
    OnClick = BtnSalvarClick
  end
  object BtnExcluir: TButton
    Left = 160
    Top = 376
    Width = 150
    Height = 30
    Caption = 'Excluir cliente selecionado'
    TabOrder = 12
    OnClick = BtnExcluirClick
  end
end
