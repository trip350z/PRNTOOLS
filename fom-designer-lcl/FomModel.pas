unit FomModel;

{$mode delphi}{$H+}{$codepage utf8}

interface

uses SysUtils, Classes, Types, PT_FomCore;

type
  TFomDocument = class
  private
    FLines: TStringList;
    FSaveEncoding: TFomEncoding;
  public
    constructor Create;
    destructor Destroy; override;
    procedure NewDocument;
    procedure EnsureHeader(const ProgramName: string);
    procedure LoadFromFile(const FileName: string);
    procedure SaveToFile(const FileName: string);
    procedure Validate(Errors: TStrings; const BaseFolder: string);
    procedure PageLines(Page: Integer; Output: TStrings);
    function PageCount: Integer;
    function PageOfLine(Index: Integer): Integer;
    function MoveLine(Index, DX, DY: Integer): Boolean;
    function Bounds(Index: Integer): TRect;
    procedure Paper(out Width, Height, Top, Left: Integer);
    property Lines: TStringList read FLines;
    property SaveEncoding: TFomEncoding read FSaveEncoding write FSaveEncoding;
  end;

function CommandKind(const Line: string): string;
function FieldNames(const Kind: string): string;
function DefaultCommand(const Kind: string; X, Y: Integer): string;
procedure SplitCommand(const Line: string; Fields: TStrings);
function JoinCommand(const Kind: string; Fields: TStrings): string;
function IsDrawing(const Kind: string): Boolean;
function RequiredFields(const Kind: string): Integer;
procedure CompleteFields(const Kind: string; Fields: TStrings);

implementation

uses FomHeader, LazUTF8, LazFileUtils;

function CommandKind(const Line: string): string;
begin
  Result := '';
  if Line = '' then Exit;
  Result := AnsiUpperCase(Copy(Line, 1, 1));
  if Result = 'V' then
    if AnsiUpperCase(Copy(Line, 2, 1)) = 'H' then Result := 'VH';
end;

function FieldNames(const Kind: string): string;
begin
  Result := '';
  if Kind = 'T' then Result := 'X;Y;Text;Font;Points;Style;Color;Background;Angle';
  if Kind = 'X' then Result := 'X;Y;Width;Text;Align;Font;Points;Style;Color;Background';
  if (Kind = 'V') or (Kind = 'VH') then
    Result := 'X;Y;Width;Height;Text;Align H;Align V;Font;Points;Style;Color;Background;Spacing';
  if Kind = 'A' then Result := 'Row;X;Width;Text;Lines per inch;Align;Font;Points;Style;Color;Background';
  if Kind = 'L' then Result := 'X;Y;X2;Y2;Pen width;Pen style;Color';
  if (Kind = 'B') or (Kind = 'C') then
    Result := 'X;Y;X2;Y2;Pen width;Pen style;Color;Fill color;Fill style';
  if Kind = 'R' then
    Result := 'X;Y;X2;Y2;Corner width;Corner height;Pen width;Pen style;Color;Fill color;Fill style';
  if Kind = 'F' then Result := 'X;Y;X2;Y2;Color';
  if Kind = 'I' then Result := 'X;Y;X2;Y2;Image file';
  if Kind = 'Z' then Result := 'Barcode type;X;Y;Height;Width;Data;Rotation';
  if Kind = 'P' then Result := 'Paper width;Paper height';
  if Kind = 'M' then Result := 'Top margin;Left margin';
  if Kind = 'D' then Result := 'X correction;Y correction';
end;

function IsDrawing(const Kind: string): Boolean;
begin
  Result := (FieldNames(Kind) <> '') and
    (Kind <> 'P') and (Kind <> 'M') and (Kind <> 'D');
end;

procedure SplitCommand(const Line: string; Fields: TStrings);
var
  Kind, Value: string;
  I, Start: Integer;
begin
  Fields.Clear;
  Kind := CommandKind(Line);
  if (Kind = '') or (Kind = '*') or (Kind = 'E') then Exit;
  Value := Copy(Line, Length(Kind) + 1, MaxInt);
  Start := 1;
  for I := 1 to Length(Value) do
    if Value[I] = ';' then
    begin
      Fields.Add(Copy(Value, Start, I - Start));
      Start := I + 1;
    end;
  if Start <= Length(Value) then Fields.Add(Copy(Value, Start, MaxInt));
