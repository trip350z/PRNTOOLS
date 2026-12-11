unit PT_IMAGEOUT;


interface

uses SysUtils, Windows, Classes, Graphics, Dialogs,  Printers,
		 PT_VDBPrn;

const
	itf:array[0..9] of integer = ($06,$11,$09,$18,$05,$14,$0c,$03,$12,$0a);
	code39s:string = '0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ-. *$/+%';
  code39:array[1..44] of integer = ($034,$121,$061,$160,$031,$130,$070,$025,$124,$064,
																		$109,$049,$148,$019,$118,$058,$00D,$10C,$04C,$01C,$103,$043,$142,
																		$013,$112,$052,$007,$106,$046,$016,$181,$0C1,$1C0,$091,$190,$0D0,
																		$085,$184,$0C4,$094,$0A8,$0A2,$08A,$02A);
	nw7s:string = '0123456789-$:/.+ABCD';
  nw7:array[1..20] of integer = ($03,$06,$09,$60,$12,$42,$21,$24,$30,$48,
  															 $0C,$18,$45,$51,$54,$15,$1A,$29,$0B,$0E);

function IntToColor(ColorNo: Integer): TColor;

function IntToColor2(ColorNo: String; Def: integer): TColor;

function ImageOutPut(var fp: TextFile; OutPutCanvas: TCanvas;
                                XPixel, YPixel: Real; Zoom: Integer): Boolean;
procedure PrintBitmap(OutPutCanvas: TCanvas;
                                       X, Y, X2, Y2: Integer; Bitmap: TBitmap);
procedure PaperSize(PaperNo: Integer; var XLen, YLen: Integer);

procedure GetUsersPaperSize(var fp: TextFile);

procedure GetUsersMargin(var fp: TextFile);

{32bit new}
procedure GetUsersCutMargin(var fp: TextFile);

function SkipToCurrent(var fp: TextFile; APage: integer; Cyclic: Boolean): Boolean;

function GetFile(var fp: TextFile; Fname: string): Boolean;

procedure CountFormPages;

function CountDataPages(fname: string): Integer;

type
  TPaperStatus = (Preset, UserDefined, SystemDefault);
var
  PaperStatus: TPaperStatus;
  UXLen, UYLen: Integer;
  MTop, MLeft: Integer; {ﾏｰｼﾞﾝ}
  UXDropLen, UYDropLen: Integer; {印刷時に指定された長さ分だけデータを移動}
  IsDropLen: Boolean; {データ移動の指定があるか}
  HasMSet: Boolean;     {ﾏｰｼﾞﾝ指定がFOMにあるか}
  FormPageNo, CFormPageNo: Integer;
  SJISFontsList, SymbolFontsList, OEMFontsList, EastFontsList:TStringList;
  NewCharSet:Integer;
  VDB7Prn:TVDBPrint;

implementation

uses
  PT_Imagedsp, PT_PrintOut, PT_D7Compat, PT_PngImage;

var
  StrPos: Integer;
  StrPos1: Integer;
	lftext:tlogfont;
  hfnew,hfold:hfont;

