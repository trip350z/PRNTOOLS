program FomDesignerD7;

uses Forms, SysUtils, Classes, MainEditor in 'MainEditor.pas',
  FomModel in 'FomModel.pas', FomCanvasRenderer in 'FomCanvasRenderer.pas';

var Report: TStringList;

begin
  Application.Initialize;
  Application.Title := 'PRNTOOL FOM Designer';
  Application.CreateForm(TFomDesignerForm, FomDesignerForm);
  if (ParamCount > 0) and (ParamStr(1) = '--selftest') then
  begin
    Report:=TStringList.Create;
    try
      FomDesignerForm.RunSelfTest;
      Report.Add('Editor self-test passed: rendering, properties, source sync, undo/redo, save/reload.');
    except
      on E: Exception do
      begin
        Report.Add(E.ClassName + ': ' + E.Message);
        ExitCode := 1;
      end;
    end;
    Report.SaveToFile(ExtractFilePath(ParamStr(0))+'editor-selftest.log');
    Report.Free;
    FomDesignerForm.Free;
  end
  else
  begin
    if ParamCount > 0 then FomDesignerForm.LoadDocument(ParamStr(1));
    Application.Run;
  end;
end.
