unit PT_PrintToolReg;

interface

procedure Register;

implementation

{$R PT_PrintToolReg.dcr}

uses
  Classes, DesignIntf, PT_PRNTOOL;

procedure Register;
begin
  RegisterComponents('PRNTools', [TPrintTool]);
end;

end.
