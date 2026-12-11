unit PT_FomCore;

{$mode objfpc}{$H+}{$codepage utf8}

interface

uses Classes, SysUtils, Contnrs, LazUTF8, LConvEncoding;

type
  TFomEncoding = (feAuto, feUTF8, feCP932);
  EFomError = class(Exception);
  TFomCommand = class
  public
    Kind: string;
    Args: TStringList;
    LineNumber: Integer;
    constructor Create;
    destructor Destroy; override;
    function N(Index: Integer): Integer;
    function S(Index: Integer): string;
  end;
  TFomPage = class
  public
    Commands: TObjectList;
    constructor Create;
    destructor Destroy; override;
  end;
  TFomDocument = class
  private
    FPages: TObjectList;
    function GetPage(Index: Integer): TFomPage;
  public
    BaseDirectory: string;
    PaperWidth, PaperHeight, MarginTop, MarginLeft, DropX, DropY: Integer;
    HasPaper, HasMargins: Boolean;
    constructor Create;
    destructor Destroy; override;
    procedure LoadFromFile(const FileName: string; Encoding: TFomEncoding = feAuto);
    procedure LoadText(const Text: string);
    function PageCount: Integer;
    property Pages[Index: Integer]: TFomPage read GetPage;
  end;

function DecodeFom(const Bytes: RawByteString; Encoding: TFomEncoding): string;
function EncodeFom(const Text: string; Encoding: TFomEncoding): RawByteString;
function ReadFomFile(const FileName: string; Encoding: TFomEncoding): string;
procedure SplitFom(const Line: string; Fields: TStrings);
function FomKind(const Line: string): string;
function FomFieldNames(const Kind: string): string;
function ColorAlias(const Value: string): Integer;

implementation

