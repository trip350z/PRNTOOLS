unit PT_PrnTool;


{$mode objfpc}{$H+}{$codepage utf8}

interface

uses
  Classes, SysUtils, Graphics, Controls, Forms, Dialogs,
  PT_FomCore, PT_FomJob;

const
  DMPAPER_LETTER=1; DMPAPER_LEGAL=5; DMPAPER_A3=8; DMPAPER_A4=9;
  DMPAPER_A5=11; DMPAPER_B4=12; DMPAPER_B5=13; DMPAPER_USER=256;
  DMBIN_AUTO=7;

type
  TPrintTool = class(TComponent)
  private

  CurWorkFile, CurFormatFile, CurViewTitle, CurPrintMessage: String;
  CurOrientation, CurPaperSize, CurLeftMargin, CurTopMargin, CurPageNo,
    curDefSource: integer;
  CurPrintFom, CurShowPD: boolean;
  Curfp: TFileStream;
  CurPDFPrintName: string;
    FWriting: Boolean;
    FDefaultWorkFile: string;
    FPrinterIndex: Integer;
    FInputEncoding, FOutputEncoding: TFomEncoding;
    FPaperName, FBinName, FFallbackFont, FImageDirectory: string;
    FPDFResolution: Integer;
    FApplyLegacyDrop: Boolean;
    function IsWorkFileStored: Boolean;
    procedure SetOutputEncoding(Value: TFomEncoding);
    procedure WriteCommand(const Value: string);
    procedure RequireWriting;
    procedure RequireRuntime;
    procedure ValidateField(const Value: string);
    function ColorToInt(Color: string): integer;
    function GetWorkFile: string;
    procedure SetWorkFile(WorkFileName: string);
    function GetFormatFile: string;
    procedure SetFormatFile(FormatFileName: string);
    function GetOrientation: integer;
    procedure SetOrientation(PaperOrientation: integer);
    function GetPaperSize: integer;
    procedure SetPaperSize(newPaperSize: integer);
    function GetLeftMargin: integer;
    procedure SetLeftMargin(newLeftMargin: integer);
    function GetTopMargin: integer;
    procedure SetTopMargin(newTopMargin: integer);
    function GetPageNo: integer;
    procedure SetPageNo(newPageNo: integer);
    // function  GetFp:integer;
    // procedure SetFp(newFp:integer);
    function GetViewTitle: string;
    procedure SetViewTitle(newViewTitle: string);
    function GetPrintMessage: string;
    procedure SetPrintMessage(newPrintMessage: string);
    function GetPrintFom: boolean;
    procedure SetPrintFom(IsPrintFom: boolean);
    function GetShowPD: boolean;
    procedure SetShowPD(IsShowPD: boolean);
    function GetPrinterNo: integer;
    procedure SetPrinterNo(PrinterNo: integer);
    function GetDefSource: integer;
    procedure SetDefSource(newSource: integer);
    function GetPDFPrinteName: string;
    procedure SetPDFPrinteName(PDFPrinteName: string);
  protected

  public
    constructor Create; reintroduce; overload;
    constructor Create(AOwner: TComponent); overload; override;
    destructor Destroy; override;
    function CreateJob: TFomJob;
    function GetPageCount: Integer;
    procedure RenderPage(Canvas: TCanvas; Page: Integer; DPI: Integer = 96);
    procedure ExportPDF(const FileName: string);
    property PageNo: Integer read GetPageNo write SetPageNo;
    property PDFPrinteName: string read GetPDFPrinteName write SetPDFPrinteName;
    procedure BeginDoc;
    procedure EndDoc;
    procedure Ejectpage;

    procedure DirectWrite(s: string);
    procedure LineText(L, X, W: integer; Dat: string; LFSize_: integer = 6;
      Layout_: string = 'L'; FontName_: string = 'default';
      FontSize_: integer = 12; FontOption_: string = ''; Color_: string = 'N';
      BkClear_: string = '0');
    procedure Text(X, Y: integer; Dat: string; FontName_: string = 'default';
      FontSize_: integer = 12; FontOption_: string = ''; Color_: string = 'N';
      BkClear_: string = '0'; Rotate_: integer = 0);
    procedure Layout(X, Y, W: integer; Dat: string; Layout_: string = 'C';
      FontName_: string = 'default'; FontSize_: integer = 12;
      FontOption_: string = ''; Color_: string = 'N'; BkClear_: string = '0');
    procedure LayoutHV(X, Y, W, H: integer; Dat: string; LayoutW_: string = 'C';
      LayoutH_: string = 'C'; FontName_: string = 'default';
      FontSize_: integer = 12; FontOption_: string = ''; Color_: string = 'N';
      BkClear_: string = '0'; Space_: integer = 0);
    procedure LayoutV(X, Y, W, H: integer; Dat: string;
      LayoutW_: string = 'C'; LayoutH_: string = 'C'; FontName_: string = 'default';
      FontSize_: integer = 12; FontOption_: string = ''; Color_: string = 'N';
      BkClear_: string = '0'; Space_: integer = 0);
    procedure Line(X, Y, X2, Y2: integer; PenWidth_: integer = 0;
      PenStyle_: integer = 0; Color_: string = 'N');
    procedure Box(X, Y, X2, Y2: integer; PenWidth_: integer = 0;
      PenStyle_: integer = 0; Color_: string = 'N'; BrushColor_: string = 'W+';
      BrushStyle_: integer = 0);
    procedure RoundBox(X, Y, X2, Y2, RX, RY: integer; PenWidth_: integer = 0;
      PenStyle_: integer = 0; Color_: string = 'N'; BrushColor_: string = 'W+';
      BrushStyle_: integer = 0);
    procedure FillBox(X, Y, X2, Y2: integer; Color_: string = 'N');
    procedure Circle(X, Y, X2, Y2: integer; PenWidth_: integer = 0;
      PenStyle_: integer = 0; Color_: string = 'N'; BrushColor_: string = 'W+';
      BrushStyle_: integer = 0);
    procedure Image(X, Y, X2, Y2: integer; FileName_: string);
    procedure BarCode(X, Y, Height, Width: integer; Code_: string;
      Kind_: string = 'ITF'; Rotate_: integer = 0);
    // Rotate = 0:0°,1:90°,2=180°,3:270°
    // または   0:0°,900:90°,1800:180°,2700:270°
    procedure PrintImageView(ivLeft: integer = -1; ivTop: integer = -1;
      ivWidth: integer = 0; ivHeight: integer = 0);
    function PrintStart(pidx: integer = -1; PDlg: integer = 0; PDF: integer = 0): boolean;

  published
    property InputEncoding: TFomEncoding read FInputEncoding write FInputEncoding default feAuto;
    property OutputEncoding: TFomEncoding read FOutputEncoding write SetOutputEncoding default feUTF8;
    property PaperName: string read FPaperName write FPaperName;
    property BinName: string read FBinName write FBinName;
    property FallbackFont: string read FFallbackFont write FFallbackFont;
    property ImageDirectory: string read FImageDirectory write FImageDirectory;
    property PDFResolution: Integer read FPDFResolution write FPDFResolution default 150;
    property ApplyLegacyDrop: Boolean read FApplyLegacyDrop write FApplyLegacyDrop default False;
    // Property
    property WorkFile: String read GetWorkFile write SetWorkFile stored IsWorkFileStored; // ﾜｰｸﾌｧｲﾙ名
    property FormatFile: String read GetFormatFile write SetFormatFile;
    // 帳票ﾌｫｰﾏｯﾄ名
    property Orientation: integer read GetOrientation write SetOrientation default 0;
    // 用紙向き(0:縦 1:横)
    property PaperSize: integer read GetPaperSize write SetPaperSize default 0; // 用紙ｻｲｽﾞ
    property LeftMargin: integer read GetLeftMargin write SetLeftMargin default 0;
    // 左ﾏｰｼﾞﾝ
    property TopMargin: integer read GetTopMargin write SetTopMargin default 0; // 上ﾏｰｼﾞﾝ
    property DefaultSource: integer read GetDefSource write SetDefSource default DMBIN_AUTO;
    // 用紙トレイ
    // property fp:integer read GetFp write SetFp;                           // ﾜｰｸﾌｧｲﾙ番号
    property ViewTitle: String read GetViewTitle write SetViewTitle;
    // 印刷ﾌﾟﾚﾋﾞｭｰﾌｫｰﾑﾀｲﾄﾙ
    property PrintMessage: String read GetPrintMessage write SetPrintMessage;
    // 印刷ﾒｯｾｰｼﾞ
    property PrintFom: boolean read GetPrintFom write SetPrintFom default True;
    // ﾌｫｰﾏｯﾄﾌｧｲﾙ印字
    property ShowPD: boolean read GetShowPD write SetShowPD default True; // 印刷設定ﾀﾞｲｱﾛｸﾞの表示
    property PrinterIndex: integer read GetPrinterNo write SetPrinterNo default -1;
    // 出力先プリンタ
    // 出力先プリンタ
    property PDFPrinterName: string read GetPDFPrinteName write SetPDFPrinteName;

  end;

