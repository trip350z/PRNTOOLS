program PackageChecks;

{$APPTYPE CONSOLE}

uses Windows, SysUtils, Classes, PT_PRNTOOL;

var
  Owner: TComponent;
  Tool: TPrintTool;
begin
  try
    if GetModuleHandle('PRNToolsRuntimeD7.bpl') = 0 then
      raise Exception.Create('The runtime BPL was not loaded.');
    Owner := TComponent.Create(nil);
    try
      Tool := TPrintTool.Create(Owner);
      Tool.PDFPrinterName := 'package-test.pdf';
      if (Tool.Owner <> Owner) or
        (Tool.PDFPrinteName <> 'package-test.pdf') then
        raise Exception.Create('Runtime component check failed.');
    finally
      Owner.Free;
    end;
    Writeln('Runtime BPL loaded; component checks passed. No print job was submitted.');
  except
    on E: Exception do
    begin
      Writeln(E.ClassName + ': ' + E.Message);
      ExitCode := 1;
    end;
  end;
end.