end;

function JoinCommand(const Kind: string; Fields: TStrings): string;
var I: Integer;
begin
  Result := Kind;
  for I := 0 to Fields.Count - 1 do Result := Result + Fields[I] + ';';
end;

function DefaultCommand(const Kind: string; X, Y: Integer): string;
var Prefix: string;
begin
  Prefix := Kind + IntToStr(X) + ';' + IntToStr(Y) + ';';
  Result := Prefix;
  if Kind = 'T' then Result := Prefix + 'Text;Arial;12;;0;0;0;';
  if Kind = 'X' then Result := Prefix + '600;Text;C;Arial;12;;0;0;';
  if (Kind = 'V') or (Kind = 'VH') then
    Result := Prefix + '600;200;Text;C;C;Arial;12;;0;0;0;';
  if Kind = 'A' then Result := 'A4;' + IntToStr(X) + ';600;Text;6;L;Arial;12;;0;0;';
  if Kind = 'L' then Result := Prefix + IntToStr(X+600) + ';' + IntToStr(Y) + ';2;0;0;';
  if (Kind = 'B') or (Kind = 'C') then
    Result := Prefix + IntToStr(X+600) + ';' + IntToStr(Y+300) + ';2;0;0;14;1;';
  if Kind = 'R' then
    Result := Prefix + IntToStr(X+600) + ';' + IntToStr(Y+300) + ';60;60;2;0;0;14;1;';
  if Kind = 'F' then Result := Prefix + IntToStr(X+600) + ';' + IntToStr(Y+100) + ';8;';
  if Kind = 'I' then Result := Prefix + IntToStr(X+600) + ';' + IntToStr(Y+300) + ';;';
  if Kind = 'Z' then Result := 'ZITF;' + IntToStr(X) + ';' + IntToStr(Y) + ';150;700;12345678;0;';
end;

function RequiredFields(const Kind: string): Integer;
begin
  Result:=2;
  if Kind='T' then Result:=3;
  if (Kind='X') or (Kind='A') or (Kind='L') or (Kind='B') or
    (Kind='F') or (Kind='C') then Result:=4;
  if (Kind='V') or (Kind='VH') or (Kind='I') then Result:=5;
  if (Kind='R') or (Kind='Z') then Result:=6;
end;

procedure CompleteFields(const Kind: string; Fields: TStrings);
var Defaults,Names: TStringList; Text,Name: string; I: Integer;
begin
  Defaults:=TStringList.Create; Names:=TStringList.Create;
  try
    Text:=DefaultCommand(Kind,0,0);
    if Kind='P' then Text:='P2100;2970;';
    if Kind='M' then Text:='M0;0;';
    if Kind='D' then Text:='D0;0;';
    SplitCommand(Text,Defaults);
    if Kind='T' then Defaults[3]:='';
    if Kind='X' then begin Defaults[4]:='L'; Defaults[5]:=''; end;
    if (Kind='V') or (Kind='VH') then
    begin Defaults[5]:='L'; Defaults[6]:='T'; Defaults[7]:=''; end;
    if Kind='A' then Defaults[6]:='';
    if Kind='L' then Defaults[4]:='0';
    if (Kind='B') or (Kind='C') then begin Defaults[4]:='0'; Defaults[8]:='0'; end;
    if Kind='C' then Defaults[7]:='0';
    if Kind='R' then begin Defaults[6]:='0'; Defaults[9]:='0'; Defaults[10]:='0'; end;
    for I:=Fields.Count to Defaults.Count-1 do Fields.Add(Defaults[I]);
    SplitCommand('Q'+FieldNames(Kind)+';',Names);
    for I:=RequiredFields(Kind) to Fields.Count-1 do
      if (I<Names.Count) and (I<Defaults.Count) and (Fields[I]='') then
      begin
        Name:=Names[I];
        if (Name<>'Text') and (Name<>'Font') and (Name<>'Style') and
          (Name<>'Align') and (Name<>'Align H') and (Name<>'Align V') and
          (Name<>'Image file') and (Name<>'Barcode type') and (Name<>'Data') then Fields[I]:=Defaults[I];
      end;
  finally Names.Free; Defaults.Free; end;