function DecodeFom(const Bytes: RawByteString; Encoding: TFomEncoding): string;
var Raw: RawByteString;
begin
  Raw := Bytes;
  if (Copy(Raw,1,2)=#$FF#$FE) or (Copy(Raw,1,2)=#$FE#$FF) then
    raise EFomError.Create('UTF-16 FOM is not supported; save as UTF-8 or CP932.');
  if Copy(Raw,1,3)=#$EF#$BB#$BF then
  begin
    if Encoding=feCP932 then raise EFomError.Create('UTF-8 BOM conflicts with CP932 input.');
    Delete(Raw,1,3); Encoding:=feUTF8;
  end;
  if Encoding=feAuto then
    if FindInvalidUTF8Codepoint(PChar(Raw),Length(Raw))<0 then Encoding:=feUTF8
    else Encoding:=feCP932;
  if Encoding=feCP932 then Result:=CP932ToUTF8(Raw)
  else begin
    if FindInvalidUTF8Codepoint(PChar(Raw),Length(Raw))>=0 then
      raise EFomError.Create('Invalid UTF-8 input.');
    Result:=Raw;
  end;
end;

function EncodeFom(const Text: string; Encoding: TFomEncoding): RawByteString;
begin
  if Encoding=feAuto then raise EFomError.Create('Choose UTF-8 or CP932 for output.');
  if FindInvalidUTF8Codepoint(PChar(Text),Length(Text))>=0 then
    raise EFomError.Create('The API expects UTF-8 text.');
  if Encoding=feCP932 then
  begin
    Result:=UTF8ToCP932(Text);
    if CP932ToUTF8(Result)<>Text then
      raise EFomError.Create('The text cannot be represented losslessly in CP932.');
  end else Result:=Text;
end;

function ReadFomFile(const FileName: string; Encoding: TFomEncoding): string;
var Stream: TFileStream; Bytes: RawByteString;
begin
  Stream:=TFileStream.Create(FileName,fmOpenRead or fmShareDenyWrite);
  try
    if Stream.Size>16*1024*1024 then raise EFomError.Create('FOM exceeds the 16 MiB limit.');
    SetLength(Bytes,Stream.Size);
    if Bytes<>'' then Stream.ReadBuffer(Bytes[1],Length(Bytes));
  finally Stream.Free; end;
  Result:=DecodeFom(Bytes,Encoding);
end;

function FomKind(const Line: string): string;
begin
  Result:=UpperCase(Copy(Line,1,1));
  if (Result='V') and (UpperCase(Copy(Line,2,1))='H') then Result:='VH';
end;

procedure SplitFom(const Line: string; Fields: TStrings);
var Value: string; I,Start: Integer;
begin
  Fields.Clear; Value:=Copy(Line,Length(FomKind(Line))+1,MaxInt); Start:=1;
  for I:=1 to Length(Value) do
    if Value[I]=';' then begin Fields.Add(Copy(Value,Start,I-Start)); Start:=I+1; end;
  if Start<=Length(Value) then Fields.Add(Copy(Value,Start,MaxInt));
end;

function FomFieldNames(const Kind: string): string;
begin
  Result:='';
  if Kind='T' then Result:='X;Y;Text;Font;Points;Style;Color;Background;Angle';
  if Kind='X' then Result:='X;Y;Width;Text;Align;Font;Points;Style;Color;Background';
  if (Kind='V') or (Kind='VH') then Result:='X;Y;Width;Height;Text;Align;Vertical;Font;Points;Style;Color;Background;Spacing';
  if Kind='A' then Result:='Row;X;Width;Text;Density;Align;Font;Points;Style;Color;Background';
  if Kind='L' then Result:='X;Y;X2;Y2;PenWidth;PenStyle;Color';
  if (Kind='B') or (Kind='C') then Result:='X;Y;X2;Y2;PenWidth;PenStyle;Color;FillColor;FillStyle';
  if Kind='R' then Result:='X;Y;X2;Y2;CornerWidth;CornerHeight;PenWidth;PenStyle;Color;FillColor;FillStyle';
  if Kind='F' then Result:='X;Y;X2;Y2;Color';
  if Kind='I' then Result:='X;Y;X2;Y2;File';
  if Kind='Z' then Result:='Kind;X;Y;Height;Width;Data;Rotation';
  if Kind='P' then Result:='PaperWidth;PaperHeight';
  if Kind='M' then Result:='Top;Left';
  if Kind='D' then Result:='DX;DY';
end;

function ColorAlias(const Value: string): Integer;
var V: string;
begin
  V:=UpperCase(Value); Result:=0;
  if TryStrToInt(V,Result) then
  begin
    if (Result<0) or (Result>35) then raise EFomError.Create('Color index must be 0..35.');
    Exit;
  end;
  if (V='') or (V='N') then Exit(0);
  if V='R' then Exit(1); if V='G' then Exit(2);
  if (V='GR') or (V='RG') then Exit(3); if V='B' then Exit(4);
  if (V='BR') or (V='RB') then Exit(5); if (V='BG') or (V='GB') then Exit(6);
  if (V='N+') or (V='N*') then Exit(7); if V='W' then Exit(8);
  if (V='R+') or (V='R*') then Exit(9); if (V='G+') or (V='G*') then Exit(10);
  if (V='B+') or (V='B*') then Exit(11);
  if (V='BR+') or (V='RB+') or (V='BR*') or (V='RB*') then Exit(12);
  if (V='BG+') or (V='GB+') or (V='BG*') or (V='GB*') then Exit(13);
  if (V='W+') or (V='W*') then Exit(14);
  if (V='GR+') or (V='RG+') or (V='GR*') or (V='RG*') then Exit(15);
  raise EFomError.Create('Unknown color alias: '+Value);
end;

constructor TFomCommand.Create;
begin inherited Create; Args:=TStringList.Create; end;
destructor TFomCommand.Destroy;
begin Args.Free; inherited Destroy; end;
function TFomCommand.N(Index: Integer): Integer;
begin Result:=StrToInt(Args[Index]); end;
function TFomCommand.S(Index: Integer): string;
begin Result:=Args[Index]; end;
constructor TFomPage.Create;
begin inherited Create; Commands:=TObjectList.Create(True); end;
destructor TFomPage.Destroy;
begin Commands.Free; inherited Destroy; end;
constructor TFomDocument.Create;
begin inherited Create; FPages:=TObjectList.Create(True); end;
destructor TFomDocument.Destroy;
begin FPages.Free; inherited Destroy; end;
function TFomDocument.GetPage(Index: Integer): TFomPage;
begin Result:=TFomPage(FPages[Index]); end;
function TFomDocument.PageCount: Integer;
begin Result:=FPages.Count; end;
procedure TFomDocument.LoadFromFile(const FileName: string; Encoding: TFomEncoding);
begin BaseDirectory:=ExtractFilePath(ExpandFileName(FileName)); LoadText(ReadFomFile(FileName,Encoding)); end;

procedure Normalize(C: TFomCommand);
var Defaults,Names: TStringList; D,Name,Value: string; I,Required,V: Integer;
  procedure Bad(const MessageText: string);
  begin raise EFomError.CreateFmt('Line %d (%s): %s',[C.LineNumber,C.Kind,MessageText]); end;
begin
  Defaults:=TStringList.Create; Names:=TStringList.Create;
  try
    D:=''; Required:=2;
    case C.Kind of
      'T': begin D:='T0;0;;;12;;0;0;0;'; Required:=3; end;
      'X': begin D:='X0;0;0;;L;;12;;0;0;'; Required:=4; end;
      'V','VH': begin D:=C.Kind+'0;0;0;0;;L;T;;12;;0;0;0;'; Required:=5; end;
      'A': begin D:='A0;0;0;;6;L;;12;;0;0;'; Required:=4; end;
      'L': begin D:='L0;0;0;0;0;0;0;'; Required:=4; end;
      'B','C': begin D:=C.Kind+'0;0;0;0;0;0;0;14;0;'; Required:=4;
        if C.Kind='C' then D:='C0;0;0;0;0;0;0;0;0;'; end;
      'R': begin D:='R0;0;0;0;0;0;0;0;0;0;0;'; Required:=6; end;
      'F': begin D:='F0;0;0;0;0;'; Required:=4; end;
      'I': begin D:='I0;0;0;0;;'; Required:=5; end;
      'Z': begin D:='ZITF;0;0;0;0;;0;'; Required:=6; end;
      'P': D:='P2100;2970;'; 'M': D:='M0;0;'; 'D': D:='D0;0;';
    end;
    if D='' then Bad('Unsupported command.');
    SplitFom(D,Defaults); SplitFom('Q'+FomFieldNames(C.Kind)+';',Names);
    if (C.Args.Count<Required) or (C.Args.Count>Defaults.Count) then Bad('Incorrect field count.');
    while C.Args.Count<Defaults.Count do C.Args.Add(Defaults[C.Args.Count]);
    for I:=0 to C.Args.Count-1 do
    begin
      Name:=Names[I]; Value:=C.Args[I];
      if (Name='Text') or (Name='Font') or (Name='File') or (Name='Data') then Continue;
      if (Name='Style') or (Name='Align') or (Name='Vertical') or (Name='Kind') then
      begin
        C.Args[I]:=UpperCase(Value);
        if (Name='Align') and (C.Args[I]<>'') and (C.Args[I]<>'L') and (C.Args[I]<>'C') and (C.Args[I]<>'R') then Bad('Alignment must be L, C or R.');
        if (Name='Vertical') and (C.Args[I]<>'') and (C.Args[I]<>'T') and (C.Args[I]<>'C') and (C.Args[I]<>'B') then Bad('Vertical alignment must be T, C or B.');
        if (Name='Style') and (Pos('|'+C.Args[I]+'|','||B|I|U|S|BI|BU|BS|IU|IS|BIU|BIS|')=0) then Bad('Invalid font style.');
        Continue;
      end;
      if (Value='') and (I>=Required) then begin Value:=Defaults[I]; C.Args[I]:=Value; end;
      if not TryStrToInt(Value,V) then Bad(Name+' must be an integer.');
      if Abs(Int64(V))>100000 then Bad(Name+' exceeds the supported coordinate range.');
      if (Name='Color') or (Name='FillColor') then
        if (V<0) or (V>35) then Bad('Color must be 0..35.');
      if (Name='PenStyle') and ((V<0) or (V>6)) then Bad('Pen style must be 0..6.');
      if (Name='FillStyle') and ((V<0) or (V>7)) then Bad('Fill style must be 0..7.');
      if (Name='Points') and ((V<0) or (V>500)) then Bad('Font size must be 0..500.');
      if (Name='PaperWidth') or (Name='PaperHeight') then
        if (V<=0) or (V>32767) then Bad('Paper dimensions must be 1..32767.');
    end;
    if C.Kind='I' then if C.Args[4]='' then Bad('Image filename is empty.');
    if C.Kind='Z' then
    begin
      if (C.Args[0]<>'ITF') and (C.Args[0]<>'CODE39') and (C.Args[0]<>'NW7') then Bad('Unknown barcode type.');
      if C.Args[5]='' then Bad('Barcode data is empty.');
      if (C.N(3)<=0) or (C.N(4)<=0) then Bad('Barcode dimensions must be positive.');
      V:=C.N(6); if (V<>0) and (V<>1) and (V<>2) and (V<>3) and (V<>900) and (V<>1800) and (V<>2700) then Bad('Invalid barcode rotation.');
      Value:=UpperCase(C.Args[5]); C.Args[5]:=Value;
      for I:=1 to Length(Value) do
      begin
        if (C.Args[0]='ITF') and not (Value[I] in ['0'..'9']) then Bad('ITF accepts digits only.');
        if (C.Args[0]='CODE39') and (Pos(Value[I],'0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ-. *$/+%')=0) then Bad('Invalid CODE39 data.');
        if (C.Args[0]='NW7') and (Pos(Value[I],'0123456789-$:/.+ABCD')=0) then Bad('Invalid NW7 data.');
      end;
      if (C.Args[0]='ITF') and Odd(Length(Value)) then Bad('ITF requires an even digit count; data is not padded.');
      if (C.Args[0]='NW7') and ((Pos(Value[1],'ABCD')=0) or (Pos(Value[Length(Value)],'ABCD')=0)) then Bad('NW7 needs start and stop characters A..D.');
    end;
  finally Names.Free; Defaults.Free; end;
end;

procedure TFomDocument.LoadText(const Text: string);
var Lines: TStringList; Page: TFomPage; C: TFomCommand; I: Integer; K,Line: string;
  HasDrop,TrailingBreak: Boolean;
begin
  FPages.Clear; HasPaper:=False; HasMargins:=False; HasDrop:=False;
  PaperWidth:=2100; PaperHeight:=2970; MarginTop:=0; MarginLeft:=0; DropX:=0; DropY:=0;
  Lines:=TStringList.Create;
  try
   try
    Lines.Text:=Text;
    if Lines.Count>250000 then raise EFomError.Create('FOM exceeds 250000 lines.');
    Page:=TFomPage.Create; FPages.Add(Page); TrailingBreak:=False;
    for I:=0 to Lines.Count-1 do
    begin
      Line:=Lines[I];
      if Length(Line)>65536 then raise EFomError.CreateFmt('Line %d exceeds 65536 bytes.',[I+1]);
      if Trim(Line)='' then Continue;
      if Copy(TrimLeft(Line),1,1)='*' then Continue;
      if Line<>TrimLeft(Line) then raise EFomError.CreateFmt('Line %d: command must start in column 1.',[I+1]);
      K:=FomKind(Line);
      if K='E' then
      begin
        if (UpperCase(Line)<>'E') and (UpperCase(Line)<>'E;') then raise EFomError.CreateFmt('Line %d: malformed page break.',[I+1]);
        if FPages.Count>=10000 then raise EFomError.Create('FOM exceeds 10000 pages.');
        Page:=TFomPage.Create; FPages.Add(Page); TrailingBreak:=True; Continue;
      end;
      C:=TFomCommand.Create;
      try
        C.Kind:=K; C.LineNumber:=I+1; SplitFom(Line,C.Args); Normalize(C);
        if K='P' then
        begin if not HasPaper then begin PaperWidth:=C.N(0); PaperHeight:=C.N(1); HasPaper:=True; end; end
        else if K='M' then
        begin if not HasMargins then begin MarginTop:=C.N(0); MarginLeft:=C.N(1); HasMargins:=True; end; end
        else if K='D' then
        begin if not HasDrop then begin DropX:=C.N(0); DropY:=C.N(1); HasDrop:=True; end; end
        else begin Page.Commands.Add(C); C:=nil; TrailingBreak:=False; end;
      finally C.Free; end;
    end;
    if TrailingBreak and (FPages.Count>1) then FPages.Delete(FPages.Count-1);
  except
    FPages.Clear; raise;
   end;
  finally
    Lines.Free;
  end;
end;

end.
