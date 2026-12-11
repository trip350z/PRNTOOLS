unit PT_Vdbprn;


interface

uses Windows, SysUtils, Printers;

type
  TVDBPrint = class(TObject)
  private
    function GetPaper: Integer;
    procedure SetPaper(PaperNo: Integer);
    function GetTTOption: Integer;
    procedure SetTTOption(Option: Integer);
    function GetPrinter: Integer;
    procedure SetPrinter(PrinterNo: Integer);
    function GetDefSource: Integer;
    procedure SetDefSource(Source: Integer);
    function GetPDFPrintName: string;
    procedure SetPDFPrintName(Source: string);
    procedure AccessMode(WriteMode: Boolean; Field: DWORD;
      var Value: Integer; PaperLength: Integer = 0; PaperWidth: Integer = 0);
  public
    constructor Create;
    property PaperSize: Integer read GetPaper write SetPaper;
    property TTOption: Integer read GetTTOption write SetTTOption;
    property PrinterIndex: Integer read GetPrinter write SetPrinter;
    property DefaultSource: Integer read GetDefSource write SetDefSource;
    property PDFPrintName: string read GetPDFPrintName write SetPDFPrintName;
    procedure SetUserPaperSize(Length, Width: Integer);
    procedure ResetUserPaperSize;
  end;

implementation

uses PT_D7Compat;

constructor TVDBPrint.Create;
begin
  inherited Create;
  // Construction must be safe at application/package initialization.
end;

procedure TVDBPrint.AccessMode(WriteMode: Boolean; Field: DWORD;
  var Value: Integer; PaperLength, PaperWidth: Integer);
var
  Device, Driver, Port: string;
  ModeHandle: THandle;
  Mode: PDeviceMode;
begin
  if Printer.Printers.Count = 0 then
    raise EPrinter.Create('No printer is installed.');
  GetVCLPrinterInfo(Device, Driver, Port, ModeHandle);
  if ModeHandle = 0 then
    raise EPrinter.Create('Printer returned no DEVMODE.');
  Mode := GlobalLock(ModeHandle);
  if Mode = nil then
    RaiseLastOSError;
  try
    if WriteMode then
    begin
      case Field of
        DM_PAPERSIZE: Mode^.dmPaperSize := Value;
        DM_DEFAULTSOURCE: Mode^.dmDefaultSource := Value;
        DM_TTOPTION: Mode^.dmTTOption := Value;
        DM_PAPERLENGTH or DM_PAPERWIDTH:
          begin
            Mode^.dmPaperSize := DMPAPER_USER;
            Mode^.dmPaperLength := PaperLength;
            Mode^.dmPaperWidth := PaperWidth;
            Mode^.dmFields := Mode^.dmFields or DM_PAPERSIZE;
          end;
        0:
          begin
            Mode^.dmFields := Mode^.dmFields and not
              (DM_PAPERLENGTH or DM_PAPERWIDTH);
            Mode^.dmPaperLength := 0;
            Mode^.dmPaperWidth := 0;
          end;
      end;
      Mode^.dmFields := Mode^.dmFields or Field;
      if Field = DM_PAPERSIZE then
        Mode^.dmFields := Mode^.dmFields and not
          (DM_PAPERLENGTH or DM_PAPERWIDTH);
    end
    else
      case Field of
        DM_PAPERSIZE: Value := Mode^.dmPaperSize;
        DM_DEFAULTSOURCE: Value := Mode^.dmDefaultSource;
        DM_TTOPTION: Value := Mode^.dmTTOption;
      end;
  finally
    GlobalUnlock(ModeHandle);
  end;
  if WriteMode then
    Printer.SetPrinter(PChar(Device), PChar(Driver), PChar(Port), ModeHandle);
end;

function TVDBPrint.GetPaper: Integer;
begin
  Result := 0;
  AccessMode(False, DM_PAPERSIZE, Result);
end;

procedure TVDBPrint.SetPaper(PaperNo: Integer);
begin
  if (PaperNo <= 0) or (PaperNo > High(SmallInt)) then
    raise ERangeError.Create('Invalid paper size.');
  AccessMode(True, DM_PAPERSIZE, PaperNo);
end;

function TVDBPrint.GetDefSource: Integer;
begin
  Result := 0;
  AccessMode(False, DM_DEFAULTSOURCE, Result);
end;

procedure TVDBPrint.SetDefSource(Source: Integer);
begin
  if (Source <= 0) or (Source > High(SmallInt)) then
    raise ERangeError.Create('Invalid paper source.');
  AccessMode(True, DM_DEFAULTSOURCE, Source);
end;

function TVDBPrint.GetTTOption: Integer;
begin
  Result := 0;
  AccessMode(False, DM_TTOPTION, Result);
end;

procedure TVDBPrint.SetTTOption(Option: Integer);
begin
  if (Option < DMTT_BITMAP) or (Option > DMTT_DOWNLOAD_OUTLINE) then
    raise ERangeError.Create('Invalid TrueType option.');
  AccessMode(True, DM_TTOPTION, Option);
end;

procedure TVDBPrint.SetUserPaperSize(Length, Width: Integer);
var
  Value: Integer;
begin
  if (Length <= 0) or (Width <= 0) or
    (Length > High(SmallInt)) or (Width > High(SmallInt)) then
    raise ERangeError.Create('Invalid custom paper dimensions.');
  Value := 0;
  AccessMode(True, DM_PAPERLENGTH or DM_PAPERWIDTH, Value, Length, Width);
end;

procedure TVDBPrint.ResetUserPaperSize;
var
  Value: Integer;
begin
  Value := 0;
  AccessMode(True, 0, Value);
end;

function TVDBPrint.GetPrinter: Integer;
begin
  Result := Printer.PrinterIndex;
end;

procedure TVDBPrint.SetPrinter(PrinterNo: Integer);
begin
  Printer.PrinterIndex := PrinterNo;
end;

function TVDBPrint.GetPDFPrintName: string;
var
  Device, Driver, Port: string;
  ModeHandle: THandle;
begin
  GetVCLPrinterInfo(Device, Driver, Port, ModeHandle);
  Result := Port;
end;

procedure TVDBPrint.SetPDFPrintName(Source: string);
var
  Device, Driver, Port: string;
  ModeHandle: THandle;
begin
  GetVCLPrinterInfo(Device, Driver, Port, ModeHandle);
  Printer.SetPrinter(PChar(Device), PChar(Driver), PChar(Source), ModeHandle);
end;

end.
