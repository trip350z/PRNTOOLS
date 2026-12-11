unit PT_FomRender;

{$mode objfpc}{$H+}{$codepage utf8}

interface

uses Classes, SysUtils, Types, Math, Graphics, Forms, LazUTF8, LazFileUtils, PT_FomCore;

type
  TFomRenderOptions = record
    DPIX, DPIY: Double;
    MarginLeft, MarginTop: Integer;
    OriginX, OriginY: Integer;
    FallbackFont, ImageDirectory: string;
    ApplyLegacyDrop: Boolean;
  end;

function DefaultRenderOptions: TFomRenderOptions;
function PaletteColor(Index: Integer): TColor;
procedure RenderFomPage(Document: TFomDocument; PageIndex: Integer;
  Canvas: TCanvas; const Options: TFomRenderOptions);

implementation

function DefaultRenderOptions: TFomRenderOptions;
begin
  Result:=Default(TFomRenderOptions);
  Result.DPIX:=96; Result.DPIY:=96; Result.FallbackFont:='default';
end;

function PaletteColor(Index: Integer): TColor;
const Colors: array[0..35] of TColor = (clBlack,clMaroon,clGreen,clOlive,clNavy,
  clPurple,clTeal,clGray,clSilver,clRed,clLime,clBlue,clFuchsia,clAqua,clWhite,
  clYellow,clBackground,clActiveCaption,clInactiveCaption,clMenu,clWindow,
  clWindowFrame,clMenuText,clWindowText,clCaptionText,clActiveBorder,
  clInactiveBorder,clAppWorkSpace,clHighlight,clHighlightText,clBtnFace,
  clBtnShadow,clGrayText,clBtnText,clInactiveCaptionText,clBtnHighlight);
begin
  if (Index<0) or (Index>35) then raise EFomError.Create('Invalid palette color.');
  Result:=Colors[Index];
end;

function ChooseFont(const Requested,Fallback: string): string;
const Names: array[0..6] of string = ('Noto Sans CJK JP','Noto Serif CJK JP',
  'Hiragino Kaku Gothic ProN','Yu Gothic','ＭＳ 明朝','MS Mincho','DejaVu Sans');
var I: Integer;
begin
  if (Requested<>'') and (Requested<>'default') and (Screen.Fonts.IndexOf(Requested)>=0) then Exit(Requested);
  if (Fallback<>'') and (Fallback<>'default') and (Screen.Fonts.IndexOf(Fallback)>=0) then Exit(Fallback);
  for I:=0 to High(Names) do if Screen.Fonts.IndexOf(Names[I])>=0 then Exit(Names[I]);
  Result:='default';
end;

type
  TBar = record Black: Boolean; Units: Double; end;
  TBars = array of TBar;

procedure DrawBarcode(Canvas: TCanvas; C: TFomCommand; X,Y,W,H: Integer);
const
  ITF: array[0..9] of Integer = ($06,$11,$09,$18,$05,$14,$0c,$03,$12,$0a);
  Code39Chars = '0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ-. *$/+%';
  Code39: array[1..44] of Integer = ($034,$121,$061,$160,$031,$130,$070,$025,$124,$064,
    $109,$049,$148,$019,$118,$058,$00D,$10C,$04C,$01C,$103,$043,$142,$013,$112,$052,
    $007,$106,$046,$016,$181,$0C1,$1C0,$091,$190,$0D0,$085,$184,$0C4,$094,$0A8,$0A2,$08A,$02A);
  NW7Chars = '0123456789-$:/.+ABCD';
  NW7: array[1..20] of Integer = ($03,$06,$09,$60,$12,$42,$21,$24,$30,$48,
    $0C,$18,$45,$51,$54,$15,$1A,$29,$0B,$0E);