implementation

uses PT_FomPreview, PT_FomPrint, PT_FomPDF;

constructor TPrintTool.Create;
begin
  Create(nil);
end;

constructor TPrintTool.Create(AOwner: TComponent);
var
  WorkID: TGUID;
begin
  inherited Create(AOwner);
  FPrinterIndex := -1;
  FInputEncoding:=feAuto; FOutputEncoding:=feUTF8; FPDFResolution:=150; FFallbackFont:='default';

CreateGUID(WorkID);
FDefaultWorkFile := IncludeTrailingPathDelimiter(GetTempDir(False))+'pdbwork-' + GUIDToString(WorkID) + '.tmp';
CurWorkFile := FDefaultWorkFile;
CurFormatFile := '';
CurOrientation := 0;
CurPaperSize := 0;
CurLeftMargin := 0;
CurTopMargin := 0;
CurPageNo := 1;
// Curfp          :=0;
CurViewTitle := '';
CurPrintMessage := '只今、印刷中';
CurPrintFom := true;
CurShowPD := true;
curDefSource := DMBIN_AUTO;
CurPDFPrintName := '';

end;

destructor TPrintTool.Destroy;
begin
  try
    FreeAndNil(Curfp);
  finally
    inherited Destroy;
  end;
end;

function TPrintTool.IsWorkFileStored: Boolean;
begin
  Result := CurWorkFile <> FDefaultWorkFile;