{*****************************************************************************}
{
{  バーコード印字 ITF
{
{*****************************************************************************}
procedure ITF_barset(OutPutCanvas: TCanvas; x,y,o,w,h:integer;s:string);
var i, j:integer;
		c1,c2:integer;
    t:trect;
    ww:integer;
    dx0,dx1,dx2,dy0,dy1,dy2:integer;
    d:double;
begin
  if s = '' then
    raise EConvertError.Create('ITF data is empty.');
  for i := 1 to Length(s) do
    if not (s[i] in ['0'..'9']) then
      raise EConvertError.Create('ITF accepts digits only.');
	if (length(s) and 1)<>0 then s := s + '0';
  d := 8.5 +length(s)*8.0;	// 細バーを１とした時の幅
  d := w / d;               // 細バーのドット数
  w := trunc(d + 0.5);			// 細バーのドット数
  ww := trunc(w * 2.5);			// 太バーのドット数
  dx0 := 0; dx1 := 0; dx2 := 0; dy0 := 0; dy1 := 0; dy2 := 0;
	with OutPutCanvas do begin
  	Pen.Width := 0;
    Brush.Style := bsSolid;
    Brush.Color := clBlack;
    case o of
    	0: begin	// ０°
      	dx0 := w;
        dx1 := ww;
        dx2 := 0;
        dy0 := 0;
        dy1 := 0;
        dy2 := h;
      end;
      1: begin	// ９０°
      	dx0 := 0;
        dx1 := 0;
				dx2 := h;
        dy0 := -w;
        dy1 := -ww;
        dy2 := 0;
      end;
      2: begin	// １８０°
      	dx0 := -w;
        dx1 := -ww;
        dx2 := 0;
        dy0 := 0;
        dy1 := 0;
        dy2 := -h;
      end;
      3: begin	// ２７０°
      	dx0 := 0;
        dx1 := 0;
        dx2 := -h;
        dy0 := w;
        dy1 := ww;
        dy2 := 0;
      end;
    end;

    // Start : 細バー　マーク
  	Pen.Color := clBlack; Brush.Color := clBlack;
    t.Left := x; t.Right := x + dx0 + dx2; t.Top := y; t.Bottom := y + dy0 + dy2;
    FillRect(t);
    inc(x,dx0);
    inc(y,dy0);

    // Start : 細バー　スペース
  	Pen.Color := clWhite; Brush.Color := clWhite;
    t.Left := x; t.Right := x + dx0 + dx2; t.Top := y; t.Bottom := y + dy0 + dy2;
    FillRect(t);
    inc(x,dx0);
    inc(y,dy0);

    // Start : 細バー　マーク
  	Pen.Color := clBlack; Brush.Color := clBlack;
    t.Left := x; t.Right := x + dx0 + dx2; t.Top := y; t.Bottom := y + dy0 + dy2;
    FillRect(t);
    inc(x,dx0);
    inc(y,dy0);

    // Start : 細バー　スペース
  	Pen.Color := clWhite; Brush.Color := clWhite;
    t.Left := x; t.Right := x + dx0 + dx2; t.Top := y; t.Bottom := y + dy0 + dy2;
    FillRect(t);
    inc(x,dx0);
    inc(y,dy0);

    i := 1;
    while i<=length(s) do begin
      c1 := ord(s[i]) and $f;
      inc(i);
      c2 := ord(s[i]) and $f;
      inc(i);
      j := $10;
      while j>0 do begin
		  	Pen.Color := clBlack; Brush.Color := clBlack;
        if (itf[c1] and j)=0 then begin
			    t.Left := x; t.Right := x + dx0 + dx2; t.Top := y; t.Bottom := y + dy0 + dy2;
          FillRect(t);
          inc(x,dx0);
          inc(y,dy0);
        end else begin
			    t.Left := x; t.Right := x + dx1 + dx2; t.Top := y; t.Bottom := y + dy1 + dy2;
          FillRect(t);
          inc(x,dx1);
          inc(y,dy1);
        end;
		  	Pen.Color := clWhite; Brush.Color := clWhite;
        if (itf[c2] and j)=0 then begin
			    t.Left := x; t.Right := x + dx0 + dx2; t.Top := y; t.Bottom := y + dy0 + dy2;
          FillRect(t);
          inc(x,dx0);
          inc(y,dy0);
        end else begin
			    t.Left := x; t.Right := x + dx1 + dx2; t.Top := y; t.Bottom := y + dy1 + dy2;
          FillRect(t);
          inc(x,dx1);
          inc(y,dy1);
        end;
        j := j shr 1;
      end;
    end;
    // Stop : 太バー マーク
  	Pen.Color := clBlack; Brush.Color := clBlack;
    t.Left := x; t.Right := x + dx1 + dx2; t.Top := y; t.Bottom := y + dy1 + dy2;
    FillRect(t);
    inc(x,dx1);
    inc(y,dy1);

    // Stop : 細バー スペース
  	Pen.Color := clWhite; Brush.Color := clWhite;
    t.Left := x; t.Right := x + dx0 + dx2; t.Top := y; t.Bottom := y + dy0 + dy2;
    FillRect(t);
    inc(x,dx0);
    inc(y,dy0);

    // Stop : 細バー マーク
  	Pen.Color := clBlack; Brush.Color := clBlack;
    t.Left := x; t.Right := x + dx0 + dx2; t.Top := y; t.Bottom := y + dy0 + dy2;
    FillRect(t);
  end;
end;

{*****************************************************************************}
{
{  バーコード印字 CODE39
{
{*****************************************************************************}
procedure CODE39_barset(OutPutCanvas: TCanvas; x,y,o,w,h:integer;s:string);
var i, j:integer;
		c1:integer;
    t:trect;
    ww:integer;
    dx0,dx1,dx2,dy0,dy1,dy2:integer;
    d:double;
begin
  s := uppercase(s);
  if s = '' then
    raise EConvertError.Create('CODE39_barset data is empty.');
  for i := 1 to Length(s) do
    if Pos(s[i], code39s) = 0 then
      raise EConvertError.Create('CODE39_barset contains an unsupported character.');
	if s[1]<>'*' then s := '*' + s;
  if s[length(s)]<>'*' then s := s + '*';

  d := length(s)*14.5-1;			// 細バーを１とした時の幅
  d := w / d;               // 細バーのドット数
  w := trunc(d + 0.5);			// 細バーのドット数
  ww := trunc(w * 2.5);			// 太バーのドット数
  dx0 := 0; dx1 := 0; dx2 := 0; dy0 := 0; dy1 := 0; dy2 := 0;
	with OutPutCanvas do begin
  	Pen.Width := 0;
    Brush.Style := bsSolid;
    Brush.Color := clBlack;
    case o of
    	0: begin	// ０°
      	dx0 := w;
        dx1 := ww;
        dx2 := 0;
        dy0 := 0;
        dy1 := 0;
        dy2 := h;
      end;
      1: begin	// ９０°
      	dx0 := 0;
        dx1 := 0;
				dx2 := h;
        dy0 := -w;
        dy1 := -ww;
        dy2 := 0;
      end;
      2: begin	// １８０°
      	dx0 := -w;
        dx1 := -ww;
        dx2 := 0;
        dy0 := 0;
        dy1 := 0;
        dy2 := -h;
      end;
      3: begin	// ２７０°
      	dx0 := 0;
        dx1 := 0;
        dx2 := -h;
        dy0 := w;
        dy1 := ww;
        dy2 := 0;
      end;
    end;

    i := 1;
    while i<=length(s) do begin
      c1 := pos(s[i],code39s);
      inc(i);
      if c1>0 then begin
        j := $100;
        while j>0 do begin
          Pen.Color := clBlack; Brush.Color := clBlack;
          if (code39[c1] and j)=0 then begin
            t.Left := x; t.Right := x + dx0 + dx2; t.Top := y; t.Bottom := y + dy0 + dy2;
            FillRect(t);
            inc(x,dx0);
            inc(y,dy0);
          end else begin
            t.Left := x; t.Right := x + dx1 + dx2; t.Top := y; t.Bottom := y + dy1 + dy2;
            FillRect(t);
            inc(x,dx1);
            inc(y,dy1);
          end;
          Pen.Color := clWhite; Brush.Color := clWhite;
          j := j shr 1;
          if (code39[c1] and j)=0 then begin
            t.Left := x; t.Right := x + dx0 + dx2; t.Top := y; t.Bottom := y + dy0 + dy2;
            FillRect(t);
            inc(x,dx0);
            inc(y,dy0);
          end else begin
            t.Left := x; t.Right := x + dx1 + dx2; t.Top := y; t.Bottom := y + dy1 + dy2;
            FillRect(t);
            inc(x,dx1);
            inc(y,dy1);
          end;
          j := j shr 1;
        end;
      end;
    end;
  	Pen.Color := clBlack; Brush.Color := clBlack;
  end;
end;

{*****************************************************************************}
{
{  バーコード印字 NW7
{
{*****************************************************************************}
procedure NW7_barset(OutPutCanvas: TCanvas; x,y,o,w,h:integer;s:string);
var i, j:integer;
		c1:integer;
    t:trect;
    ww:integer;
    dx0,dx1,dx2,dy0,dy1,dy2:integer;
    d:double;
    s1:string;
begin
  s := uppercase(s);
  if s = '' then
    raise EConvertError.Create('NW7_barset data is empty.');
  for i := 1 to Length(s) do
    if Pos(s[i], nw7s) = 0 then
      raise EConvertError.Create('NW7_barset contains an unsupported character.');
  i := 1;
  s1 := '';
  d := length(s)*8;
  while i<=length(s) do begin
    c1 := pos(s[i],nw7s);
    if c1>0 then begin
			j := nw7[c1];
      while j<>0 do begin
      	if (j and 1)<>0 then d := d + 1.5;
        j := j shr 1;
      end;
    end;
  	inc(i);
  end;
  d := w / d;               // 細バーのドット数
  w := trunc(d + 0.5);			// 細バーのドット数
  ww := trunc(w * 2.5);			// 太バーのドット数
  dx0 := 0; dx1 := 0; dx2 := 0; dy0 := 0; dy1 := 0; dy2 := 0;
	with OutPutCanvas do begin
  	Pen.Width := 0;
    Brush.Style := bsSolid;
    Brush.Color := clBlack;
    case o of
    	0: begin	// ０°
      	dx0 := w;
        dx1 := ww;
        dx2 := 0;
        dy0 := 0;
        dy1 := 0;
        dy2 := h;
      end;
      1: begin	// ９０°
      	dx0 := 0;
        dx1 := 0;
				dx2 := h;
        dy0 := -w;
        dy1 := -ww;
        dy2 := 0;
      end;
      2: begin	// １８０°
      	dx0 := -w;
        dx1 := -ww;
        dx2 := 0;
        dy0 := 0;
        dy1 := 0;
        dy2 := -h;
      end;
      3: begin	// ２７０°
      	dx0 := 0;
        dx1 := 0;
        dx2 := -h;
        dy0 := w;
        dy1 := ww;
        dy2 := 0;
      end;
    end;

    i := 1;
    while i<=length(s) do begin
      c1 := pos(s[i],nw7s);
      inc(i);
      if c1>0 then begin
        j := $40;
        while j>0 do begin
          Pen.Color := clBlack; Brush.Color := clBlack;
          if (nw7[c1] and j)=0 then begin
            t.Left := x; t.Right := x + dx0 + dx2; t.Top := y; t.Bottom := y + dy0 + dy2;
            FillRect(t);
            inc(x,dx0);
            inc(y,dy0);
          end else begin
            t.Left := x; t.Right := x + dx1 + dx2; t.Top := y; t.Bottom := y + dy1 + dy2;
            FillRect(t);
            inc(x,dx1);
            inc(y,dy1);
          end;
          Pen.Color := clWhite; Brush.Color := clWhite;
          j := j shr 1;
          if (nw7[c1] and j)=0 then begin
            t.Left := x; t.Right := x + dx0 + dx2; t.Top := y; t.Bottom := y + dy0 + dy2;
            FillRect(t);
            inc(x,dx0);
            inc(y,dy0);
          end else begin
            t.Left := x; t.Right := x + dx1 + dx2; t.Top := y; t.Bottom := y + dy1 + dy2;
            FillRect(t);
            inc(x,dx1);
            inc(y,dy1);
          end;
          j := j shr 1;
        end;
      end;
    end;
  	Pen.Color := clBlack; Brush.Color := clBlack;
  end;
end;

{*****************************************************************************}
{
{  用紙の大きさ取得                                       PaperSize
{
{*****************************************************************************}
procedure PaperSize(PaperNo: Integer; var XLen, YLen: Integer);
{var
  X, Y: Integer;}
begin
  PaperStatus := Preset;
  XLen := 0;
  YLen := 0;
  case PaperNo of
   8: begin                          { A3 }
       XLen := 297;
       YLen := 420;
      end;
   9: begin                          { A4 }
       XLen := 210;
       YLen := 297;
      end;
  11: begin                          { A5 }
       XLen := 148;
       YLen := 210;
      end;
  12: begin                          { B4 }
       XLen := 250;
       YLen := 354;
      end;
  13: begin                          { B5 }
       XLen := 182;
       YLen := 257;
      end;
  16: begin			     { 10 x 14 inch }
       XLen := 254;
       YLen := 356;
      end;
  17: begin			     { 11 x 17 inch }
       XLen := 280;
       YLen := 432;
      end;
  44: begin			     { 9 x 11 inch }
       XLen := 229;
       YLen := 280;
      end;
  45: begin			     { 10 x 11 inch }
       XLen := 254;
       YLen := 280;
      end;
  46: begin			     { 15 x 11 inch }
       XLen := 381;
       YLen := 280;
      end;
  90: begin			     { 12 x 11 inch }
       XLen := 305;
       YLen := 280;
      end;
 256: begin			     { ﾕｰｻﾞｰ定義ｻｲｽﾞ }
       if ((UXLen > 0) and (UYLen > 0)) then
          begin
               PaperStatus := UserDefined;
               XLen := UXLen div 10;
               YLen := UYLen div 10;
          end
          else
              PaperStatus := SystemDefault;
      end;
  else
    PaperStatus := SystemDefault;
  end;
end;

{****************************************************************************}
{
{       ﾊﾟﾗﾒｰﾀ切り分け
{
{****************************************************************************}
function StrTok(str: string; dem: string): string;
var
  First: Integer;
begin
  if (StrPos < 1) or (StrPos > Length(str)) then
  begin
    Result := '';
    Exit;
  end;
  First := StrPos;
  while StrPos <= Length(str) do
  begin
    if Copy(str, StrPos, 1) = dem then
      Break;
    Inc(StrPos);
  end;
  Result := Copy(str, First, StrPos - First);
  if StrPos <= Length(str) then
    Inc(StrPos);
end;

function StrTok2(str: AnsiString; dem: AnsiString): AnsiString;
var
  First: Integer;
begin
  if (StrPos1 < 1) or (StrPos1 > Length(str)) then
  begin
    Result := '';
    Exit;
  end;
  First := StrPos1;
  while StrPos1 <= Length(str) do
  begin
    if Copy(str, StrPos1, 1) = dem then
      Break;
    Inc(StrPos1);
  end;
  Result := Copy(str, First, StrPos1 - First);
  if StrPos1 <= Length(str) then
    Inc(StrPos1);
end;

{****************************************************************************}
{
{   ｶﾗｰ定数変換                                        IntToColor
{
{****************************************************************************}
function IntToColor(ColorNo: Integer): TColor;
begin
  case ColorNo of
     0: Result := clBlack;               { 黒色 }
     1: Result := clMaroon;              { 栗色 }
     2: Result := clGreen;               { 緑色 }
     3: Result := clOlive;               { 黄緑色 }
     4: Result := clNavy;                { 濃紺色 }
     5: Result := clPurple;              { 紫色 }
     6: Result := clTeal;                { 暗青緑色 }
     7: Result := clGray;                { 灰色 }
     8: Result := clSilver;              { 銀色 }
     9: Result := clRed;                 { 赤色 }
    10: Result := clLime;                { 濃緑色 }
    11: Result := clBlue;                { 青色 }
    12: Result := clFuchsia;             { 赤紫色 }
    13: Result := clAqua;                { 空色 }
    14: Result := clWhite;               { 白色 }
    15: Result := clYellow;              { 黄色 }
    16: Result := clBackground;          { Windowsの背景の色 }
    17: Result := clActiveCaption;       { ｱｸﾃｨﾌﾞｳｲﾝﾄﾞｳのﾀｲﾄﾙﾊﾞｰの色 }
    18: Result := clInactiveCaption;     { ｱｸﾃｨﾌﾞでないｳｲﾝﾄﾞｳのﾀｲﾄﾙﾊﾞｰの色 }
    19: Result := clMenu;                { メニューの背景色 }
    20: Result := clWindow;              { ｳｲﾝﾄﾞｳの背景色 }
    21: Result := clWindowFrame;         { ｳｲﾝﾄﾞｳ枠の色 }
    22: Result := clMenuText;            { ﾒﾆｭｰ上のﾃｷｽﾄの色 }
    23: Result := clWindowText;          { ｳｲﾄﾞｳ内のﾃｷｽﾄの色 }
    24: Result := clCaptionText;         { ｱｸﾃｨﾌﾞｳｲﾝﾄﾞｳのﾀｲﾄﾙﾊﾞｰ上のﾃｷｽﾄの色 }
    25: Result := clActiveBorder;        { ｱｸﾃｨﾌﾞｳｲﾝﾄﾞｳの境界色 }
    26: Result := clInactiveBorder;      { ｱｸﾃｨﾌﾞでないｳｲﾝﾄﾞｳの境界色 }
    27: Result := clAppWorkSpace;        { ｱﾌﾟﾘｹｰｼｮﾝ作業領域の色 }
    28: Result := clHighlight;           { 選択したﾃｷｽﾄの背景色 }
    29: Result := clHighlightText;       { 選択したﾃｷｽﾄの色 }
    30: Result := clBtnFace;             { ﾎﾞﾀﾝ面の色 }
    31: Result := clBtnShadow;           { ﾎﾞﾀﾝのｼｬﾄﾞｳｷｬｽﾄの色 }
    32: Result := clGrayText;            { 淡色表示されているﾃｷｽﾄの色 }
    33: Result := clBtnText;             { ﾎﾞﾀﾝのﾃｷｽﾄの色 }
    34: Result := clInactiveCaptionText; { 非ｱｸﾃｨﾌﾞｳｲﾝﾄﾞｳのﾀｲﾄﾙﾊﾞｰのﾃｷｽﾄの色 }
    35: Result := clBtnHighlight;        { ﾎﾞﾀﾝの強調表示の現在の色 }
  else
    Result := clBlack;
  end;
end;
function IntToColor2(ColorNo: String; Def: integer): TColor;
var
  CNo:   integer;
  Col:   string;
begin
  ColorNo := ColorNo + ':';
  StrPos1 := 1;
  CNo := StrToIntDef(StrTok2(AnsiString(ColorNo), ':'), Def);
  if CNo < 99 then begin
    case CNo of
      0: Result := clBlack; { 黒色 }
      1: Result := clMaroon; { 栗色 }
      2: Result := clGreen; { 緑色 }
      3: Result := clOlive; { 黄緑色 }
      4: Result := clNavy; { 濃紺色 }
      5: Result := clPurple; { 紫色 }
      6: Result := clTeal; { 暗青緑色 }
      7: Result := clGray; { 灰色 }
      8: Result := clSilver; { 銀色 }
      9: Result := clRed; { 赤色 }
      10: Result := clLime; { 濃緑色 }
      11: Result := clBlue; { 青色 }
      12: Result := clFuchsia; { 赤紫色 }
      13: Result := clAqua; { 空色 }
      14: Result := clWhite; { 白色 }
      15: Result := clYellow; { 黄色 }
      16: Result := clBackground; { Windowsの背景の色 }
      17: Result := clActiveCaption; { ｱｸﾃｨﾌﾞｳｲﾝﾄﾞｳのﾀｲﾄﾙﾊﾞｰの色 }
      18: Result := clInactiveCaption; { ｱｸﾃｨﾌﾞでないｳｲﾝﾄﾞｳのﾀｲﾄﾙﾊﾞｰの色 }
      19: Result := clMenu; { メニューの背景色 }
      20: Result := clWindow; { ｳｲﾝﾄﾞｳの背景色 }
      21: Result := clWindowFrame; { ｳｲﾝﾄﾞｳ枠の色 }
      22: Result := clMenuText; { ﾒﾆｭｰ上のﾃｷｽﾄの色 }
      23: Result := clWindowText; { ｳｲﾄﾞｳ内のﾃｷｽﾄの色 }
      24: Result := clCaptionText; { ｱｸﾃｨﾌﾞｳｲﾝﾄﾞｳのﾀｲﾄﾙﾊﾞｰ上のﾃｷｽﾄの色 }
      25: Result := clActiveBorder; { ｱｸﾃｨﾌﾞｳｲﾝﾄﾞｳの境界色 }
      26: Result := clInactiveBorder; { ｱｸﾃｨﾌﾞでないｳｲﾝﾄﾞｳの境界色 }
      27: Result := clAppWorkSpace; { ｱﾌﾟﾘｹｰｼｮﾝ作業領域の色 }
      28: Result := clHighlight; { 選択したﾃｷｽﾄの背景色 }
      29: Result := clHighlightText; { 選択したﾃｷｽﾄの色 }
      30: Result := clBtnFace; { ﾎﾞﾀﾝ面の色 }
      31: Result := clBtnShadow; { ﾎﾞﾀﾝのｼｬﾄﾞｳｷｬｽﾄの色 }
      32: Result := clGrayText; { 淡色表示されているﾃｷｽﾄの色 }
      33: Result := clBtnText; { ﾎﾞﾀﾝのﾃｷｽﾄの色 }
      34: Result := clInactiveCaptionText; { 非ｱｸﾃｨﾌﾞｳｲﾝﾄﾞｳのﾀｲﾄﾙﾊﾞｰのﾃｷｽﾄの色 }
      35: Result := clBtnHighlight; { ﾎﾞﾀﾝの強調表示の現在の色 }
    else
      Result := clBlack;
    end;
  end else begin
    StrPos1 := 1;
    Col := StrTok2(AnsiString(ColorNo), ':');
    Result := StrToIntDef('$00'+Col, IntToColor(Def));
  end;
end;

{****************************************************************************}
{
{       現在のﾍﾟｰｼﾞへｽｷｯﾌﾟする
{
{****************************************************************************}
function SkipToCurrent(var fp: TextFile; APage: Integer;
  Cyclic: Boolean): Boolean;
var
  Line: string;
  Page: Integer;
begin
  Result := False;
  if APage < 1 then
    Exit;
  Page := 1;
  while Page < APage do
  begin
    if Eof(fp) then
    begin
      if not Cyclic then
        Exit;
      Reset(fp);
      if Eof(fp) then
        Exit;
    end;
    Readln(fp, Line);
    if SameText(Copy(Line, 1, 1), 'E') then
      Inc(Page)
    else if Eof(fp) then
    begin
      if not Cyclic then
        Exit;
      Inc(Page);
      Reset(fp);
    end;
  end;
  if Eof(fp) and Cyclic then
    Reset(fp);
  Result := not Eof(fp);
end;

function CountDataPages(fname: string): Integer;
var
  Line: string;
  fp: TextFile;
  PendingPage: Boolean;
begin
  Result := 0;
  PendingPage := False;
  if fname = '' then
  begin
    Result := 1;
    Exit;
  end;
  AssignFile(fp, fname);
  Reset(fp);
  try
    while not Eof(fp) do
    begin
      Readln(fp, Line);
      if SameText(Copy(Line, 1, 1), 'E') then
      begin
        Inc(Result);
        PendingPage := False;
      end
      else if Trim(Line) <> '' then
        PendingPage := True;
    end;
    if PendingPage then
      Inc(Result);
    if Result = 0 then
      Result := 1;
  finally
    CloseFile(fp);
  end;
end;

procedure CountFormPages;
var
  p1, p2: Integer;
begin
  p1 := CountDataPages(FormatFileName);
  p2 := CountDataPages(DataFileName);
  if (p2 > p1) then begin { ﾃﾞｰﾀのほうが多くて...}
     if ((p2 mod p1) > 0) then { ﾌｫｰﾑのﾍﾟｰｼﾞが余るなら...}
        p1 := p2 + (p1 - (p2 mod p1)) {余るﾍﾟｰｼﾞを出力する}
     else
        p1 := p2;
  end;
  FormPageNo := p1;
  CFormPageNo := 1;
end;

{*****************************************************************************}
{
{      ｲﾒｰｼﾞ出力
{
{*****************************************************************************}
function ImageOutPut(var fp: TextFile; OutPutCanvas: TCanvas;
                                  XPixel, YPixel: Real; Zoom: Integer): Boolean;
var
  s, Str, Mode, TextStr, FontName, FontStyle : String;
  I, J, X, Y, X2, Y2, X3, Y3, FontSize, PenWidth, BStyle: Integer;
  PenStyle: TPenStyle;
  Bitmap: TBitmap;
  BitmapFile: string;
  Color, BColor: TColor;
  Rec: TRect;
  BkColorClear, Pixel, LM, TM: Integer;
  Space: integer;
  CharBytes, CharCount, TextBlockHeight: Integer;
  LayoutW, LayoutH: String;
  W, H, L, PixelY: integer;
  LF: Double;
  LFSize: integer;
  LX, LY: integer;
	Rotate:Integer;
begin
  Result := TRUE;
  LM := Round(LeftMargin * XPixel);
  TM := Round(TopMargin * YPixel);


  with OutPutCanvas do begin
    SetMapMode(Handle, MM_ISOTROPIC);
    SetWindowExtEx(Handle, 10, 10, nil);
    SetViewportExtEx(Handle, Zoom, Zoom, nil);
    Font.Pitch := fpFixed;
    while (Eof(fp) = FALSE) do begin
      Readln(fp, str);
      {**エラー処理の追加 98/10/21}
      if Copy(str,length(str),1)<>';' then
         str:=str+';';
      {**追加終了}
      Mode :=  AnsiUpperCase(Copy(str, 1, 1));

      {*** 改頁 *************************************************************}
      if (Mode = 'E') then begin
          Result := FALSE;
        Exit;
      end;

      {*** ﾃｷｽﾄ *************************************************************}
      if (Mode = 'T') then begin
        StrPos := 2;
        if ((ScalPrintFom) and (OutPutCanvas = Printer.Canvas)) then begin
           X := Round(StrToIntDef(strtok(str, ';'),0) * XPixel)+1; { X 位置 }
           Y := Round(StrToIntDef(strtok(str, ';'),0) * YPixel)+1; { Y 位置 }
           end
        else
           begin
           X := Round(StrToIntDef(strtok(str, ';'),0) * XPixel)+1-UXDropLen; { X 位置 }
           Y := Round(StrToIntDef(strtok(str, ';'),0) * YPixel)+1-UYDropLen; { Y 位置 }
           end;
        TextStr := StrTok(str, ';');                            { 文字列 }
        if TextStr='' then continue;
        FontName := StrTok(str, ';');                           { ﾌｫﾝﾄ名前 }
        FontSize := StrToIntDef(strtok(str, ';'), 0);           { ﾌｫﾝﾄｻｲｽﾞ }
        FontStyle :=  AnsiUpperCase(strtok(str, ';'));          { ﾌｫﾝﾄｽﾀｲﾙ }
//        Color := IntToColor(StrToIntDef(strtok(str, ';'), 0));  { ｶﾗｰ }
        Color := IntToColor2(strtok(str, ';'), 0);  { ｶﾗｰ }
        BkColorClear := StrToIntDef(strtok(str, ';'), 0);       { ﾌﾞﾗｼ消去 }
        Rotate := StrToIntDef(strtok(str, ';'), 0);       { 回転 }

        if (OutPutCanvas = Printer.Canvas) then
          Pixel := GetDeviceCaps(Printer.Handle, LOGPIXELSX)
        else
          Pixel := Round(XPixel * 254);

        Font.Style := [];
        if (Length(FontStyle) > 0) then begin
          if (FontStyle = 'BIU') then  Font.Style := [fsBold, fsItalic,
                                                               fsUnderline];
          if (FontStyle = 'BIS') then  Font.Style := [fsBold, fsItalic,
                                                               fsStrikeOut];
          if (FontStyle = 'BI') then  Font.Style := [fsBold, fsItalic];
          if (FontStyle = 'IU') then  Font.Style := [fsItalic, fsUnderline];
          if (FontStyle = 'IS') then  Font.Style := [fsItalic, fsStrikeOut];
          if (FontStyle = 'BU') then  Font.Style := [fsBold, fsUnderline];
          if (FontStyle = 'BS') then  Font.Style := [fsBold, fsStrikeOut];
          if (FontStyle = 'B') then  Font.Style := [fsBold];
          if (FontStyle = 'I') then  Font.Style := [fsItalic];
          if (FontStyle = 'U') then  Font.Style := [fsUnderline];
          if (FontStyle = 'S') then  Font.Style := [fsStrikeOut];
        end;
        if (Length(FontName) > 0) then
          Font.Name := FontName
        else
          begin
             FontName :='ＭＳ 明朝';      //デフォルトフォント
             Font.Name := FontName;
          end;
        if FontSize=0 then
           FontSize:=12; //デフォルトの設定
        if (FontSize > 0) then
          Font.Height := -MulDiv(FontSize, Pixel, 72);
        Font.Color := Color;
        SetBkMode(Handle, TRANSPARENT);
        if (BkColorClear = 0) then begin
          Brush.Color := clWhite;
          Brush.Style := TBrushStyle(0);
        end;
        //Check Fonts Member
        if SJISFontsList.IndexOf(FontName)>=0 then
           NewCharSet:=SHIFTJIS_CHARSET
        else
           begin
             if SymbolFontsList.IndexOf(FontName)>=0 then
                NewCharSet:=SYMBOL_CHARSET
             else
                if EastFontsList.IndexOf(FontName)>=0 then
                   NewCharSet:=EASTEUROPE_CHARSET
                else
                   if OEMFontsList.IndexOf(FontName)>=0 then
                      NewCharSet:=OEM_CHARSET
                   else
                      NewCharSet:=ANSI_CHARSET;
           end;
        OutPutCanvas.Font.CharSet:=NewCharSet;
        if (Length(FontName) > 0) then
           Font.Name := FontName;
        if Rotate<>0 then begin
          getobject(font.handle,sizeof(tlogfont),@lftext);
          lftext.lfescapement := Rotate;
          lftext.lforientation:=lftext.lfescapement;
          hfnew:=createfontindirect(lftext);
          hfold:=selectobject(handle,hfnew);
          TextOut(X+LM, Y+TM,TextStr);
          selectobject(handle,hfold);
          deleteobject(hfnew);
        end else begin
	        TextOut(X+LM, Y+TM, TextStr);
        end;
//        TextOut(X+LM, Y+TM, TextStr);
        Font.Style := [];
        Font.Color := clBLack;
        SetBkMode(Handle, 0);
      end;

      {*** ﾗｲﾝ or ﾎﾞｯｸｽ ****************************************************}
      if ((Mode = 'L') or (Mode = 'B')) then begin
        StrPos := 2;
        if ((ScalPrintFom) and (OutPutCanvas = Printer.Canvas)) then begin
           X := Round(StrToIntDef(StrTok(str, ';'),0) * XPixel)+1;  { X1 位置 }
           Y := Round(StrToIntDef(StrTok(str, ';'),0) * YPixel)+1;  { Y1 位置 }
           X2 := Round(StrToIntDef(StrTok(str, ';'),0) * XPixel)+1; { X2 位置 }
           Y2 := Round(StrToIntDef(StrTok(str, ';'),0) * YPixel)+1; { Y2 位置 }
           end
        else begin
           X := Round(StrToIntDef(StrTok(str, ';'),0) * XPixel)+1-UXDropLen ;  { X1 位置 }
           Y := Round(StrToIntDef(StrTok(str, ';'),0) * YPixel)+1-UYDropLen;  { Y1 位置 }
           X2 := Round(StrToIntDef(StrTok(str, ';'),0) * XPixel)+1-UXDropLen; { X2 位置 }
           Y2 := Round(StrToIntDef(StrTok(str, ';'),0) * YPixel)+1-UYDropLen; { Y2 位置 }
           end;
        PenWidth := Round(StrToIntDef(StrTok(str, ';'),0) * XPixel);{ Pen幅 }
        PenStyle := TPenStyle(StrToIntDef(StrTok(str, ';'), 0)); { Penｽﾀｲﾙ }
//        Color := IntToColor(StrToIntDef(strtok(str, ';'), 0));   { ｶﾗｰ }
//        BColor := IntToColor(StrToIntDef(strtok(str, ';'), 14)); { ﾌﾞﾗｼｶﾗｰ }
        Color := IntToColor2(strtok(str, ';'), 0);   { ｶﾗｰ }
        BColor := IntToColor2(strtok(str, ';'), 14); { ﾌﾞﾗｼｶﾗｰ }
        BStyle := StrToIntDef(strtok(str, ';'), 0);              { ﾌﾞﾗｼｽﾀｲﾙ }

        Pen.Width := PenWidth;
        Pen.Style := PenStyle;
        Pen.Color := Color;

        if (Mode = 'L') then begin
               MoveTo(X+LM, Y+TM);
               LineTo(X2+LM, Y2+TM);
           end
        else begin
           Brush.Color := BColor;
           Brush.Style := TBrushStyle(BStyle);
        // Yamag 1998/02/21 Canon BJC でのカラーハッチング不正回避
           SetBkColor(Handle,ClWhite);
           SetBkMode(Handle,OPAQUE);
        // End
           Rectangle(X+LM, Y+TM, X2+LM, Y2+TM);
        end;
      end;

      {*** 角丸ﾎﾞｯｸｽ *******************************************************}
      if (Mode = 'R') then begin
        StrPos := 2;
        if ((ScalPrintFom) and (OutPutCanvas = Printer.Canvas)) then begin
           X := Round(StrToIntDef(StrTok(str, ';'),0) * XPixel)+1; { X1 位置 }
           Y := Round(StrToIntDef(StrTok(str, ';'),0) * YPixel)+1; { Y1 位置 }
           X2 := Round(StrToIntDef(StrTok(str, ';'),0) * XPixel)+1;{ X2 位置 }
           Y2 := Round(StrToIntDef(StrTok(str, ';'),0) * YPixel)+1;{ Y2 位置 }
           X3 := Round(StrToIntDef(StrTok(str, ';'),0) * XPixel)+1;{ 角幅 }
           Y3 := Round(StrToIntDef(StrTok(str, ';'),0) * YPixel)+1;{ 角高 }
           end
        else begin
           X := Round(StrToIntDef(StrTok(str, ';'),0) * XPixel)+1-UXDropLen; { X1 位置 }
           Y := Round(StrToIntDef(StrTok(str, ';'),0) * YPixel)+1-UYDropLen; { Y1 位置 }
           X2 := Round(StrToIntDef(StrTok(str, ';'),0) * XPixel)+1-UXDropLen;{ X2 位置 }
           Y2 := Round(StrToIntDef(StrTok(str, ';'),0) * YPixel)+1-UYDropLen;{ Y2 位置 }
           X3 := Round(StrToIntDef(StrTok(str, ';'),0) * XPixel)+1;{ 角幅 }
           Y3 := Round(StrToIntDef(StrTok(str, ';'),0) * YPixel)+1;{ 角高 }
           end;
        PenWidth := Round(StrToIntDef(StrTok(str, ';'),0) * XPixel); { Pen幅 }
        PenStyle := TPenStyle(StrToIntDef(StrTok(str, ';'), 0));{ Penｽﾀｲﾙ }
//        Color := IntToColor(StrToIntDef(strtok(str, ';'), 0));  { Penｶﾗｰ }
//        BColor := IntToColor(StrToIntDef(strtok(str, ';'), 0)); { ﾌﾞﾗｼｶﾗｰ }
        Color := IntToColor2(strtok(str, ';'), 0);  { Penｶﾗｰ }
        BColor := IntToColor2(strtok(str, ';'), 0); { ﾌﾞﾗｼｶﾗｰ }
        BStyle := StrToIntDef(strtok(str, ';'), 0);             { ﾌﾞﾗｼｽﾀｲﾙ }

        Pen.Width := PenWidth;
        Pen.Style := PenStyle;
        Pen.Color := Color;
        Brush.Color := BColor;
        Brush.Style := TBrushStyle(BStyle);
        // Canon BJC でのカラーハッチング不正回避
           SetBkColor(Handle,ClWhite);
           SetBkMode(Handle,OPAQUE);
        // End
        RoundRect(X+LM, Y+TM, X2+LM, Y2+TM, X3, Y3);
      end;

      {*** 塗りつぶし ******************************************************}
      if (Mode = 'F') then begin
        StrPos := 2;
        if ((ScalPrintFom) and (OutPutCanvas = Printer.Canvas)) then begin
           X := Round(StrToIntDef(StrTok(str, ';'),0) * XPixel)+1;  { X1 位置 }
           Y := Round(StrToIntDef(StrTok(str, ';'),0) * YPixel)+1;  { Y1 位置 }
           X2 := Round(StrToIntDef(StrTok(str, ';'), 0) * XPixel)+1;{ X2 位置 }
           Y2 := Round(StrToIntDef(StrTok(str, ';'), 0) * YPixel)+1;{ Y2 位置 }
           end
        else begin
           X := Round(StrToIntDef(StrTok(str, ';'),0) * XPixel)+1-UXDropLen;  { X1 位置 }
           Y := Round(StrToIntDef(StrTok(str, ';'),0) * YPixel)+1-UYDropLen;  { Y1 位置 }
           X2 := Round(StrToIntDef(StrTok(str, ';'), 0) * XPixel)+1-UXDropLen;{ X2 位置 }
           Y2 := Round(StrToIntDef(StrTok(str, ';'), 0) * YPixel)+1-UYDropLen;{ Y2 位置 }
           end;
//        Color := IntToColor(StrToIntDef(strtok(str, ';'), 0));   { ｶﾗｰ }
        Color := IntToColor2(strtok(str, ';'), 99);   { ｶﾗｰ }
//        Color := IntToColor2(strtok(str, ';'), 0);   { ｶﾗｰ }

        Brush.Color := Color;
        Rec := Rect(X + LM, Y + TM, X2 + LM, Y2 + TM);
        // Yamag 1998/02/21 Canon BJC でのカラーハッチング不正回避
           SetBkColor(Handle,ClWhite);
           SetBkMode(Handle,OPAQUE);
        // End
        FillRect(Rec);
      end;

      {*** ｻｰｸﾙ ************************************************************}
      if (Mode = 'C') then begin
        StrPos := 2;
        if ((ScalPrintFom) and (OutPutCanvas = Printer.Canvas)) then begin
           X := Round(StrToIntDef(StrTok(str, ';'),0) * XPixel)+1; { X1 位置 }
           Y := Round(StrToIntDef(StrTok(str, ';'),0) * YPixel)+1; { Y1 位置 }
           X2 := Round(StrToIntDef(StrTok(str, ';'),0) * XPixel)+1;{ X2 位置 }
           Y2 := Round(StrToIntDef(StrTok(str, ';'),0) * YPixel)+1;{ Y2 位置 }
           end
        else begin
           X := Round(StrToIntDef(StrTok(str, ';'),0) * XPixel)+1-UXDropLen; { X1 位置 }
           Y := Round(StrToIntDef(StrTok(str, ';'),0) * YPixel)+1-UYDropLen; { Y1 位置 }
           X2 := Round(StrToIntDef(StrTok(str, ';'),0) * XPixel)+1-UXDropLen;{ X2 位置 }
           Y2 := Round(StrToIntDef(StrTok(str, ';'),0) * YPixel)+1-UYDropLen;{ Y2 位置 }
           end;
        PenWidth := Round(StrToIntDef(StrTok(str, ';'),0) * XPixel); { Pen幅 }
        PenStyle := TPenStyle(StrToIntDef(StrTok(str, ';'), 0));{ Penｽﾀｲﾙ }
//        Color := IntToColor(StrToIntDef(strtok(str, ';'), 0));  { Penｶﾗｰ }
//        BColor := IntToColor(StrToIntDef(strtok(str, ';'), 0)); { ﾌﾞﾗｼｶﾗｰ }
        Color := IntToColor2(strtok(str, ';'), 0);  { Penｶﾗｰ }
        BColor := IntToColor2(strtok(str, ';'), 0); { ﾌﾞﾗｼｶﾗｰ }
        BStyle := StrToIntDef(strtok(str, ';'), 0);             { ﾌﾞﾗｼｽﾀｲﾙ }

        Pen.Width := PenWidth;
        Pen.Style := PenStyle;
        Pen.Color := Color;
        Brush.Color := BColor;
        Brush.Style := TBrushStyle(BStyle);
        // Yamag 1998/02/21 Canon BJC でのカラーハッチング不正回避
           SetBkColor(Handle,ClWhite);
           SetBkMode(Handle,OPAQUE);
        // End
        Ellipse(X+LM, Y+TM, X2+LM, Y2+TM);
      end;

      {*** ｲﾒｰｼﾞ *************************************************************}
      if (Mode = 'I') then begin
        StrPos := 2;
        if ((ScalPrintFom) and (OutPutCanvas = Printer.Canvas)) then begin
           X := Round(StrToIntDef(StrTok(str, ';'), 0) * XPixel)+1; { X1位置 }
           Y := Round(StrToIntDef(StrTok(str, ';'), 0) * YPixel)+1; { Y1位置 }
           X2 := Round(StrToIntDef(StrTok(str, ';'), 0) * XPixel)+1;{ X2位置指定 }
           Y2 := Round(StrToIntDef(StrTok(str, ';'), 0) * YPixel)+1;{ Y2位置指定 }
           end
        else begin
           X := Round(StrToIntDef(StrTok(str, ';'), 0) * XPixel)+1-UXDropLen; { X1位置 }
           Y := Round(StrToIntDef(StrTok(str, ';'), 0) * YPixel)+1-UYDropLen; { Y1位置 }
           X2 := Round(StrToIntDef(StrTok(str, ';'), 0) * XPixel)+1-UXDropLen;{ X2位置指定 }
           Y2 := Round(StrToIntDef(StrTok(str, ';'), 0) * YPixel)+1-UYDropLen;{ Y2位置指定 }
        end;
        BitmapFile := StrTok(str, ';');	                        { ﾋﾞｯﾄﾏﾌﾟﾌｧｲﾙ }

        if (FileExists(BitmapFile)) then begin
          Bitmap := TBitmap.Create;
          try
          LoadPrintImage(Bitmap,BitmapFile);
          if (OutPutCanvas = Printer.Canvas) then
             PrintBitmap(OutPutCanvas, X+LM, Y+TM, X2+LM, Y2+TM, Bitmap)
          else begin
            Rec := Rect(X+LM, Y+TM, X2+LM, Y2+TM);
            StretchDraw(Rec, Bitmap);
          end;
          finally
            Bitmap.Free;
          end;
        end else
          MessageDlg('"'+BitmapFile+'"が見つかりません!', mtError, [mbOK], 0);
      end;

      {*** レイアウトテキスト **************************************************}
      if (Mode = 'X') then begin
        StrPos := 2;
        if ((ScalPrintFom) and (OutPutCanvas = Printer.Canvas)) then begin
           X := Round(StrToIntDef(StrTok(str, ';'), 0) * XPixel)+1; { X1位置 }
           Y := Round(StrToIntDef(StrTok(str, ';'), 0) * YPixel)+1; { Y1位置 }
           W := Round(StrToIntDef(StrTok(str, ';'), 0) * XPixel)+1;{ 印字巾指定 }
           end
        else begin
           X := Round(StrToIntDef(StrTok(str, ';'), 0) * XPixel)+1-UXDropLen; { X1位置 }
           Y := Round(StrToIntDef(StrTok(str, ';'), 0) * YPixel)+1-UYDropLen; { Y1位置 }
           W := Round(StrToIntDef(StrTok(str, ';'), 0) * XPixel)+1-UXDropLen;{ 印字巾指定 }
           end;
        TextStr := StrTok(str, ';');                            { 文字列 }
        if TextStr='' then continue;
        LayoutW := AnsiUpperCase(strtok(str, ';'));              { 印字レイアウト }
        FontName := StrTok(str, ';');                           { ﾌｫﾝﾄ名前 }
        FontSize := StrToIntDef(strtok(str, ';'), 0);           { ﾌｫﾝﾄｻｲｽﾞ }
        FontStyle :=  AnsiUpperCase(strtok(str, ';'));          { ﾌｫﾝﾄｽﾀｲﾙ }
//        Color := IntToColor(StrToIntDef(strtok(str, ';'), 0));  { ｶﾗｰ }
        Color := IntToColor2(strtok(str, ';'), 0);  { ｶﾗｰ }
        BkColorClear := StrToIntDef(strtok(str, ';'), 0);       { ﾌﾞﾗｼ消去 }

        if (OutPutCanvas = Printer.Canvas) then
          Pixel := GetDeviceCaps(Printer.Handle, LOGPIXELSX)
        else
          Pixel := Round(XPixel * 254);

        Font.Style := [];
        if (Length(FontStyle) > 0) then begin
          if (FontStyle = 'BIU') then  Font.Style := [fsBold, fsItalic,
                                                               fsUnderline];
          if (FontStyle = 'BIS') then  Font.Style := [fsBold, fsItalic,
                                                               fsStrikeOut];
          if (FontStyle = 'BI') then  Font.Style := [fsBold, fsItalic];
          if (FontStyle = 'IU') then  Font.Style := [fsItalic, fsUnderline];
          if (FontStyle = 'IS') then  Font.Style := [fsItalic, fsStrikeOut];
          if (FontStyle = 'BU') then  Font.Style := [fsBold, fsUnderline];
          if (FontStyle = 'BS') then  Font.Style := [fsBold, fsStrikeOut];
          if (FontStyle = 'B') then  Font.Style := [fsBold];
          if (FontStyle = 'I') then  Font.Style := [fsItalic];
          if (FontStyle = 'U') then  Font.Style := [fsUnderline];
          if (FontStyle = 'S') then  Font.Style := [fsStrikeOut];
        end;
        if (Length(FontName) > 0) then
          Font.Name := FontName
        else
          begin
             FontName :='ＭＳ 明朝';      //デフォルトフォント
             Font.Name := FontName;
          end;
        if FontSize=0 then
           FontSize:=12; //デフォルトの設定
        if (FontSize > 0) then
          Font.Height := -MulDiv(FontSize, Pixel, 72);

        Font.Color := Color;
        SetBkMode(Handle, TRANSPARENT);
        if (BkColorClear = 0) then begin
          Brush.Color := clWhite;
          Brush.Style := TBrushStyle(0);
        end;
        //Check Fonts Member
        if SJISFontsList.IndexOf(FontName)>=0 then
           NewCharSet:=SHIFTJIS_CHARSET
        else
           begin
             if SymbolFontsList.IndexOf(FontName)>=0 then
                NewCharSet:=SYMBOL_CHARSET
             else
                if EastFontsList.IndexOf(FontName)>=0 then
                   NewCharSet:=EASTEUROPE_CHARSET
                else
                   if OEMFontsList.IndexOf(FontName)>=0 then
                      NewCharSet:=OEM_CHARSET
                   else
                      NewCharSet:=ANSI_CHARSET;
           end;
        OutPutCanvas.Font.CharSet:=NewCharSet;
        if (Length(FontName) > 0) then
           Font.Name := FontName;

        if (Length(LayoutW) > 0) then begin
          if (LayoutW = 'L') then begin
            TextOut(X+LM, Y+TM, TextStr);
          end;
          if (LayoutW = 'C') then begin
            TextOut(X+LM + ((W-TextWidth(TextStr)) div 2),
                    Y+TM, TextStr);
          end;
          if (LayoutW = 'R') then begin
            TextOut(X+LM + (W-TextWidth(TextStr)),
                    Y+TM, TextStr);
          end;
        end else begin
         TextOut(X+LM, Y+TM, TextStr);
        end;

        Font.Style := [];
        Font.Color := clBLack;
        SetBkMode(Handle, 0);
      end;

      {*** ライン出力テキスト ************************************************}
      if (Mode = 'A') then begin
        StrPos := 2;
        if ((ScalPrintFom) and (OutPutCanvas = Printer.Canvas)) then begin
           L := StrToIntDef(StrTok(str, ';'), 0);
//           X := Round(StrToIntDef(StrTok(str, ';'), 0) * XPixel)+1; { X1位置 }
           X := Round(StrToIntDef(StrTok(str, ';'), 0) * YPixel)+1; { Y1位置 }
           W := Round(StrToIntDef(StrTok(str, ';'), 0) * XPixel)+1;{ X2位置指定 }
           end
        else begin
           L := StrToIntDef(StrTok(str, ';'), 0);
//           X := Round(StrToIntDef(StrTok(str, ';'), 0) * XPixel)+1-UXDropLen; { X1位置 }
           X := Round(StrToIntDef(StrTok(str, ';'), 0) * YPixel)+1-UYDropLen; { Y1位置 }
           W := Round(StrToIntDef(StrTok(str, ';'), 0) * XPixel)+1-UXDropLen;{ X2位置指定 }
           end;
        TextStr := StrTok(str, ';');                            { 文字列 }
        if TextStr='' then continue;
        LFSize := StrToIntDef(StrTok(str, ';'), 6);             { 改行巾 }
        LayoutW := AnsiUpperCase(strtok(str, ';'));              { 印字レイアウト }
        FontName := StrTok(str, ';');                           { ﾌｫﾝﾄ名前 }
        FontSize := StrToIntDef(strtok(str, ';'), 0);           { ﾌｫﾝﾄｻｲｽﾞ }
        FontStyle :=  AnsiUpperCase(strtok(str, ';'));          { ﾌｫﾝﾄｽﾀｲﾙ }
//        Color := IntToColor(StrToIntDef(strtok(str, ';'), 0));  { ｶﾗｰ }
        Color := IntToColor2(strtok(str, ';'), 0);  { ｶﾗｰ }
        BkColorClear := StrToIntDef(strtok(str, ';'), 0);       { ﾌﾞﾗｼ消去 }

        if (OutPutCanvas = Printer.Canvas) then
        begin
          Pixel := GetDeviceCaps(Printer.Handle, LOGPIXELSX);
          PixelY := GetDeviceCaps(Printer.Handle, LOGPIXELSY);
        end else
        begin
          Pixel := Round(XPixel * 254);
          PixelY := Round(XPixel * 254);
        end;
        Font.Style := [];
        if (Length(FontStyle) > 0) then begin
          if (FontStyle = 'BIU') then  Font.Style := [fsBold, fsItalic,
                                                               fsUnderline];
          if (FontStyle = 'BIS') then  Font.Style := [fsBold, fsItalic,
                                                               fsStrikeOut];
          if (FontStyle = 'BI') then  Font.Style := [fsBold, fsItalic];
          if (FontStyle = 'IU') then  Font.Style := [fsItalic, fsUnderline];
          if (FontStyle = 'IS') then  Font.Style := [fsItalic, fsStrikeOut];
          if (FontStyle = 'BU') then  Font.Style := [fsBold, fsUnderline];
          if (FontStyle = 'BS') then  Font.Style := [fsBold, fsStrikeOut];
          if (FontStyle = 'B') then  Font.Style := [fsBold];
          if (FontStyle = 'I') then  Font.Style := [fsItalic];
          if (FontStyle = 'U') then  Font.Style := [fsUnderline];
          if (FontStyle = 'S') then  Font.Style := [fsStrikeOut];
        end;
        if (Length(FontName) > 0) then
          Font.Name := FontName
        else
          begin
             FontName :='ＭＳ 明朝';      //デフォルトフォント
             Font.Name := FontName;
          end;
        if FontSize=0 then
           FontSize:=12; //デフォルトの設定
        if (FontSize > 0) then
          Font.Height := -MulDiv(FontSize, Pixel, 72);

        Font.Color := Color;
        SetBkMode(Handle, TRANSPARENT);
        if (BkColorClear = 0) then begin
          Brush.Color := clWhite;
          Brush.Style := TBrushStyle(0);
        end;
        //Check Fonts Member
        if SJISFontsList.IndexOf(FontName)>=0 then
           NewCharSet:=SHIFTJIS_CHARSET
        else
           begin
             if SymbolFontsList.IndexOf(FontName)>=0 then
                NewCharSet:=SYMBOL_CHARSET
             else
                if EastFontsList.IndexOf(FontName)>=0 then
                   NewCharSet:=EASTEUROPE_CHARSET
                else
                   if OEMFontsList.IndexOf(FontName)>=0 then
                      NewCharSet:=OEM_CHARSET
                   else
                      NewCharSet:=ANSI_CHARSET;
           end;
        OutPutCanvas.Font.CharSet:=NewCharSet;
        if (Length(FontName) > 0) then
           Font.Name := FontName;

        if (LFSize <> 6) and (LFSize <> 8) then
          LFSize := 6;

        LF := PixelY / LFSize;

        if (Length(LayoutW) > 0) then begin
          if (LayoutW = 'L') then begin
            TextOut(X+LM, Trunc(L*LF)+TM, TextStr);
          end;
          if (LayoutW = 'C') then begin
            TextOut(X+LM + ((W-TextWidth(TextStr)) div 2),
                    Trunc(L*LF)+TM, TextStr);
          end;
          if (LayoutW = 'R') then begin
            TextOut(X+LM + (W-TextWidth(TextStr)),
                    Trunc(L*LF)+TM, TextStr);
          end;
        end else begin
         TextOut(X+LM, Trunc(L*LF), TextStr);
        end;

        Font.Style := [];
        Font.Color := clBLack;
        SetBkMode(Handle, 0);
      end;
      {*** レイアウトテキストHV ************************************************}
      if (Mode = 'V') then begin
        Mode :=  AnsiUpperCase(Copy(str, 2, 1));
        if Mode<>'H' then begin
          StrPos := 2;
        end else begin
          StrPos := 3;
        end;
        if ((ScalPrintFom) and (OutPutCanvas = Printer.Canvas)) then begin
           X := Round(StrToIntDef(StrTok(str, ';'), 0) * XPixel)+1; { X1位置 }
           Y := Round(StrToIntDef(StrTok(str, ';'), 0) * YPixel)+1; { Y1位置 }
           W := Round(StrToIntDef(StrTok(str, ';'), 0) * XPixel)+1;{ 印字巾指定 }
           H := Round(StrToIntDef(StrTok(str, ';'), 0) * YPixel)+1;{ 印字高指定 }
           end
        else begin
           X := Round(StrToIntDef(StrTok(str, ';'), 0) * XPixel)+1-UXDropLen; { X1位置 }
           Y := Round(StrToIntDef(StrTok(str, ';'), 0) * YPixel)+1-UYDropLen; { Y1位置 }
           W := Round(StrToIntDef(StrTok(str, ';'), 0) * XPixel)+1-UXDropLen;{ 印字巾指定 }
           H := Round(StrToIntDef(StrTok(str, ';'), 0) * YPixel)+1-UYDropLen;{ 印字高指定 }
           end;
        TextStr := StrTok(str, ';');                            { 文字列 }
        if TextStr='' then continue;
        LayoutW := AnsiUpperCase(strtok(str, ';'));              { 巾方向 印字レイアウト }
        LayoutH := AnsiUpperCase(strtok(str, ';'));              { 高方向 印字レイアウト }
        FontName := StrTok(str, ';');                           { ﾌｫﾝﾄ名前 }
        FontSize := StrToIntDef(strtok(str, ';'), 0);           { ﾌｫﾝﾄｻｲｽﾞ }
        FontStyle :=  AnsiUpperCase(strtok(str, ';'));          { ﾌｫﾝﾄｽﾀｲﾙ }
        Color := IntToColor2(strtok(str, ';'), 0);  { ｶﾗｰ }
        BkColorClear := StrToIntDef(strtok(str, ';'), 0);       { ﾌﾞﾗｼ消去 }

        Space := Round(StrToIntDef(StrTok(str, ';'), 0) * YPixel);{ 縦書き文字間 }

        if (OutPutCanvas = Printer.Canvas) then
          Pixel := GetDeviceCaps(Printer.Handle, LOGPIXELSX)
        else
          Pixel := Round(XPixel * 254);

        Font.Style := [];
        if (Length(FontStyle) > 0) then begin
          if (FontStyle = 'BIU') then  Font.Style := [fsBold, fsItalic, fsUnderline];
          if (FontStyle = 'BIS') then  Font.Style := [fsBold, fsItalic, fsStrikeOut];
          if (FontStyle = 'BI') then  Font.Style := [fsBold, fsItalic];
          if (FontStyle = 'IU') then  Font.Style := [fsItalic, fsUnderline];
          if (FontStyle = 'IS') then  Font.Style := [fsItalic, fsStrikeOut];
          if (FontStyle = 'BU') then  Font.Style := [fsBold, fsUnderline];
          if (FontStyle = 'BS') then  Font.Style := [fsBold, fsStrikeOut];
          if (FontStyle = 'B') then  Font.Style := [fsBold];
          if (FontStyle = 'I') then  Font.Style := [fsItalic];
          if (FontStyle = 'U') then  Font.Style := [fsUnderline];
          if (FontStyle = 'S') then  Font.Style := [fsStrikeOut];
        end;
        if (Length(FontName) > 0) then
          Font.Name := FontName
        else
          begin
             FontName :='ＭＳ 明朝';      //デフォルトフォント
             Font.Name := FontName;
          end;
        if FontSize=0 then
           FontSize:=12; //デフォルトの設定
        if (FontSize > 0) then
          Font.Height := -MulDiv(FontSize, Pixel, 72);

        Font.Color := Color;
        SetBkMode(Handle, TRANSPARENT);
        if (BkColorClear = 0) then begin
          Brush.Color := clWhite;
          Brush.Style := TBrushStyle(0);
        end;
        //Check Fonts Member
        if SJISFontsList.IndexOf(FontName)>=0 then
           NewCharSet:=SHIFTJIS_CHARSET
        else
           begin
             if SymbolFontsList.IndexOf(FontName)>=0 then
                NewCharSet:=SYMBOL_CHARSET
             else
                if EastFontsList.IndexOf(FontName)>=0 then
                   NewCharSet:=EASTEUROPE_CHARSET
                else
                   if OEMFontsList.IndexOf(FontName)>=0 then
                      NewCharSet:=OEM_CHARSET
                   else
                      NewCharSet:=ANSI_CHARSET;
           end;
        OutPutCanvas.Font.CharSet:=NewCharSet;
        if (Length(FontName) > 0) then
           Font.Name := FontName;

        LX := X+LM;
        LY := Y+TM;
        if mode<>'H' then begin
          // 巾方向
          if (Length(LayoutW) > 0) then begin
            if (LayoutW = 'L') then begin
              LX := X+LM;
            end;
            if (LayoutW = 'C') then begin
              LX := X+LM + ((W-TextWidth(TextStr)) div 2);
            end;
            if (LayoutW = 'R') then begin
              LX := X+LM + (W-TextWidth(TextStr));
            end;
          end else begin
            LX := X+LM;
          end;
          // 高さ方向
          if (Length(LayoutH) > 0) then begin
            if (LayoutH = 'T') then begin
              LY := Y+TM;
            end;
            if (LayoutH = 'C') then begin
              LY := Y+TM + ((H-TextHeight(TextStr)) div 2);
            end;
            if (LayoutH = 'B') then begin
              LY := Y+TM + (H-TextHeight(TextStr));
            end;
          end else begin
              LY := Y+TM;
          end;
          TextOut(LX, LY, TextStr);
        end else begin
          // 縦書き
          I := 1;
          J := 0;

          CharCount := 0;
          while I <= Length(TextStr) do begin
            CharBytes := AnsiCharBytes(TextStr, I);
            if TextWidth(Copy(TextStr, I, CharBytes)) > J then
              J := TextWidth(Copy(TextStr, I, CharBytes));
            Inc(CharCount);
            Inc(I, CharBytes);
          end;
          TextBlockHeight := TextHeight(TextStr) * CharCount;
          if CharCount > 1 then
            Inc(TextBlockHeight, Space * (CharCount - 1));

          // 巾方向
          if (Length(LayoutW) > 0) then begin
            if (LayoutW = 'L') then begin
              LX := X+LM;
            end;
            if (LayoutW = 'C') then begin
              LX := X+LM + ((W-J) div 2);
            end;
            if (LayoutW = 'R') then begin
              LX := X+LM + (W-J);
            end;
          end else begin
            LX := X+LM;
          end;
          // 高さ方向
          if (Length(LayoutH) > 0) then begin
            if (LayoutH = 'T') then begin
              LY := Y+TM;
            end;
            if (LayoutH = 'C') then begin
              LY := Y+TM + ((H-TextBlockHeight) div 2);
            end;
            if (LayoutH = 'B') then begin
              LY := Y+TM + (H-TextBlockHeight);
            end;
          end else begin
              LY := Y+TM;
          end;
          i := 1;
          while i<=Length(TextStr) do begin
            CharBytes := AnsiCharBytes(TextStr, I);
            TextOut(LX, LY, Copy(TextStr, I, CharBytes));
            LY := LY + TextHeight(TextStr) + Space;
            Inc(I, CharBytes);
          end;
        end;
        Font.Style := [];
        Font.Color := clBLack;
        SetBkMode(Handle, 0);
      end;

      {*** バーコード ************************************************}
      if (Mode = 'Z') then begin
//           StrBuf:='Z'+'ITF'+';'+IntToStr(X)+';'+IntToStr(Y)+';'+IntToStr(Height)+';'+IntToStr(Width)+';' +Code_+';'+IntToStr(Rotate_)+';'+#13+#10;
        StrPos := 2;
        s := StrTok(str, ';');
        s := uppercase(s);
        if ((ScalPrintFom) and (OutPutCanvas = Printer.Canvas)) then begin
           X := Round(StrToIntDef(StrTok(str, ';'), 0) * XPixel)+1; { X位置 }
           Y := Round(StrToIntDef(StrTok(str, ';'), 0) * YPixel)+1; { Y位置 }
        end else begin
           X := Round(StrToIntDef(StrTok(str, ';'), 0) * XPixel)+1-UXDropLen; { X位置 }
           Y := Round(StrToIntDef(StrTok(str, ';'), 0) * YPixel)+1-UYDropLen; { Y位置 }
        end;
        H := Round(StrToIntDef(StrTok(str, ';'), 0) * YPixel)+1; { Height }
        W := Round(StrToIntDef(StrTok(str, ';'), 0) * YPixel)+1; { Width }
        TextStr := StrTok(str, ';');
        if TextStr='' then continue;
        Rotate := StrToIntDef(StrTok(str, ';'), 0); { 回転 0,900,1800,270 }
        if Rotate>4 then Rotate := Rotate div 900;

				if s='ITF' then begin
          ITF_barset(OutPutCanvas, x+LM,y+TM,Rotate,w,h,TextStr);
      	end;
				if s='CODE39' then begin
          CODE39_barset(OutPutCanvas, x+LM,y+TM,Rotate,w,h,TextStr);
      	end;
				if s='NW7' then begin
          NW7_barset(OutPutCanvas, x+LM,y+TM,Rotate,w,h,TextStr);
      	end;
      end;
    end;
  end;
end;

{*****************************************************************************}
{
{  ﾋﾞｯﾄﾏｯﾌﾟ出力処理
{
{*****************************************************************************}
procedure PrintBitmap(OutPutCanvas: TCanvas;
                                       X, Y, X2, Y2: Integer; Bitmap: TBitmap);
var
  Info: PBitmapInfo;
  InfoSize: DWORD;
  Image: Pointer;
  ImageSize: DWORD;
begin
  with Bitmap do begin
    GetDIBSizes(Handle, InfoSize, ImageSize);
    Info := AllocMem(InfoSize);
    try
      Image := AllocMem(ImageSize);
      try
        GetDIB(Handle, Palette, Info^, Image^);
        with Info^.bmiHeader do begin
          X2 := X2 - X;
          Y2 := Y2 - Y;
          StretchDIBits(OutPutCanvas.Handle, X, Y, X2, Y2, 0, 0, biWidth,
                              biHeight, Image, Info^, DIB_RGB_COLORS, SRCCOPY);
        end;
      finally
        FreeMem(Image, ImageSize);
      end;
    finally
      FreeMem(Info, InfoSize);
    end;
  end;
end;

{*****************************************************************************}
{
{  ﾕｰｻﾞｰ定義の用紙ｻｲｽﾞ指定を探す
{
{*****************************************************************************}
procedure GetUsersPaperSize(var fp: TextFile);
var
  str, mode: string;
begin
  UXLen := 0;
  UYLen := 0;
    while (Eof(fp) = FALSE) do begin
      Readln(fp, str);
      Mode :=  AnsiUpperCase(Copy(str, 1, 1));
      if (Mode = 'P') then begin
        StrPos := 2;
        UXLen := StrToIntDef(StrTok(str, ';'),0);  { 巾 }
        UYLen := StrToIntDef(StrTok(str, ';'),0);  { 長さ }
        break;
      end;
    end;
end;

{*****************************************************************************}
{
{  ﾏｰｼﾞﾝ指定を探す
{
{*****************************************************************************}
procedure GetUsersMargin(var fp: TextFile);
var
  str, mode: string;
begin
    while (Eof(fp) = FALSE) do begin
      Readln(fp, str);
      Mode :=  AnsiUpperCase(Copy(str, 1, 1));
      if (Mode = 'M') then begin
        StrPos := 2;
        MTop := StrToIntDef(StrTok(str, ';'),0);  { 上 }
        MLeft := StrToIntDef(StrTok(str, ';'),0);  { 左 }
        HasMSet := True;
        break;
      end;
    end;
end;

{*****************************************************************************}
{
{  FOM を印字しないときに指定されたマージン分移動するかどうか
{
{*****************************************************************************}
procedure GetUsersCutMargin(var fp: TextFile);
var
  str, mode: string;
begin
  UXDropLen := 0;
  UYDropLen := 0;
  IsDropLen := False;
    while (Eof(fp) = FALSE) do begin
      Readln(fp, str);
      Mode :=  AnsiUpperCase(Copy(str, 1, 1));
      if (Mode = 'D') then begin
        StrPos := 2;
        UXDropLen := StrToIntDef(StrTok(str, ';'),0);  { X }
        UYDropLen := StrToIntDef(StrTok(str, ';'),0);  { Y }
        IsDropLen := True;
        break;
      end;
    end;
end;

function GetFile(var fp: TextFile; FName: string): Boolean;
begin
  Result := False;
  if (Length(FName) > 0) then begin
    if (FileExists(FName)) then begin
      AssignFile(fp, FName);
      Result := True;
    end else begin
      MessageDlg('"'+FName+'"が見つかりません!', mtError, [mbOK], 0);
    end;
  end;
end;

//Check Fonts
function EnumFontsProc(var LogFont: TLogFont; var TextMetric: TTextMetric;
  FontType: DWORD; Data: LPARAM): Integer; stdcall;
var
  S: TStrings;
  Temp: string;
begin
  S := TStrings(Data);
  Temp := LogFont.lfFaceName;
  if (S.Count = 0) or (AnsiCompareText(S[S.Count-1], Temp) <> 0) then
    S.Add(Temp);
  Result := 1;
end;

Procedure StoreAllFont;
var
  DC1, DC2, DC3, DC4: HDC;
  LFont1, LFont2, LFont3, LFont4: TLogFont;
begin
  SJISFontsList := TStringList.Create;
  SymbolFontsList := TStringList.Create;
  EastFontsList := TStringList.Create;
  OEMFontsList := TStringList.Create;
  DC1 := GetDC(0);
  try
    if Lo(GetVersion) >= 4 then
    begin
      FillChar(LFont1, sizeof(LFont1), 0);
      LFont1.lfCharset := SHIFTJIS_CHARSET;
      EnumFontFamiliesEx(DC1, LFont1, @EnumFontsProc, LPARAM(SJISFontsList),0);
    end
    else
      EnumFonts(DC1, nil, @EnumFontsProc, PChar(Pointer(SJISFontsList)));
  finally
    ReleaseDC(0, DC1);
  end;
  DC2 := GetDC(0);
  try
    if Lo(GetVersion) >= 4 then
    begin
      FillChar(LFont2, sizeof(LFont2), 0);
      LFont2.lfCharset := SYMBOL_CHARSET;
      EnumFontFamiliesEx(DC2, LFont2, @EnumFontsProc, LPARAM(SymbolFontsList),0);
    end
    else
      EnumFonts(DC2, nil, @EnumFontsProc, PChar(Pointer(SymbolFontsList)));
  finally
    ReleaseDC(0, DC2);
  end;
  DC3 := GetDC(0);
  try
    if Lo(GetVersion) >= 4 then
    begin
      FillChar(LFont3, sizeof(LFont3), 0);
      LFont3.lfCharset := EASTEUROPE_CHARSET;
      EnumFontFamiliesEx(DC3, LFont3, @EnumFontsProc, LPARAM(EastFontsList),0);
    end
    else
      EnumFonts(DC3, nil, @EnumFontsProc, PChar(Pointer(EastFontsList)));
  finally
    ReleaseDC(0, DC3);
  end;
  DC4 := GetDC(0);
  try
    if Lo(GetVersion) >= 4 then
    begin
      FillChar(LFont4, sizeof(LFont4), 0);
      LFont4.lfCharset := OEM_CHARSET;
      EnumFontFamiliesEx(DC4, LFont4, @EnumFontsProc, LPARAM(OEMFontsList),0);
    end
    else
      EnumFonts(DC4, nil, @EnumFontsProc, PChar(Pointer(OEMFontsList)));
  finally
    ReleaseDC(0, DC4);
  end;
end;

initialization
  PaperStatus := Preset;
  UXLen := 0;
  UYLen := 0;
  MTop := 0;
  MLeft := 0;
  FormPageNo := 1;
  CFormPageNo := 1;
  {32 bit new }
  UXDropLen := 0;
  UYDropLen := 0;
  IsDropLen := False;
  StoreAllfont;
  VDB7Prn:=TVDBPrint.Create;

finalization
  OEMFontsList.Free;
  EastFontsList.Free;
  SymbolFontsList.Free;
  SJISFontsList.Free;
  VDB7Prn.Free;
end.