var Bars: TBars; Value: string; I,J,Mask,Pattern,A,B,Rotation,L,R: Integer;
  Total,Cursor,U: Double; Rect: TRect;
  procedure Add(Black: Boolean; Width: Double);
  var N: Integer;
  begin N:=Length(Bars); SetLength(Bars,N+1); Bars[N].Black:=Black; Bars[N].Units:=Width; end;
  function Wide(SetBit: Boolean): Double;
  begin if SetBit then Result:=2.5 else Result:=1; end;
  function BarRect(First,Last: Integer): TRect;
  begin
    case Rotation of
      0: Result:=Types.Rect(X+First,Y,X+Last,Y+H);
      1: Result:=Types.Rect(X,Y-Last,X+H,Y-First);
      2: Result:=Types.Rect(X-Last,Y-H,X-First,Y);
      3: Result:=Types.Rect(X-H,Y+First,X,Y+Last);
    end;
  end;
begin
  Value:=C.S(5); Rotation:=C.N(6); if Rotation>=900 then Rotation:=Rotation div 900;
  if (W<1) or (H<1) then raise EFomError.Create('Barcode dimensions are below one pixel.');
  SetLength(Bars,0);
  if C.S(0)='ITF' then
  begin
    Add(True,1); Add(False,1); Add(True,1); Add(False,1);
    I:=1;
    while I<=Length(Value) do
    begin
      A:=Ord(Value[I])-Ord('0'); B:=Ord(Value[I+1])-Ord('0');
      Mask:=$10;
      while Mask>0 do begin Add(True,Wide((ITF[A] and Mask)<>0)); Add(False,Wide((ITF[B] and Mask)<>0)); Mask:=Mask shr 1; end;
      Inc(I,2);
    end;
    Add(True,2.5); Add(False,1); Add(True,1);
  end
  else if C.S(0)='CODE39' then
  begin
    if Value[1]<>'*' then Value:='*'+Value;
    if Value[Length(Value)]<>'*' then Value:=Value+'*';
    for I:=1 to Length(Value) do
    begin
      Pattern:=Code39[Pos(Value[I],Code39Chars)]; Mask:=$100;
      for J:=0 to 8 do begin Add(not Odd(J),Wide((Pattern and Mask)<>0)); Mask:=Mask shr 1; end;
      if I<Length(Value) then Add(False,1);
    end;
  end
  else begin
    for I:=1 to Length(Value) do
    begin
      Pattern:=NW7[Pos(Value[I],NW7Chars)]; Mask:=$40;
      for J:=0 to 6 do begin Add(not Odd(J),Wide((Pattern and Mask)<>0)); Mask:=Mask shr 1; end;
      if I<Length(Value) then Add(False,1);
    end;
  end;
  Total:=0; for I:=0 to High(Bars) do Total:=Total+Bars[I].Units;
  if W/Total<1 then raise EFomError.Create('Barcode too narrow for this DPI; increase width.');
  Canvas.Brush.Style:=bsSolid; Canvas.Brush.Color:=clWhite; Rect:=BarRect(0,W); Canvas.FillRect(Rect);
  Canvas.Brush.Color:=clBlack; Cursor:=0;
  for I:=0 to High(Bars) do
  begin
    U:=Bars[I].Units; L:=Round(Cursor*W/Total); R:=Round((Cursor+U)*W/Total);
    if Bars[I].Black then Canvas.FillRect(BarRect(L,R));
    Cursor:=Cursor+U;
  end;
end;

procedure RenderFomPage(Document: TFomDocument; PageIndex: Integer;
  Canvas: TCanvas; const Options: TFomRenderOptions);