end;

function TPrintTool.GetWorkFile: string;
begin
  result := CurWorkFile;
end;

procedure TPrintTool.SetWorkFile(WorkFileName: string);
begin
  if FWriting then
    raise EInOutError.Create('Cannot change WorkFile while writing.');
  CurWorkFile := WorkFileName;
end;

function TPrintTool.GetFormatFile: string;
begin
  result := CurFormatFile;

end;

procedure TPrintTool.SetFormatFile(FormatFileName: string);
begin
  CurFormatFile := FormatFileName;
end;

function TPrintTool.GetOrientation: integer;
begin
  result := CurOrientation;
end;

procedure TPrintTool.SetOrientation(PaperOrientation: integer);
begin
  CurOrientation := PaperOrientation;
end;

function TPrintTool.GetPaperSize: integer;
begin
  result := CurPaperSize;
end;

function TPrintTool.GetPDFPrinteName: string;
begin
  Result := CurPDFPrintName;
end;

procedure TPrintTool.SetPaperSize(newPaperSize: integer);
begin
  CurPaperSize := newPaperSize;
end;

procedure TPrintTool.SetPDFPrinteName(PDFPrinteName: string);
begin
  CurPDFPrintName := PDFPrinteName;
end;

function TPrintTool.GetLeftMargin: integer;
begin
  result := CurLeftMargin;
end;

procedure TPrintTool.SetLeftMargin(newLeftMargin: integer);
begin
  CurLeftMargin := newLeftMargin;
end;

function TPrintTool.GetTopMargin: integer;
begin
  result := CurTopMargin;
end;

procedure TPrintTool.SetTopMargin(newTopMargin: integer);
begin
  CurTopMargin := newTopMargin;
end;

function TPrintTool.GetPageNo: integer;
begin
  result := CurPageNo;
end;

procedure TPrintTool.SetPageNo(newPageNo: integer);
begin
  CurPageNo := newPageNo;
end;

function TPrintTool.GetViewTitle: string;
begin
  result := CurViewTitle;
end;

procedure TPrintTool.SetViewTitle(newViewTitle: string);
begin
  CurViewTitle := newViewTitle;
end;