end;

constructor TFomDocument.Create;
begin
  inherited Create;
  FLines := TStringList.Create;
  FSaveEncoding:=feUTF8;
  NewDocument;
end;

destructor TFomDocument.Destroy;
begin
  FLines.Free;
  inherited Destroy;
end;

procedure TFomDocument.NewDocument;
begin
  FLines.Clear;
  EnsureHeader('.FOM');
  FLines.Add('P2100;2970;');
  FLines.Add('M0;0;');
end;

procedure TFomDocument.EnsureHeader(const ProgramName: string);
var Header: TStringList; I: Integer; Found: Boolean;
begin
  Found:=False;
  for I:=0 to FLines.Count-1 do
  begin
    if (FLines[I]<>'') and (Copy(FLines[I],1,1)<>'*') then Break;
    if FLines[I]=HeaderMarker then Found:=True;
  end;
  if not Found then
  begin
    Header:=TStringList.Create;
    try
      BuildFomHeader(ProgramName,Header);
      for I:=Header.Count-1 downto 0 do FLines.Insert(0,Header[I]);
    finally Header.Free; end;
  end;
  for I:=0 to FLines.Count-1 do
  begin
    if (FLines[I]<>'') and (Copy(FLines[I],1,1)<>'*') then Break;
    if Pos('*  PROGRAM:',FLines[I])=1 then
    begin FLines[I]:='*  PROGRAM:      '+ProgramName; Break; end;
  end;
end;

procedure TFomDocument.LoadFromFile(const FileName: string);
begin
  FLines.Text:=ReadFomFile(FileName,feAuto);
end;

procedure TFomDocument.SaveToFile(const FileName: string);
var Bytes: RawByteString; Stream: TFileStream;
begin
  Bytes:=EncodeFom(FLines.Text,FSaveEncoding);
  Stream:=TFileStream.Create(FileName,fmCreate);
  try
    if Length(Bytes)>0 then Stream.WriteBuffer(Bytes[1],Length(Bytes));
  finally Stream.Free; end;
end;

function TFomDocument.PageCount: Integer;
var I, Count: Integer; Pending: Boolean;
begin
  Count := 0; Pending := False;
  for I := 0 to FLines.Count-1 do
    if CommandKind(FLines[I]) = 'E' then
    begin Inc(Count); Pending := False; end
    else if Trim(FLines[I]) <> '' then Pending := True;
  if Pending then Inc(Count);
  if Count = 0 then Count := 1;
  Result := Count;
end;

function TFomDocument.PageOfLine(Index: Integer): Integer;
var I: Integer;
begin
  Result := 1;
  for I := 0 to Index-1 do
    if CommandKind(FLines[I]) = 'E' then Inc(Result);
end;

procedure TFomDocument.PageLines(Page: Integer; Output: TStrings);
var I, P: Integer;
begin
  Output.Clear; P := 1;
  for I := 0 to FLines.Count-1 do
    if CommandKind(FLines[I]) = 'E' then Inc(P)
    else if P = Page then Output.Add(FLines[I]);
end;

procedure TFomDocument.Paper(out Width, Height, Top, Left: Integer);
var I: Integer; F: TStringList; HasP, HasM: Boolean; K: string;
begin
  Width := 2100; Height := 2970; Top := 0; Left := 0;
  HasP := False; HasM := False;
  F := TStringList.Create;
  try
    for I := 0 to FLines.Count-1 do
    begin
      K := CommandKind(FLines[I]);
      if ((K='P') and not HasP) or ((K='M') and not HasM) then
      begin
        SplitCommand(FLines[I], F);
        if F.Count >= 2 then
          if K='P' then
          begin
            Width := StrToIntDef(F[0],2100); Height := StrToIntDef(F[1],2970);
            HasP := True;
          end
          else
          begin
            Top := StrToIntDef(F[0],0); Left := StrToIntDef(F[1],0); HasM := True;
          end;
      end;
    end;
  finally F.Free; end;
end;