var I,J,TextIndex,FontIndex,StyleIndex,ColorIndex,BackgroundIndex: Integer;
  C: TFomCommand; R: TRect; X,Y,W,H,TX,TY,TextW,TextH,PointSize,Space,DropX,DropY: Integer;
  SX,SY: Double; Value,Style,AlignH,AlignV,Name,OneChar: string; Picture: TPicture;
  procedure BoundsFrom(X1,Y1,X2,Y2: Integer);
  begin
    R:=Rect(Round((X1+Options.MarginLeft)*SX)+Options.OriginX-DropX,
      Round((Y1+Options.MarginTop)*SY)+Options.OriginY-DropY,
      Round((X2+Options.MarginLeft)*SX)+Options.OriginX-DropX,
      Round((Y2+Options.MarginTop)*SY)+Options.OriginY-DropY);
    if R.Left>R.Right then begin TX:=R.Left; R.Left:=R.Right; R.Right:=TX; end;
    if R.Top>R.Bottom then begin TY:=R.Top; R.Top:=R.Bottom; R.Bottom:=TY; end;
  end;
  procedure SetPen(PenIndex: Integer);
  begin
    Canvas.Pen.Width:=Max(0,Round(C.N(PenIndex)*SX));
    Canvas.Pen.Style:=TPenStyle(C.N(PenIndex+1));
    Canvas.Pen.Color:=PaletteColor(C.N(PenIndex+2));
  end;
  procedure SetFill(FillIndex: Integer);
  begin Canvas.Brush.Color:=PaletteColor(C.N(FillIndex)); Canvas.Brush.Style:=TBrushStyle(C.N(FillIndex+1)); end;