function TPrintTool.GetPrintMessage: string;
begin
  result := CurPrintMessage;
end;

procedure TPrintTool.SetPrintMessage(newPrintMessage: string);
begin
  CurPrintMessage := newPrintMessage;
end;

function TPrintTool.GetPrintFom: boolean;
begin
  result := CurPrintFom;
end;

procedure TPrintTool.SetPrintFom(IsPrintFom: boolean);
begin
  CurPrintFom := IsPrintFom;
end;

function TPrintTool.GetShowPD: boolean;
begin
  result := CurShowPD;
end;

procedure TPrintTool.SetShowPD(IsShowPD: boolean);
begin
  CurShowPD := IsShowPD;
end;

function TPrintTool.GetDefSource: integer;
begin
  result := curDefSource;
end;

procedure TPrintTool.SetDefSource(newSource: integer);
begin
  curDefSource := newSource;
end;

function TPrintTool.ColorToInt(Color: string): Integer;
begin Result:=ColorAlias(Color); end;

procedure TPrintTool.ValidateField(const Value: string);
begin
  if (Pos(';', Value) > 0) or (Pos(#13, Value) > 0) or
    (Pos(#10, Value) > 0) then
    raise EConvertError.Create('Command fields cannot contain semicolons or line breaks.');
end;

procedure TPrintTool.RequireRuntime;
begin
  if csDesigning in ComponentState then
    raise EInvalidOperation.Create('Printing is unavailable in the form designer.');
end;

procedure TPrintTool.RequireWriting;
begin
  if not FWriting then
    raise EInOutError.Create('BeginDoc must be called before writing.');
end;

procedure TPrintTool.BeginDoc;
begin
  RequireRuntime;
  if FWriting then
    raise EInOutError.Create('A document is already open.');
  if CurWorkFile = '' then
    raise EInOutError.Create('WorkFile is empty.');
  Curfp:=TFileStream.Create(CurWorkFile,fmCreate);
  FWriting := True;
  CurPageNo := 1;
end;

procedure TPrintTool.EndDoc;
begin
  RequireWriting;
  FreeAndNil(Curfp);
  FWriting := False;
end;

procedure TPrintTool.Ejectpage;
begin
  RequireWriting;
  CurPageNo := CurPageNo + 1;
  WriteCommand('E');
end;

procedure TPrintTool.DirectWrite(s: string);
var
  strBuf: string;
begin
  strBuf := s;
  RequireWriting;
  WriteCommand(strBuf);
end;

procedure TPrintTool.LineText(L, X, W: integer; Dat: string;
  LFSize_: integer = 6; Layout_: string = 'L'; FontName_: string = 'default';
  FontSize_: integer = 12; FontOption_: string = ''; Color_: string = 'N';
  BkClear_: string = '0');
var
  strBuf: string;
begin
  ValidateField(Dat);
  ValidateField(FontName_);
  ValidateField(Layout_);
  ValidateField(FontOption_);
  ValidateField(BkClear_);
  strBuf := 'A' + IntToStr(L) + ';' + IntToStr(X) + ';' + IntToStr(W) + ';' +
    Dat + ';' + IntToStr(LFSize_) + ';' + Layout_ + ';' + FontName_ + ';' +
    IntToStr(FontSize_) + ';' + FontOption_ + ';' + IntToStr(ColorToInt(Color_))
    + ';' + BkClear_ + ';';
  RequireWriting;
  WriteCommand(strBuf);
end;

procedure TPrintTool.Text(X, Y: integer; Dat: string;
  FontName_: string = 'default'; FontSize_: integer = 12;
  FontOption_: string = ''; Color_: string = 'N'; BkClear_: string = '0';
  Rotate_: integer = 0);
var
  strBuf: string;
begin
  ValidateField(Dat);
  ValidateField(FontName_);
  ValidateField(FontOption_);
  ValidateField(BkClear_);
  strBuf := 'T' + IntToStr(X) + ';' + IntToStr(Y) + ';' + Dat + ';' + FontName_
    + ';' + IntToStr(FontSize_) + ';' + FontOption_ + ';' +
    IntToStr(ColorToInt(Color_)) + ';' + BkClear_ + ';' + IntToStr(Rotate_) +
    ';';
  RequireWriting;
  WriteCommand(strBuf);
end;

procedure TPrintTool.Layout(X, Y, W: integer; Dat: string;
  Layout_: string = 'C'; FontName_: string = 'default'; FontSize_: integer = 12;
  FontOption_: string = ''; Color_: string = 'N'; BkClear_: string = '0');
var
  strBuf: string;
begin
  ValidateField(Dat);
  ValidateField(FontName_);
  ValidateField(Layout_);
  ValidateField(FontOption_);
  ValidateField(BkClear_);
  strBuf := 'X' + IntToStr(X) + ';' + IntToStr(Y) + ';' + IntToStr(W) + ';' +
    Dat + ';' + Layout_ + ';' + FontName_ + ';' + IntToStr(FontSize_) + ';' +
    FontOption_ + ';' + IntToStr(ColorToInt(Color_)) + ';' + BkClear_ + ';';
  RequireWriting;
  WriteCommand(strBuf);
end;

procedure TPrintTool.LayoutHV(X, Y, W, H: integer; Dat: string;
  LayoutW_: string = 'C'; LayoutH_: string = 'C'; FontName_: string = 'default';
  FontSize_: integer = 12; FontOption_: string = ''; Color_: string = 'N';
  BkClear_: string = '0'; Space_: integer = 0);
var
  strBuf: string;
begin
  ValidateField(Dat);
  ValidateField(FontName_);
  ValidateField(LayoutW_);
  ValidateField(LayoutH_);
  ValidateField(FontOption_);
  ValidateField(BkClear_);
  strBuf := 'V' + IntToStr(X) + ';' + IntToStr(Y) + ';' + IntToStr(W) + ';' +
    IntToStr(H) + ';' + Dat + ';' + LayoutW_ + ';' + LayoutH_ + ';' + FontName_
    + ';' + IntToStr(FontSize_) + ';' + FontOption_ + ';' +
    IntToStr(ColorToInt(Color_)) + ';' + BkClear_ + ';' + inttostr(Space_) + ';';
  RequireWriting;
  WriteCommand(strBuf);
end;

procedure TPrintTool.LayoutV(X, Y, W, H: integer; Dat: string;
  LayoutW_: string = 'C'; LayoutH_: string = 'C'; FontName_: string = 'default';
  FontSize_: integer = 12; FontOption_: string = ''; Color_: string = 'N';
  BkClear_: string = '0'; Space_: integer = 0);
var
  strBuf: string;
begin
  ValidateField(Dat);
  ValidateField(FontName_);
  ValidateField(LayoutW_);
  ValidateField(LayoutH_);
  ValidateField(FontOption_);
  ValidateField(BkClear_);
  strBuf := 'VH' + IntToStr(X) + ';' + IntToStr(Y) + ';' + IntToStr(W) + ';' +
    IntToStr(H) + ';' + Dat + ';' + LayoutW_ + ';' + LayoutH_ + ';' + FontName_
    + ';' + IntToStr(FontSize_) + ';' + FontOption_ + ';' +
    IntToStr(ColorToInt(Color_)) + ';' + BkClear_ + ';' + inttostr(Space_) + ';';
  RequireWriting;
  WriteCommand(strBuf);
end;

procedure TPrintTool.Line(X, Y, X2, Y2: integer; PenWidth_: integer = 0;
  PenStyle_: integer = 0; Color_: string = 'N');
var
  strBuf: string;
begin
  strBuf := 'L' + IntToStr(X) + ';' + IntToStr(Y) + ';' + IntToStr(X2) + ';' +
    IntToStr(Y2) + ';' + IntToStr(PenWidth_) + ';' + IntToStr(PenStyle_) + ';' +
    IntToStr(ColorToInt(Color_)) + ';';
  RequireWriting;
  WriteCommand(strBuf);
end;

procedure TPrintTool.Box(X, Y, X2, Y2: integer; PenWidth_: integer = 0;
  PenStyle_: integer = 0; Color_: string = 'N'; BrushColor_: string = 'W+';
  BrushStyle_: integer = 0);
var
  strBuf: string;
begin
  strBuf := 'B' + IntToStr(X) + ';' + IntToStr(Y) + ';' + IntToStr(X2) + ';' +
    IntToStr(Y2) + ';' + IntToStr(PenWidth_) + ';' + IntToStr(PenStyle_) + ';' +
    IntToStr(ColorToInt(Color_)) + ';' + IntToStr(ColorToInt(BrushColor_)) + ';'
    + IntToStr(BrushStyle_) + ';';
  RequireWriting;
  WriteCommand(strBuf);
end;

procedure TPrintTool.RoundBox(X, Y, X2, Y2, RX, RY: integer;
  PenWidth_: integer = 0; PenStyle_: integer = 0; Color_: string = 'N';
  BrushColor_: string = 'W+'; BrushStyle_: integer = 0);
var
  strBuf: string;
begin
  strBuf := 'R' + IntToStr(X) + ';' + IntToStr(Y) + ';' + IntToStr(X2) + ';' +
    IntToStr(Y2) + ';' + IntToStr(RX) + ';' + IntToStr(RY) + ';' + IntToStr(PenWidth_) + ';' + IntToStr(PenStyle_) + ';' +
    IntToStr(ColorToInt(Color_)) + ';' + IntToStr(ColorToInt(BrushColor_)) + ';'
    + IntToStr(BrushStyle_) + ';';
  RequireWriting;
  WriteCommand(strBuf);
end;

procedure TPrintTool.FillBox(X, Y, X2, Y2: integer; Color_: string = 'N');
var
  strBuf: string;
begin
  strBuf := 'F' + IntToStr(X) + ';' + IntToStr(Y) + ';' + IntToStr(X2) + ';' +
    IntToStr(Y2) + ';' + IntToStr(ColorToInt(Color_)) + ';';
  RequireWriting;
  WriteCommand(strBuf);
end;

procedure TPrintTool.Circle(X, Y, X2, Y2: integer; PenWidth_: integer = 0;
  PenStyle_: integer = 0; Color_: string = 'N'; BrushColor_: string = 'W+';
  BrushStyle_: integer = 0);
var
  strBuf: string;
begin
  strBuf := 'C' + IntToStr(X) + ';' + IntToStr(Y) + ';' + IntToStr(X2) + ';' +
    IntToStr(Y2) + ';' + IntToStr(PenWidth_) + ';' + IntToStr(PenStyle_) + ';' +
    IntToStr(ColorToInt(Color_)) + ';' + IntToStr(ColorToInt(BrushColor_)) + ';'
    + IntToStr(BrushStyle_) + ';';
  RequireWriting;
  WriteCommand(strBuf);
end;

procedure TPrintTool.Image(X, Y, X2, Y2: integer; FileName_: string);
var
  strBuf: string;
begin
  ValidateField(FileName_);
  strBuf := 'I' + IntToStr(X) + ';' + IntToStr(Y) + ';' + IntToStr(X2) + ';' +
    IntToStr(Y2) + ';' + FileName_ + ';';
  RequireWriting;
  WriteCommand(strBuf);
end;

procedure TPrintTool.BarCode(X, Y, Height, Width: integer; Code_: string;
  Kind_: string = 'ITF'; Rotate_: integer = 0);
var
  strBuf: string;
begin
  ValidateField(Code_);
  ValidateField(Kind_);
  Kind_ := UpperCase(Kind_);
  strBuf := 'Z' + Kind_ + ';' + IntToStr(X) + ';' + IntToStr(Y) + ';' +
    IntToStr(Height) + ';' + IntToStr(Width) + ';' + Code_ + ';' +
    IntToStr(Rotate_) + ';';
  RequireWriting;
  WriteCommand(strBuf);
end;

procedure TPrintTool.PrintImageView(ivLeft: Integer; ivTop: Integer;
  ivWidth: Integer; ivHeight: Integer);
begin
  RequireRuntime;
  if FWriting then raise EFomError.Create('Call EndDoc before previewing.');
  ShowFomPreview(Self,ivLeft,ivTop,ivWidth,ivHeight);
end;

function TPrintTool.PrintStart(pidx: Integer; PDlg: Integer; PDF: Integer): Boolean;
var Job: TFomJob;
begin
  RequireRuntime;
  if (PDF<>0) and (PDF<>1) then raise EFomError.Create('PDF must be 0 or 1.');
  if PDF=1 then begin ExportPDF(CurPDFPrintName); Exit(True); end;
  if (curDefSource<>DMBIN_AUTO) and (curDefSource>0) and (FBinName='') then
    raise EFomError.Create('Windows bin numbers are not portable. Set BinName for the native printer.');
  if pidx=-1 then pidx:=FPrinterIndex;
  Job:=CreateJob;
  try
    Result:=PrintFomJob(Job,pidx,CurOrientation,CurPaperSize,FPaperName,FBinName,
      CurPrintMessage,CurShowPD,PDlg=0);
  finally Job.Free; end;
end;

function TPrintTool.CreateJob: TFomJob;
var Swap: Integer;
begin
  if FWriting then raise EFomError.Create('Call EndDoc before reading a document.');
  Result:=TFomJob.Create;
  try
    Result.Load(CurFormatFile,CurWorkFile,FInputEncoding);
    case CurPaperSize of
      DMPAPER_LETTER: begin Result.Width10:=2159; Result.Height10:=2794; end;
      DMPAPER_LEGAL: begin Result.Width10:=2159; Result.Height10:=3556; end;
      DMPAPER_A3: begin Result.Width10:=2970; Result.Height10:=4200; end;
      DMPAPER_A4,0: begin Result.Width10:=2100; Result.Height10:=2970; end;
      DMPAPER_A5: begin Result.Width10:=1480; Result.Height10:=2100; end;
      DMPAPER_B4: begin Result.Width10:=2500; Result.Height10:=3540; end;
      DMPAPER_B5: begin Result.Width10:=1820; Result.Height10:=2570; end;
      DMPAPER_USER: begin
        if not Result.FormDoc.HasPaper then raise EFomError.Create('User paper requires a P command in FormatFile.');
        Result.Width10:=Result.FormDoc.PaperWidth; Result.Height10:=Result.FormDoc.PaperHeight;
      end;
      else if FPaperName='' then raise EFomError.Create('Use a supported PaperSize or native PaperName.');
    end;
    if CurOrientation=1 then begin Swap:=Result.Width10; Result.Width10:=Result.Height10; Result.Height10:=Swap; end;
    Result.Top10:=CurTopMargin; Result.Left10:=CurLeftMargin;
    if Result.FormDoc.HasMargins then begin Result.Top10:=Result.FormDoc.MarginTop; Result.Left10:=Result.FormDoc.MarginLeft; end;
    Result.PrintForm:=CurPrintFom; Result.FallbackFont:=FFallbackFont;
    Result.ImageDirectory:=FImageDirectory; Result.ApplyLegacyDrop:=FApplyLegacyDrop;
  except Result.Free; raise; end;
end;

function TPrintTool.GetPageCount: Integer;
var Job: TFomJob;
begin Job:=CreateJob; try Result:=Job.PageCount; finally Job.Free; end; end;

procedure TPrintTool.RenderPage(Canvas: TCanvas; Page: Integer; DPI: Integer);
var Job: TFomJob;
begin
  RequireRuntime; Job:=CreateJob;
  try Job.Render(Canvas,Page,DPI,DPI); finally Job.Free; end;
end;

procedure TPrintTool.ExportPDF(const FileName: string);
var Job: TFomJob;
begin
  RequireRuntime; Job:=CreateJob;
  try ExportFomPDF(Job,FileName,FPDFResolution); finally Job.Free; end;
end;

procedure TPrintTool.SetOutputEncoding(Value: TFomEncoding);
begin
  if FWriting then raise EFomError.Create('Cannot change encoding while writing.');
  if Value=feAuto then raise EFomError.Create('OutputEncoding must be UTF-8 or CP932.');
  FOutputEncoding:=Value;
end;

procedure TPrintTool.WriteCommand(const Value: string);
var Bytes: RawByteString;
begin
  RequireWriting; Bytes:=EncodeFom(Value+#13#10,FOutputEncoding);
  if Bytes<>'' then Curfp.WriteBuffer(Bytes[1],Length(Bytes));
end;

function TPrintTool.GetPrinterNo: integer;
begin
  Result := FPrinterIndex;
end;

procedure TPrintTool.SetPrinterNo(PrinterNo: integer);
begin
  if PrinterNo < -1 then
    raise ERangeError.Create('PrinterIndex must be -1 or greater.');
  FPrinterIndex := PrinterNo;
end;

end.