function TFomDocument.Bounds(Index: Integer): TRect;
var F: TStringList; K: string; X,Y,W,H,Temp: Integer;
begin
  Result := Rect(0,0,0,0);
  if (Index<0) or (Index>=FLines.Count) then Exit;
  K := CommandKind(FLines[Index]);
  if not IsDrawing(K) then Exit;
  F := TStringList.Create;
  try
    SplitCommand(FLines[Index],F);
    while F.Count < 13 do F.Add('');
    X:=StrToIntDef(F[0],0); Y:=StrToIntDef(F[1],0); W:=600; H:=65;
    if (K='X') or (K='V') or (K='VH') then W:=StrToIntDef(F[2],600);
    if (K='V') or (K='VH') then H:=StrToIntDef(F[3],200);
    if (K='B') or (K='R') or (K='F') or (K='C') or (K='I') or (K='L') then
    begin W:=StrToIntDef(F[2],X)-X; H:=StrToIntDef(F[3],Y)-Y; end;
    if K='Z' then
    begin X:=StrToIntDef(F[1],0); Y:=StrToIntDef(F[2],0); W:=StrToIntDef(F[4],700); H:=StrToIntDef(F[3],150); end;
    if K='A' then
    begin X:=StrToIntDef(F[1],0); Temp:=StrToIntDef(F[4],6); if Temp<>8 then Temp:=6;
      Y:=Round(StrToIntDef(F[0],0)*254/Temp); W:=StrToIntDef(F[2],600); end;
    if K='T' then
    begin H:=Round(StrToIntDef(F[4],12)*254/72); W:=UTF8Length(F[2])*H div 2; end;
    if W=0 then W:=10;
    if H=0 then H:=10;
    Result:=Rect(X,Y,X+W,Y+H);
    if Result.Right<Result.Left then begin Temp:=Result.Right; Result.Right:=Result.Left; Result.Left:=Temp; end;
    if Result.Bottom<Result.Top then begin Temp:=Result.Bottom; Result.Bottom:=Result.Top; Result.Top:=Temp; end;
  finally F.Free; end;
end;

function TFomDocument.MoveLine(Index, DX, DY: Integer): Boolean;
var F: TStringList; K: string;
  procedure Shift(Field, Delta: Integer);
  begin F[Field]:=IntToStr(StrToInt(F[Field])+Delta); end;
begin
  Result:=False;
  if (Index<0) or (Index>=FLines.Count) then Exit;
  K:=CommandKind(FLines[Index]);
  if not IsDrawing(K) or (K='A') then Exit;
  F:=TStringList.Create;
  try
    SplitCommand(FLines[Index],F);
    if K='Z' then begin Shift(1,DX); Shift(2,DY); end
    else begin
      Shift(0,DX); Shift(1,DY);
      if (K='B') or (K='R') or (K='F') or (K='C') or (K='I') or (K='L') then
      begin Shift(2,DX); Shift(3,DY); end;
    end;
    FLines[Index]:=JoinCommand(K,F); Result:=True;
  finally F.Free; end;
end;

procedure TFomDocument.Validate(Errors: TStrings; const BaseFolder: string);
var F, Names: TStringList; I,J,N,V: Integer; K,S,Name: string;
  procedure Problem(const MessageText: string);
  begin Errors.Add(Format('Line %d: %s',[I+1,MessageText])); end;
  function NumericField(const Field: string): Boolean;
  begin
    Result:=(Field<>'Text') and (Field<>'Font') and (Field<>'Style') and
      (Field<>'Align') and (Field<>'Align H') and (Field<>'Align V') and
      (Field<>'Image file') and (Field<>'Barcode type') and (Field<>'Data');
  end;
