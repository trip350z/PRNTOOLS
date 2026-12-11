program ModelChecks;

{$APPTYPE CONSOLE}
{$R+}

{$mode delphi}{$H+}
uses SysUtils, Classes, Types, PT_FomCore, FomModel, FomHeader;

procedure Check(Value: Boolean; const MessageText: string);
begin if not Value then raise Exception.Create(MessageText); end;

procedure Run;
var D,Loaded: FomModel.TFomDocument; F,Errors,Page: TStringList; R: TRect; I,Count: Integer;
  Folder,FileName,Before: string;
begin
  D:=FomModel.TFomDocument.Create; Loaded:=FomModel.TFomDocument.Create; F:=TStringList.Create;
  Errors:=TStringList.Create; Page:=TStringList.Create;
  Folder:=ExtractFilePath(ParamStr(0)); FileName:=Folder+'model-test.fom';
  try
    Check(D.Lines.IndexOf(HeaderMarker)>=0,'New FOM lacks the command reference');
    for I:=0 to D.Lines.Count-1 do
    begin
      if CommandKind(D.Lines[I])='P' then Break;
      Check(Copy(D.Lines[I],1,1)='*','A header line can execute as a command');
    end;
    Count:=D.Lines.Count;
    D.EnsureHeader('test.fom'); D.EnsureHeader('test.fom');
    Check(D.Lines.Count=Count,'Saving duplicates the header');
    Check(D.Lines.IndexOf('*  PROGRAM:      test.fom')>=0,'PROGRAM filename was not updated');
    Check(D.PageCount=1,'Header adds print pages');
    for I:=0 to D.Lines.Count-1 do
      if Pos('*  WRITTEN BY:',D.Lines[I])=1 then D.Lines[I]:='*  WRITTEN BY:   Author';
    D.EnsureHeader('renamed.fom');
    Check(D.Lines.IndexOf('*  WRITTEN BY:   Author')>=0,'Saving erased the author');
    SplitCommand('T100;200;hello world;MS Gothic;12;;0;0;0;',F);
    Check(F.Count=9,'Fields or empty items lost');
    Check(F[2]='hello world','Text whitespace lost'); Check(F[5]='','Empty style lost');
    D.Lines.Text:='* Preserve comment'+#13#10+'Qlegacy;custom;'+#13#10+'T10;20;Text;'+#13#10;
    Before:=D.Lines.Text; D.Validate(Errors,Folder); Check(Errors.Count=0,Errors.Text);
    D.SaveToFile(FileName); Loaded.LoadFromFile(FileName);
    Check(Loaded.Lines.Text=Before,'Comment, unknown line or optional fields changed');
    D.Lines.Text:='L10;20;110;120;2;0;0;'+#13#10;
    Check(D.MoveLine(0,30,40),'Line cannot move');
    Check(D.Lines[0]='L40;60;140;160;2;0;0;','Move must translate both endpoints');
    R:=D.Bounds(0); Check((R.Left=40) and (R.Bottom=160),'Bounds after move');
    D.Lines.Text:='T10;20;First;'+#13#10+'E'+#13#10+'T20;30;Second;'+#13#10+'E'+#13#10;
    Check(D.PageCount=2,'Trailing E added a phantom page');
    D.PageLines(2,Page); Check(Page.Count=1,'Page extraction');
    Check(Pos('Second',Page[0])>0,'Wrong page selected');
    Check(D.PageOfLine(2)=2,'Line/page mapping');
    D.Lines.Text:='B0;0;100;100;';
    D.Validate(Errors,Folder); Check(Errors.Count=0,'Optional shape fields rejected');
    SplitCommand(D.Lines[0],F); CompleteFields('B',F);
    Check((F[4]='0') and (F[7]='14') and (F[8]='0'),'Raw B defaults changed');
    D.Lines.Text:='T0;0;Text;;;';
    D.Validate(Errors,Folder); Check(Errors.Count=0,'Empty optional point size rejected');
    D.Lines.Text:='B0;0;100;100;2;99;0;14;1;';
    D.Validate(Errors,Folder); Check(Errors.Count>0,'Invalid pen style accepted');
    D.Lines.Text:='Tbad;0;Text;';
    D.Validate(Errors,Folder); Check(Errors.Count>0,'Invalid coordinate accepted');
    D.Lines.Text:='ZITF;0;0;150;700;123;0;';
    D.Validate(Errors,Folder); Check(Errors.Count>0,'Odd ITF silently accepted');
    D.Lines.Text:='ZNW7;0;0;150;700;123456;0;';
    D.Validate(Errors,Folder); Check(Errors.Count>0,'Missing NW7 delimiters accepted');
    D.Lines.Text:='ZITF;0;0;150;700;12345678;0;';
    D.Validate(Errors,Folder); Check(Errors.Count=0,Errors.Text);
    D.Lines.Text:=' T0;0;Hidden;';
    D.Validate(Errors,Folder); Check(Errors.Count>0,'Leading whitespace silently ignored');
    D.Lines.Text:='P2100;2970;'+#13#10+'M10;20;'+#13#10+'E'+#13#10+'* next page';
    Check(D.PageCount=2,'New blank form page missing');
    D.Lines.Text:='T0;0;'+UTF8Encode(UnicodeString(#$65E5#$672C#$8A9E))+';';
    D.SaveEncoding:=feUTF8; D.SaveToFile(FileName); Loaded.LoadFromFile(FileName);
    Check(Loaded.Lines.Text=D.Lines.Text,'UTF-8 Japanese round trip');
    D.SaveEncoding:=feCP932; D.SaveToFile(FileName); Loaded.LoadFromFile(FileName);
    Check(Loaded.Lines.Text=D.Lines.Text,'CP932 Japanese round trip');
    Writeln('Model checks passed: lossless line content, optional fields, movement, pages, validation.');
  finally
    DeleteFile(FileName); Page.Free; Errors.Free; F.Free; Loaded.Free; D.Free;
  end;
end;

begin
  try Run; except on E: Exception do begin Writeln(E.Message); ExitCode:=1; end; end;
end.
