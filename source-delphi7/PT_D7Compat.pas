unit PT_D7Compat;

interface

uses Windows, SysUtils, Printers;

procedure GetVCLPrinterInfo(out Device, Driver, Port: string;
  var ModeHandle: THandle);
function AnsiCharBytes(const Value: string; Index: Integer): Integer;

implementation

procedure GetVCLPrinterInfo(out Device, Driver, Port: string;
  var ModeHandle: THandle);
const
  BufferChars = 32768;
begin
  // Delphi 7 exposes only the PChar overload. Use separate heap buffers.
  SetLength(Device, BufferChars);
  SetLength(Driver, BufferChars);
  SetLength(Port, BufferChars);
  Printer.GetPrinter(PChar(Device), PChar(Driver), PChar(Port), ModeHandle);
  SetLength(Device, StrLen(PChar(Device)));
  SetLength(Driver, StrLen(PChar(Driver)));
  SetLength(Port, StrLen(PChar(Port)));
end;

function AnsiCharBytes(const Value: string; Index: Integer): Integer;
begin
  Result := 0;
  if (Index < 1) or (Index > Length(Value)) then
    Exit;
  Result := 1;
  if IsDBCSLeadByteEx(932, Byte(Value[Index])) then
    if Index < Length(Value) then
      Result := 2;
end;

end.
