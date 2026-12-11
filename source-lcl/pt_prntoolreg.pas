unit PT_PrnToolReg;

{$mode objfpc}{$H+}

interface

procedure Register;

implementation

uses Classes, LResources, PT_PrnTool;

procedure Register;
begin RegisterComponents('PRNTools',[TPrintTool]); end;

initialization
  {$I prntool.lrs}
end.
