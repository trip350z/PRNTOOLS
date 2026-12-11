unit PT_PrnTool;


interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  Printers,
  PT_Imagedsp, PT_Printout;

type
  TPrintTool = class(TComponent)
  private

  CurWorkFile, CurFormatFile, CurViewTitle, CurPrintMessage: String;
  CurOrientation, CurPaperSize, CurLeftMargin, CurTopMargin, CurPageNo,
    curDefSource: integer;
  CurPrintFom, CurShowPD: boolean;
  Curfp: TextFile;
  CurPDFPrintName: string;
    FWriting: Boolean;
    FDefaultWorkFile: string;
    FPrinterIndex: Integer;
    function IsWorkFileStored: Boolean;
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
    property PageNo: Integer read GetPageNo write SetPageNo;
    property PDFPrinteName: string read GetPDFPrinteName write SetPDFPrinteName;
    procedure BeginDoc;
    procedure EndDoc;
    procedure Ejectpage;

    procedure DirectWrite(s: string);
    procedure LineText(L, X, W: integer; Dat: string; LFSize_: integer = 6;
      Layout_: string = 'L'; FontName_: string = 'ÇlÇr ñæí©';
      FontSize_: integer = 12; FontOption_: string = ''; Color_: string = 'N';
      BkClear_: string = '0');
    procedure Text(X, Y: integer; Dat: string; FontName_: string = 'ÇlÇr ñæí©';
      FontSize_: integer = 12; FontOption_: string = ''; Color_: string = 'N';
      BkClear_: string = '0'; Rotate_: integer = 0);
    procedure Layout(X, Y, W: integer; Dat: string; Layout_: string = 'C';
      FontName_: string = 'ÇlÇr ñæí©'; FontSize_: integer = 12;
      FontOption_: string = ''; Color_: string = 'N'; BkClear_: string = '0');
    procedure LayoutHV(X, Y, W, H: integer; Dat: string; LayoutW_: string = 'C';
      LayoutH_: string = 'C'; FontName_: string = 'ÇlÇr ñæí©';
      FontSize_: integer = 12; FontOption_: string = ''; Color_: string = 'N';
      BkClear_: string = '0'; Space_: integer = 0);
    procedure LayoutV(X, Y, W, H: integer; Dat: string;
      LayoutW_: string = 'C'; LayoutH_: string = 'C'; FontName_: string = 'ÇlÇr ñæí©';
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
    // Rotate = 0:0Åã,1:90Åã,2=180Åã,3:270Åã
    // Ç‹ÇΩÇÕ   0:0Åã,900:90Åã,1800:180Åã,2700:270Åã
    procedure PrintImageView(ivLeft: integer = -1; ivTop: integer = -1;
      ivWidth: integer = 0; ivHeight: integer = 0);
    function PrintStart(pidx: integer = -1; PDlg: integer = 0; PDF: integer = 0): boolean;

  published
    // Property
    property WorkFile: String read GetWorkFile write SetWorkFile stored IsWorkFileStored; // ‹∞∏Ãß≤Ÿñº
    property FormatFile: String read GetFormatFile write SetFormatFile;
    // í†ï[Ã´∞œØƒñº
    property Orientation: integer read GetOrientation write SetOrientation default 0;
    // ópéÜå¸Ç´(0:èc 1:â°)
    property PaperSize: integer read GetPaperSize write SetPaperSize default 0; // ópéÜª≤Ωﬁ
    property LeftMargin: integer read GetLeftMargin write SetLeftMargin default 0;
    // ç∂œ∞ºﬁ›
    property TopMargin: integer read GetTopMargin write SetTopMargin default 0; // è„œ∞ºﬁ›
    property DefaultSource: integer read GetDefSource write SetDefSource default DMBIN_AUTO;
    // ópéÜÉgÉåÉC
    // property fp:integer read GetFp write SetFp;                           // ‹∞∏Ãß≤Ÿî‘çÜ
    property ViewTitle: String read GetViewTitle write SetViewTitle;
    // àÛç¸Ãﬂ⁄Àﬁ≠∞Ã´∞—¿≤ƒŸ
    property PrintMessage: String read GetPrintMessage write SetPrintMessage;
    // àÛç¸“Øæ∞ºﬁ
    property PrintFom: boolean read GetPrintFom write SetPrintFom default True;
    // Ã´∞œØƒÃß≤ŸàÛéö
    property ShowPD: boolean read GetShowPD write SetShowPD default True; // àÛç¸ê›íË¿ﬁ≤±€∏ﬁÇÃï\é¶
    property PrinterIndex: integer read GetPrinterNo write SetPrinterNo default -1;
    // èoóÕêÊÉvÉäÉìÉ^
    // èoóÕêÊÉvÉäÉìÉ^
    property PDFPrinterName: string read GetPDFPrinteName write SetPDFPrinteName;

  end;

implementation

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

CreateGUID(WorkID);
FDefaultWorkFile := 'pdbwork-' + GUIDToString(WorkID) + '.tmp';
CurWorkFile := FDefaultWorkFile;
CurFormatFile := '';
CurOrientation := 0;
CurPaperSize := 0;
CurLeftMargin := 0;
CurTopMargin := 0;
CurPageNo := 1;
// Curfp          :=0;
CurViewTitle := '';
CurPrintMessage := 'ë¸ç°ÅAàÛç¸íÜ';
CurPrintFom := true;
CurShowPD := true;
curDefSource := DMBIN_AUTO;
CurPDFPrintName := '';

end;

destructor TPrintTool.Destroy;
begin
  try
    if FWriting then
      CloseFile(Curfp);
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

function TPrintTool.ColorToInt(Color: string): integer;
var
  ColorNo: integer;
begin
  Color := UpperCase(Color);
  ColorNo := 0;
  if Color = 'N' then
    ColorNo := 0
  else if Color = 'R' then
    ColorNo := 1
  else if Color = 'G' then
    ColorNo := 2
  else if (Color = 'GR') or (Color = 'RG') then
    ColorNo := 3
  else if Color = 'B' then
    ColorNo := 4
  else if (Color = 'BR') or (Color = 'RB') then
    ColorNo := 5
  else if (Color = 'BG') or (Color = 'GB') then
    ColorNo := 6
  else if (Color = 'N+') or (Color = 'N*') then
    ColorNo := 7
  else if Color = 'W' then
    ColorNo := 8
  else if (Color = 'R+') or (Color = 'R*') then
    ColorNo := 9
  else if (Color = 'G+') or (Color = 'G*') then
    ColorNo := 10
  else if (Color = 'B+') or (Color = 'B*') then
    ColorNo := 11
  else if (Color = 'BR+') or (Color = 'BR*') or (Color = 'RB*') or
    (Color = 'RB+') then
    ColorNo := 12
  else if (Color = 'BG+') or (Color = 'GB+') or (Color = 'BG*') or
    (Color = 'GB*') then
    ColorNo := 13
  else if (Color = 'W+') or (Color = 'W*') then
    ColorNo := 14
  else if (Color = 'GR+') or (Color = 'RG+') or (Color = 'GR*') or
    (Color = 'RG*') then
    ColorNo := 15
  else if Color = '' then
    ColorNo := 0
  else if StrToIntDef(Color, -1) >= 0 then
    ColorNo := StrToIntDef(Color, 0);
  result := ColorNo;
end;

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
  AssignFile(Curfp, CurWorkFile);
  ReWrite(Curfp);
  FWriting := True;
  CurPageNo := 1;
end;

procedure TPrintTool.EndDoc;
begin
  RequireWriting;
  CloseFile(Curfp);
  FWriting := False;
end;

procedure TPrintTool.Ejectpage;
begin
  RequireWriting;
  CurPageNo := CurPageNo + 1;
  Writeln(Curfp, 'E');
end;

procedure TPrintTool.DirectWrite(s: string);
var
  strBuf: string;
begin
  strBuf := s;
  RequireWriting;
  Writeln(Curfp, strBuf);
end;

procedure TPrintTool.LineText(L, X, W: integer; Dat: string;
  LFSize_: integer = 6; Layout_: string = 'L'; FontName_: string = 'ÇlÇr ñæí©';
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
  Writeln(Curfp, strBuf);
end;

procedure TPrintTool.Text(X, Y: integer; Dat: string;
  FontName_: string = 'ÇlÇr ñæí©'; FontSize_: integer = 12;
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
  Writeln(Curfp, strBuf);
end;

procedure TPrintTool.Layout(X, Y, W: integer; Dat: string;
  Layout_: string = 'C'; FontName_: string = 'ÇlÇr ñæí©'; FontSize_: integer = 12;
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
  Writeln(Curfp, strBuf);
end;

procedure TPrintTool.LayoutHV(X, Y, W, H: integer; Dat: string;
  LayoutW_: string = 'C'; LayoutH_: string = 'C'; FontName_: string = 'ÇlÇr ñæí©';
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
  Writeln(Curfp, strBuf);
end;

procedure TPrintTool.LayoutV(X, Y, W, H: integer; Dat: string;
  LayoutW_: string = 'C'; LayoutH_: string = 'C'; FontName_: string = 'ÇlÇr ñæí©';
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
  Writeln(Curfp, strBuf);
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
  Writeln(Curfp, strBuf);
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
  Writeln(Curfp, strBuf);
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
  Writeln(Curfp, strBuf);
end;

procedure TPrintTool.FillBox(X, Y, X2, Y2: integer; Color_: string = 'N');
var
  strBuf: string;
begin
  strBuf := 'F' + IntToStr(X) + ';' + IntToStr(Y) + ';' + IntToStr(X2) + ';' +
    IntToStr(Y2) + ';' + IntToStr(ColorToInt(Color_)) + ';';
  RequireWriting;
  Writeln(Curfp, strBuf);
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
  Writeln(Curfp, strBuf);
end;

procedure TPrintTool.Image(X, Y, X2, Y2: integer; FileName_: string);
var
  strBuf: string;
begin
  ValidateField(FileName_);
  strBuf := 'I' + IntToStr(X) + ';' + IntToStr(Y) + ';' + IntToStr(X2) + ';' +
    IntToStr(Y2) + ';' + FileName_ + ';';
  RequireWriting;
  Writeln(Curfp, strBuf);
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
  Writeln(Curfp, strBuf);
end;

procedure TPrintTool.PrintImageView(ivLeft: integer = -1; ivTop: integer = -1;
  ivWidth: integer = 0; ivHeight: integer = 0);
var
  SavedPrinter: Integer;
begin
  RequireRuntime;
  if FWriting then
    raise EInOutError.Create('Call EndDoc before previewing.');
  SavedPrinter := Printer.PrinterIndex;
  Printer.PrinterIndex := FPrinterIndex;
  try
  PrintImageDisp(PChar(CurViewTitle), PChar(CurFormatFile), PChar(CurWorkFile),
    CurPaperSize, CurOrientation, CurTopMargin, CurLeftMargin, curDefSource,
    ivLeft, ivTop, ivWidth, ivHeight, CurPrintFom, CurShowPD, CurPDFPrintName);
  finally
    Printer.PrinterIndex := SavedPrinter;
  end;
end;

function TPrintTool.PrintStart(pidx: integer; PDlg: integer; PDF: integer): boolean;
var
  retVal: boolean;
begin
  RequireRuntime;
  if FWriting then
    raise EInOutError.Create('Call EndDoc before printing.');
  if pidx = -1 then
    pidx := FPrinterIndex;
  retVal := ScalPrint(PChar(CurFormatFile), PChar(CurWorkFile),
    PChar(CurPrintMessage), CurPaperSize, CurOrientation, CurTopMargin,
    CurLeftMargin, curDefSource, CurPrintFom, CurShowPD, pidx, PDlg, PDF,
    CurPDFPrintName);
  result := retVal;
  // if not retVal then
  // begin
  // MessageDlg('àÛç¸Ç™éÊÇËè¡Ç≥ÇÍÇ‹ÇµÇΩÅB',mtConfirmation,
  // [mbOK],0);
  // end;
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
