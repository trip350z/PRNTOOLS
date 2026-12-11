from pathlib import Path
root=Path(__file__).parent
text=(root/'header_source.txt').read_text(encoding='utf-8')
lines=text.splitlines()
assert all(line.startswith('*') for line in lines)
(root/'FOM_HEADER.txt').write_bytes(('\r\n'.join(lines)+'\r\n').encode('cp932'))
pas='''unit FomHeader;

interface

uses SysUtils, Classes;

const HeaderMarker = '*  PRNTOOL FOM COMMAND REFERENCE';
procedure BuildFomHeader(const ProgramName: string; Lines: TStrings);

implementation

procedure BuildFomHeader(const ProgramName: string; Lines: TStrings);
var Template: TStringList; FileName, Value: string; I: Integer;
begin
  Template:=TStringList.Create;
  try
    FileName:=ExtractFilePath(ParamStr(0))+'FOM_HEADER.txt';
    if not FileExists(FileName) then
      FileName:=ExpandFileName(ExtractFilePath(ParamStr(0))+'..\\FOM_HEADER.txt');
    if FileExists(FileName) then Template.LoadFromFile(FileName)
    else
    begin
'''
for line in lines:
    pas+="      Template.Add('"+line.replace("'","''")+"');\n"
pas+='''    end;
    Lines.Clear;
    for I:=0 to Template.Count-1 do
    begin
      Value:=Template[I];
      if Copy(Value,1,1)<>'*' then Value:='* '+Value;
      Value:=StringReplace(Value,'{PROGRAM}',ProgramName,[rfReplaceAll]);
      Value:=StringReplace(Value,'{DATE}',FormatDateTime('yyyy-mm-dd',Date),[rfReplaceAll]);
      Lines.Add(Value);
    end;
    if Lines.IndexOf(HeaderMarker)<0 then Lines.Insert(0,HeaderMarker);
  finally Template.Free; end;
end;

end.
'''
(root/'FomHeader.pas').write_bytes(pas.replace('\n','\r\n').encode('cp932'))
