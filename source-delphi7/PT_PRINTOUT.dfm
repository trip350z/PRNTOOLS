object NowPrintingdlg: TNowPrintingdlg
  Left = 308
  Top = 240
  BorderStyle = bsDialog
  Caption = #21360#21047
  ClientHeight = 117
  ClientWidth = 300
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clBlack
  Font.Height = -16
  Font.Name = #65325#65331' '#12468#12471#12483#12463
  Font.Style = []
  KeyPreview = True
  OldCreateOrder = True
  Position = poScreenCenter
  OnKeyDown = FormKeyDown
  PixelsPerInch = 96
  TextHeight = 16
  object CancelButton: TBitBtn
    Left = 105
    Top = 77
    Width = 104
    Height = 33
    Font.Charset = SHIFTJIS_CHARSET
    Font.Color = clBlack
    Font.Height = -19
    Font.Name = #65325#65331' '#65328#12468#12471#12483#12463
    Font.Style = []
    Kind = bkAbort
    NumGlyphs = 2
    ParentFont = False
    TabOrder = 0
    OnClick = CancelButtonClick
  end
  object Panel1: TPanel
    Left = 10
    Top = 12
    Width = 281
    Height = 57
    BevelOuter = bvLowered
    TabOrder = 1
    object PrintMessage: TLabel
      Left = 5
      Top = 6
      Width = 271
      Height = 33
      Alignment = taCenter
      AutoSize = False
      Font.Charset = SHIFTJIS_CHARSET
      Font.Color = clBlack
      Font.Height = -16
      Font.Name = #65325#65331' '#65328#12468#12471#12483#12463
      Font.Style = []
      ParentFont = False
      WordWrap = True
    end
    object PageMessage: TLabel
      Left = 20
      Top = 36
      Width = 241
      Height = 16
      Alignment = taCenter
      AutoSize = False
      Font.Charset = SHIFTJIS_CHARSET
      Font.Color = clBlack
      Font.Height = -16
      Font.Name = #65325#65331' '#65328#12468#12471#12483#12463
      Font.Style = []
      ParentFont = False
    end
  end
  object Timer: TTimer
    Interval = 500
    Left = 15
    Top = 72
  end
end