begin
  Errors.Clear; F:=TStringList.Create; Names:=TStringList.Create;
  try
    for I:=0 to FLines.Count-1 do
    begin
      S:=FLines[I]; K:=CommandKind(S);
      if (S<>TrimLeft(S)) and (FieldNames(CommandKind(TrimLeft(S)))<>'') then
      begin Problem('Commands must start at column 1.'); Continue; end;
      if (K='') or (K='*') then Continue;
      if K='E' then
      begin
        if (S<>'E') and (S<>'E;') then Problem('Invalid page break. Use E.');
        Continue;
      end;
      if FieldNames(K)='' then Continue; // Preserve unknown legacy lines verbatim.
      // D7 DelimitedText also splits spaces: field labels must be split manually.
      SplitCommand('Q'+FieldNames(K)+';',Names);
      SplitCommand(S,F);
      if (F.Count<RequiredFields(K)) or (F.Count>Names.Count) then
      begin Problem(Format('%s expects %d..%d fields, found %d.',[K,RequiredFields(K),Names.Count,F.Count])); Continue; end;
      CompleteFields(K,F);
      for J:=0 to F.Count-1 do
      begin
        Name:=Names[J];
        if NumericField(Name) then
        begin
          if not TryStrToInt(F[J],V) then begin Problem(Name+' must be an integer.'); Continue; end;
          if (V < -32767) or (V > 32767) then Problem(Name+' is outside editor range (-32767..32767).');
          if (Name='Pen style') and ((V<0) or (V>6)) then Problem('Pen style must be 0..6.');
          if (Name='Fill style') and ((V<0) or (V>7)) then Problem('Fill style must be 0..7.');
          if (Name='Color') or (Name='Fill color') then
            if (V<0) or (V>35) then Problem('Palette color must be 0..35.');
          if (Name='Points') and ((V<0) or (V>144)) then Problem('Font points must be 0..144 (0 = 12pt).');
          if (Name='Paper width') or (Name='Paper height') then
            if (V<100) or (V>10000) then Problem('Editor paper size must be 10..1000 mm.');
          if (Name='Lines per inch') and (V<>6) and (V<>8) then Problem('Lines per inch must be 6 or 8.');
        end
        else
        begin
          if (Name='Align') or (Name='Align H') or (Name='Align V') or (Name='Style') then
            F[J]:=AnsiUpperCase(F[J]);
          if (Name='Align') or (Name='Align H') then
            if (F[J]<>'') and (F[J]<>'L') and (F[J]<>'C') and (F[J]<>'R') then Problem('Horizontal align must be L, C or R.');
          if Name='Align V' then
            if (F[J]<>'') and (F[J]<>'T') and (F[J]<>'C') and (F[J]<>'B') then Problem('Vertical align must be T, C or B.');
          if Name='Style' then
            if Pos('|'+F[J]+'|','||B|I|U|S|BI|BU|BS|IU|IS|BIU|BIS|')=0 then Problem('Unsupported font style.');
          if Name='Image file' then
          begin
            S:=F[J]; if not FilenameIsAbsolute(S) then S:=ExpandFileName(IncludeTrailingPathDelimiter(BaseFolder)+S);
            if (F[J]='') or not FileExists(S) then Problem('Image file was not found.');
            if not SameText(ExtractFileExt(S),'.bmp') and not SameText(ExtractFileExt(S),'.png') then Problem('Use a BMP or PNG image file.');
          end;
        end;
      end;
      if K='Z' then
      begin
        S:=AnsiUpperCase(F[0]);
        if (S<>'ITF') and (S<>'CODE39') and (S<>'NW7') then Problem('Barcode type must be ITF, CODE39 or NW7.');
        if F[5]='' then Problem('Barcode data is empty.');
        if StrToIntDef(F[6],-1)<>0 then Problem('Rotated barcodes are not supported by the editor.');
        if (StrToIntDef(F[3],0)<=0) or (StrToIntDef(F[4],0)<=0) then Problem('Barcode width and height must be positive.');
        if (S='ITF') and Odd(Length(F[5])) then Problem('Use an even number of ITF digits.');
        if (S='NW7') and (F[5]<>'') then
          if (Pos(UpCase(F[5][1]),'ABCD')=0) or (Pos(UpCase(F[5][Length(F[5])]),'ABCD')=0) then
            Problem('NW7 needs A, B, C or D at both ends.');
        for J:=1 to Length(F[5]) do
        begin
          N:=Ord(UpCase(F[5][J]));
          if (S='ITF') and ((N<48) or (N>57)) then Problem('ITF accepts digits only.');
          if (S='CODE39') and (Pos(Chr(N),'0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ-. *$/+%')=0) then Problem('Unsupported CODE39 character.');
          if (S='NW7') and (Pos(Chr(N),'0123456789-$:/.+ABCD')=0) then Problem('Unsupported NW7 character.');
        end;
      end;
    end;
  finally Names.Free; F.Free; end;
end;

end.
