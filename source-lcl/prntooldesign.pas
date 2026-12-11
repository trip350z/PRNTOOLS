{ This file was automatically created by Lazarus. Do not edit!
  This source is only used to compile and install the package.
 }

unit PRNToolDesign;

{$warn 5023 off : no warning about unused units}
interface

uses
  PT_PrnToolReg, LazarusPackageIntf;

implementation

procedure Register;
begin
  RegisterUnit('PT_PrnToolReg', @PT_PrnToolReg.Register);
end;

initialization
  RegisterPackage('PRNToolDesign', @Register);
end.
