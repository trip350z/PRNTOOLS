program CoreChecks;

{$mode objfpc}{$H+}{$codepage utf8}

uses Classes, SysUtils, PT_FomCore;

procedure Check(Value: Boolean; const Message: string);
begin if not Value then raise Exception.Create(Message); end;

procedure Run;
var D: TFomDocument; Text: string; Bytes: RawByteString; Failed: Boolean;
begin
  Text:='T100;200;日本語の帳票;;;B;0;0;0;'+#13#10;
  Bytes:=EncodeFom(Text,feCP932);
  Check(DecodeFom(Bytes,feAuto)=Text,'CP932 auto detection or conversion failed');
  Check(DecodeFom(RawByteString(#$EF#$BB#$BF)+RawByteString(Text),feAuto)=Text,'UTF-8 BOM conversion failed');
  Check(DecodeFom(EncodeFom(Text,feUTF8),feAuto)=Text,'UTF-8 round-trip failed');
  Failed:=False;
  try EncodeFom('絵文字😀',feCP932); except on EFomError do Failed:=True; end;
  Check(Failed,'Unrepresentable CP932 characters were silently replaced');
  D:=TFomDocument.Create;
  try
    D.LoadText('* comment'+#10+'P2100;2970;'+#10+'M10;20;'+#10+Text+'E'+#10+'T10;10;Second;'+#10+'E'+#10);
    Check(D.PageCount=2,'Trailing page break added a phantom page');
    Check(D.HasPaper and (D.PaperWidth=2100),'P command');
    Check(D.HasMargins and (D.MarginTop=10) and (D.MarginLeft=20),'M command order');
    Check(TFomCommand(D.Pages[0].Commands[0]).S(2)=string('日本語の帳票'),'UTF-8 text changed');
    D.LoadText('B0;0;100;100;');
    Check(TFomCommand(D.Pages[0].Commands[0]).N(7)=14,'Default fill color changed');
    Failed:=False;
    try D.LoadText('B0;0;100;100;2;99;0;14;1;'); except on EFomError do Failed:=True; end;
    Check(Failed,'Invalid enum accepted');
    Failed:=False;
    try D.LoadText('ZITF;0;0;100;800;123;0;'); except on EFomError do Failed:=True; end;
    Check(Failed,'Odd ITF data was silently modified');
    D.LoadText('ZCODE39;0;0;100;800;ABC123;900;');
    Check(D.PageCount=1,'Barcode parsing');
    Check(ColorAlias('W+')=14,'White alias'); Check(ColorAlias('GR*')=15,'Yellow alias');
    D.LoadText(''); Check(D.PageCount=1,'Empty document page count');
  finally D.Free; end;
  Writeln('Core checks passed: UTF-8/CP932, loss detection, commands, pages and validation.');
end;

begin
  try Run; except on E: Exception do begin Writeln(E.ClassName+': '+E.Message); Halt(1); end; end;
end.
