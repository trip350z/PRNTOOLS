object PfmViewForm: TPfmViewForm
  Left = 268
  Top = 322
  Width = 740
  Height = 482
  Caption = #21360#21047#29992#65420#65387#65392#65423#65391#65412#65419#65438#65389#65392#65393#65392
  Color = clBtnFace
  Font.Charset = SHIFTJIS_CHARSET
  Font.Color = clWindowText
  Font.Height = -20
  Font.Name = #65325#65331' '#26126#26397
  Font.Style = []
  OldCreateOrder = True
  Position = poScreenCenter
  Scaled = False
  OnActivate = FormActivate
  PixelsPerInch = 96
  TextHeight = 20
  object Label6: TLabel
    Left = 51
    Top = 414
    Width = 70
    Height = 20
    Caption = #19978#65423#65392#65404#65438#65437
    Font.Charset = SHIFTJIS_CHARSET
    Font.Color = clWindowText
    Font.Height = -20
    Font.Name = #65325#65331' '#12468#12471#12483#12463
    Font.Style = []
    ParentFont = False
  end
  object Label7: TLabel
    Left = 219
    Top = 414
    Width = 70
    Height = 20
    Caption = #24038#65423#65392#65404#65438#65437
    Font.Charset = SHIFTJIS_CHARSET
    Font.Color = clWindowText
    Font.Height = -20
    Font.Name = #65325#65331' '#12468#12471#12483#12463
    Font.Style = []
    ParentFont = False
  end
  object DirectoryListBox1: TDirectoryListBox
    Left = 225
    Top = 6
    Width = 300
    Height = 220
    Font.Charset = SHIFTJIS_CHARSET
    Font.Color = clWindowText
    Font.Height = -20
    Font.Name = #65325#65331' '#12468#12471#12483#12463
    Font.Style = []
    ItemHeight = 20
    ParentFont = False
    TabOrder = 1
    OnChange = DirectoryListBox1Change
  end
  object DriveComboBox1: TDriveComboBox
    Left = 225
    Top = 231
    Width = 301
    Height = 26
    Font.Charset = SHIFTJIS_CHARSET
    Font.Color = clWindowText
    Font.Height = -20
    Font.Name = #65325#65331' '#12468#12471#12483#12463
    Font.Style = []
    ParentFont = False
    TabOrder = 2
    OnChange = DriveComboBox1Change
  end
  object FileListBox1: TFileListBox
    Left = 19
    Top = 6
    Width = 181
    Height = 258
    Font.Charset = SHIFTJIS_CHARSET
    Font.Color = clWindowText
    Font.Height = -20
    Font.Name = #65325#65331' '#12468#12471#12483#12463
    Font.Style = []
    ItemHeight = 20
    Mask = '*.fom'
    ParentFont = False
    TabOrder = 0
  end
  object TopMarginSpin: TSpinEdit
    Left = 126
    Top = 406
    Width = 67
    Height = 30
    Font.Charset = SHIFTJIS_CHARSET
    Font.Color = clWindowText
    Font.Height = -20
    Font.Name = #65325#65331' '#12468#12471#12483#12463
    Font.Style = []
    Increment = 10
    MaxValue = 0
    MinValue = 0
    ParentFont = False
    TabOrder = 5
    Value = 0
  end
  object LeftMarginSpin: TSpinEdit
    Left = 295
    Top = 406
    Width = 66
    Height = 30
    Font.Charset = SHIFTJIS_CHARSET
    Font.Color = clWindowText
    Font.Height = -20
    Font.Name = #65325#65331' '#12468#12471#12483#12463
    Font.Style = []
    Increment = 10
    MaxValue = 0
    MinValue = 0
    ParentFont = False
    TabOrder = 6
    Value = 0
  end
  object GroupBox1: TGroupBox
    Left = 223
    Top = 278
    Width = 306
    Height = 111
    Caption = #65420#65439#65434#65419#65438#65389#65392#65420#65387#65392#65425
    Font.Charset = SHIFTJIS_CHARSET
    Font.Color = clWindowText
    Font.Height = -20
    Font.Name = #65325#65331' '#12468#12471#12483#12463
    Font.Style = []
    ParentFont = False
    TabOrder = 3
    object Label1: TLabel
      Left = 49
      Top = 34
      Width = 10
      Height = 20
      Caption = 'X'
    end
    object Label3: TLabel
      Left = 174
      Top = 71
      Width = 20
      Height = 20
      Caption = #24133
    end
    object Label4: TLabel
      Left = 21
      Top = 71
      Width = 40
      Height = 20
      Caption = #39640#12373
    end
    object Label2: TLabel
      Left = 179
      Top = 34
      Width = 10
      Height = 20
      Caption = 'Y'
    end
    object XSpin: TSpinEdit
      Left = 73
      Top = 26
      Width = 66
      Height = 30
      MaxValue = 0
      MinValue = 0
      TabOrder = 0
      Value = -1
    end
    object WSpin: TSpinEdit
      Left = 200
      Top = 66
      Width = 66
      Height = 30
      Increment = 100
      MaxValue = 0
      MinValue = 0
      TabOrder = 3
      Value = 0
    end
    object HSpin: TSpinEdit
      Left = 73
      Top = 66
      Width = 66
      Height = 30
      Increment = 100
      MaxValue = 0
      MinValue = 0
      TabOrder = 2
      Value = 0
    end
    object YSpin: TSpinEdit
      Left = 200
      Top = 26
      Width = 66
      Height = 30
      MaxValue = 0
      MinValue = 0
      TabOrder = 1
      Value = -1
    end
  end
  object GroupBox2: TGroupBox
    Left = 10
    Top = 278
    Width = 191
    Height = 111
    Caption = #29992#32025#12469#12452#12474
    Font.Charset = SHIFTJIS_CHARSET
    Font.Color = clWindowText
    Font.Height = -20
    Font.Name = #65325#65331' '#12468#12471#12483#12463
    Font.Style = []
    ParentFont = False
    TabOrder = 4
    object Label5: TLabel
      Left = 13
      Top = 40
      Width = 40
      Height = 20
      Caption = #29992#32025
    end
    object PaperSize: TComboBox
      Left = 60
      Top = 30
      Width = 114
      Height = 28
      Style = csDropDownList
      Ctl3D = True
      ItemHeight = 20
      ParentCtl3D = False
      TabOrder = 0
      Items.Strings = (
        '  9:A4'
        '  8:A3'
        ' 11:A5'
        ' 12:B4'
        ' 13:B5'
        ' 16:10x14'
        ' 45:10x11'
        ' 46:15x11'
        '256:USER')
    end
    object ProtButton: TRadioButton
      Left = 38
      Top = 75
      Width = 48
      Height = 21
      Caption = #32294
      Checked = True
      TabOrder = 1
      TabStop = True
    end
    object LandButton: TRadioButton
      Left = 108
      Top = 75
      Width = 51
      Height = 21
      Caption = #27178
      TabOrder = 2
    end
  end
  object CloseButton: TBitBtn
    Left = 550
    Top = 245
    Width = 150
    Height = 60
    Caption = #32066#20102'(&C)'
    Font.Charset = SHIFTJIS_CHARSET
    Font.Color = clWindowText
    Font.Height = -20
    Font.Name = #65325#65331' '#12468#12471#12483#12463
    Font.Style = []
    ParentFont = False
    TabOrder = 9
    Kind = bkClose
  end
  object ViewButton: TBitBtn
    Left = 550
    Top = 20
    Width = 150
    Height = 60
    Caption = #65420#65439#65434#65419#65438#65389#65392'(&V)'
    Font.Charset = SHIFTJIS_CHARSET
    Font.Color = clWindowText
    Font.Height = -20
    Font.Name = #65325#65331' '#12468#12471#12483#12463
    Font.Style = []
    ParentFont = False
    TabOrder = 7
    OnClick = ViewButtonOnclick
    Glyph.Data = {
      F6000000424DF600000000000000760000002800000010000000100000000100
      0400000000008000000000000000000000001000000010000000000000000000
      80000080000000808000800000008000800080800000C0C0C000808080000000
      FF0000FF000000FFFF00FF000000FF00FF00FFFF0000FFFFFF00300000000000
      333C30FFFFFFFFF033CC30F0000000F03CC330FFFFCCCCF0CC3330F00C888ECC
      C33330FFCEEEEEEC333330F0C88888EC333330FFCEEEEEEC333330F0C88888EC
      333330FFFCEEEEC0333330FFFFCCCCF0333330F000FF0000333330FFFFFF0FF0
      333330CCCCCC0F03333330FFFFFF003333333000000003333333}
  end
  object PrintButton: TBitBtn
    Left = 550
    Top = 170
    Width = 150
    Height = 60
    Caption = #21360#21047'(&P)'
    Font.Charset = SHIFTJIS_CHARSET
    Font.Color = clWindowText
    Font.Height = -20
    Font.Name = #65325#65331' '#12468#12471#12483#12463
    Font.Style = []
    ParentFont = False
    TabOrder = 8
    OnClick = PrintButtonOnClick
    Glyph.Data = {
      76010000424D7601000000000000760000002800000020000000100000000100
      0400000000000001000000000000000000001000000010000000000000000000
      800000800000008080008000000080008000808000007F7F7F00BFBFBF000000
      FF0000FF000000FFFF00FF000000FF00FF00FFFF0000FFFFFF00300000000000
      00033FFFFFFFFFFFFFFF0888888888888880777777777777777F088888888888
      8880777777777777777F0000000000000000FFFFFFFFFFFFFFFF0F8F8F8F8F8F
      8F80777777777777777F08F8F8F8F8F8F9F0777777777777777F0F8F8F8F8F8F
      8F807777777777777F7F0000000000000000777777777777777F3330FFFFFFFF
      03333337F3FFFF3F7F333330F0000F0F03333337F77773737F333330FFFFFFFF
      03333337F3FF3FFF7F333330F00F000003333337F773777773333330FFFF0FF0
      33333337F3FF7F3733333330F08F0F0333333337F7737F7333333330FFFF0033
      33333337FFFF7733333333300000033333333337777773333333}
    NumGlyphs = 2
  end
  object EditButton: TBitBtn
    Left = 550
    Top = 95
    Width = 150
    Height = 60
    Caption = #32232#38598'(&E)'
    Font.Charset = SHIFTJIS_CHARSET
    Font.Color = clWindowText
    Font.Height = -20
    Font.Name = #65325#65331' '#12468#12471#12483#12463
    Font.Style = []
    ParentFont = False
    TabOrder = 10
    OnClick = EditFileButtonClick
    Glyph.Data = {
      76010000424D7601000000000000760000002800000020000000100000000100
      0400000000000001000000000000000000001000000010000000000000000000
      800000800000008080008000000080008000808000007F7F7F00BFBFBF000000
      FF0000FF000000FFFF00FF000000FF00FF00FFFF0000FFFFFF00333333000000
      000033333377777777773333330FFFFFFFF03FF3FF7FF33F3FF700300000FF0F
      00F077F777773F737737E00BFBFB0FFFFFF07773333F7F3333F7E0BFBF000FFF
      F0F077F3337773F3F737E0FBFBFBF0F00FF077F3333FF7F77F37E0BFBF00000B
      0FF077F3337777737337E0FBFBFBFBF0FFF077F33FFFFFF73337E0BF0000000F
      FFF077FF777777733FF7000BFB00B0FF00F07773FF77373377373330000B0FFF
      FFF03337777373333FF7333330B0FFFF00003333373733FF777733330B0FF00F
      0FF03333737F37737F373330B00FFFFF0F033337F77F33337F733309030FFFFF
      00333377737FFFFF773333303300000003333337337777777333}
    NumGlyphs = 2
  end
  object PFomBox: TCheckBox
    Left = 380
    Top = 406
    Width = 171
    Height = 33
    Caption = #65420#65387#65392#65425#12434#21360#21047#12377#12427
    Checked = True
    Color = clBtnFace
    Font.Charset = SHIFTJIS_CHARSET
    Font.Color = clWindowText
    Font.Height = -20
    Font.Name = #65325#65331' '#12468#12471#12483#12463
    Font.Style = []
    ParentColor = False
    ParentFont = False
    State = cbChecked
    TabOrder = 11
  end
  object PDCheck: TCheckBox
    Left = 570
    Top = 406
    Width = 151
    Height = 31
    Hint = #21360#21047#65408#65438#65394#65393#65435#65400#65438#12434#34920#31034#12377#12427
    Caption = #21360#21047#65408#65438#65394#65393#65435#65400#65438
    Checked = True
    Font.Charset = SHIFTJIS_CHARSET
    Font.Color = clWindowText
    Font.Height = -20
    Font.Name = #65325#65331' '#12468#12471#12483#12463
    Font.Style = []
    ParentFont = False
    ParentShowHint = False
    ShowHint = True
    State = cbChecked
    TabOrder = 12
  end
end