begin
  if (PageIndex<0) or (PageIndex>=Document.PageCount) then Exit;
  if (Options.DPIX<=0) or (Options.DPIY<=0) then raise EFomError.Create('DPI must be positive.');
  SX:=Options.DPIX/254; SY:=Options.DPIY/254; DropX:=0; DropY:=0;
  if Options.ApplyLegacyDrop then begin DropX:=Document.DropX; DropY:=Document.DropY; end;
  Canvas.Font.Orientation:=0;
  for I:=0 to Document.Pages[PageIndex].Commands.Count-1 do
  begin
    C:=TFomCommand(Document.Pages[PageIndex].Commands[I]);
    try
      if (C.Kind='T') or (C.Kind='X') or (C.Kind='V') or (C.Kind='VH') or (C.Kind='A') then
      begin
        X:=C.N(0); Y:=C.N(1); W:=0; H:=0; Space:=0; AlignH:='L'; AlignV:='T';
        TextIndex:=2; FontIndex:=3; StyleIndex:=5; ColorIndex:=6; BackgroundIndex:=7;
        if C.Kind='X' then
        begin W:=C.N(2); TextIndex:=3; AlignH:=C.S(4); FontIndex:=5; StyleIndex:=7; ColorIndex:=8; BackgroundIndex:=9; end;
        if (C.Kind='V') or (C.Kind='VH') then
        begin W:=C.N(2); H:=C.N(3); TextIndex:=4; AlignH:=C.S(5); AlignV:=C.S(6);
          FontIndex:=7; StyleIndex:=9; ColorIndex:=10; BackgroundIndex:=11; Space:=Round(C.N(12)*SY); end;
        if C.Kind='A' then
        begin
          J:=C.N(4); if J<>8 then J:=6;
          X:=C.N(1); Y:=Round(C.N(0)*254/J); W:=C.N(2); TextIndex:=3;
          AlignH:=C.S(5); FontIndex:=6; StyleIndex:=8; ColorIndex:=9; BackgroundIndex:=10;
        end;
        Value:=C.S(TextIndex); if Value='' then Continue;
        Canvas.Font.Name:=ChooseFont(C.S(FontIndex),Options.FallbackFont);
        PointSize:=C.N(FontIndex+1); if PointSize=0 then PointSize:=12;
        Canvas.Font.Height:=-Max(1,Round(PointSize*Options.DPIY/72));
        Canvas.Font.Style:=[]; Style:=C.S(StyleIndex);
        if Pos('B',Style)>0 then Canvas.Font.Style:=Canvas.Font.Style+[fsBold];
        if Pos('I',Style)>0 then Canvas.Font.Style:=Canvas.Font.Style+[fsItalic];
        if Pos('U',Style)>0 then Canvas.Font.Style:=Canvas.Font.Style+[fsUnderline];
        if Pos('S',Style)>0 then Canvas.Font.Style:=Canvas.Font.Style+[fsStrikeOut];
        Canvas.Font.Color:=PaletteColor(C.N(ColorIndex)); Canvas.Font.Orientation:=0;
        if C.N(BackgroundIndex)=0 then begin Canvas.Brush.Style:=bsSolid; Canvas.Brush.Color:=clWhite; end
        else Canvas.Brush.Style:=bsClear;
        BoundsFrom(X,Y,X+W,Y+H); TextW:=Canvas.TextWidth(Value); TextH:=Canvas.TextHeight(Value);
        if C.Kind='VH' then
        begin
          TextW:=0;
          for J:=1 to UTF8Length(Value) do TextW:=Max(TextW,Canvas.TextWidth(UTF8Copy(Value,J,1)));
          TextH:=Canvas.TextHeight(Value)*UTF8Length(Value)+Space*Max(0,UTF8Length(Value)-1);
        end;
        X:=R.Left; Y:=R.Top;
        if AlignH='C' then Inc(X,(R.Right-R.Left-TextW) div 2);
        if AlignH='R' then Inc(X,R.Right-R.Left-TextW);
        if AlignV='C' then Inc(Y,(R.Bottom-R.Top-TextH) div 2);
        if AlignV='B' then Inc(Y,R.Bottom-R.Top-TextH);
        if C.Kind='T' then Canvas.Font.Orientation:=C.N(8);
        if C.Kind='VH' then
          for J:=1 to UTF8Length(Value) do
          begin OneChar:=UTF8Copy(Value,J,1); Canvas.TextOut(X,Y,OneChar); Inc(Y,Canvas.TextHeight(Value)+Space); end
        else Canvas.TextOut(X,Y,Value);
        Canvas.Font.Orientation:=0;
      end
      else if C.Kind='Z' then
      begin
        X:=Round((C.N(1)+Options.MarginLeft)*SX)+Options.OriginX-DropX;
        Y:=Round((C.N(2)+Options.MarginTop)*SY)+Options.OriginY-DropY;
        DrawBarcode(Canvas,C,X,Y,Round(C.N(4)*SX),Round(C.N(3)*SY));
      end
      else begin
        BoundsFrom(C.N(0),C.N(1),C.N(2),C.N(3));
        if C.Kind='L' then
        begin
          SetPen(4);
          // Preserve the original endpoints, including descending diagonals.
          Canvas.MoveTo(Round((C.N(0)+Options.MarginLeft)*SX)+Options.OriginX-DropX,Round((C.N(1)+Options.MarginTop)*SY)+Options.OriginY-DropY);
          Canvas.LineTo(Round((C.N(2)+Options.MarginLeft)*SX)+Options.OriginX-DropX,Round((C.N(3)+Options.MarginTop)*SY)+Options.OriginY-DropY);
        end;
        if (C.Kind='B') or (C.Kind='C') then
        begin SetPen(4); SetFill(7); if C.Kind='B' then Canvas.Rectangle(R) else Canvas.Ellipse(R); end;
        if C.Kind='R' then begin SetPen(6); SetFill(9); Canvas.RoundRect(R,Abs(Round(C.N(4)*SX)),Abs(Round(C.N(5)*SY))); end;
        if C.Kind='F' then begin Canvas.Brush.Style:=bsSolid; Canvas.Brush.Color:=PaletteColor(C.N(4)); Canvas.FillRect(R); end;
        if C.Kind='I' then
        begin
          Name:=SetDirSeparators(C.S(4));
          if Options.ImageDirectory<>'' then Name:=IncludeTrailingPathDelimiter(Options.ImageDirectory)+ExtractFileName(Name)
          else if not FilenameIsAbsolute(Name) then Name:=IncludeTrailingPathDelimiter(Document.BaseDirectory)+Name;
          if not FileExists(Name) then raise EFomError.Create('Image not found: '+Name);
          Picture:=TPicture.Create;
          try Picture.LoadFromFile(Name); Canvas.StretchDraw(R,Picture.Graphic); finally Picture.Free; end;
        end;
      end;
    except
      on E: Exception do raise EFomError.CreateFmt('Line %d: %s',[C.LineNumber,E.Message]);
    end;
  end;
end;

end.
