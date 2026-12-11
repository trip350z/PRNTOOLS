unit PT_PRINTOUT;

interface

uses Windows, SysUtils, Classes,
  Forms, Dialogs, Controls, StdCtrls, Buttons,
  ExtCtrls, Printers, PT_ImageOut, PT_PrintDlg;

type
  TNowPrintingdlg = class(TForm)
    CancelButton: TBitBtn;
    Timer: TTimer;
    Panel1: TPanel;
    PrintMessage: TLabel;
    PageMessage: TLabel;
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure CancelButtonClick(Sender: TObject);
    procedure PrintStart(Sender: TObject);
    procedure CheckClose(Sender: TObject; var CanClose: Boolean);
  private
    FError: string;
    procedure PrintRun;
  end;

var
  NowPrintingDlg: TNowPrintingdlg;
  ScalPrintFom: Boolean;

function ScalPrint(FormatFName, DataFName, PrintMessage: PChar;
  PaperSize, Orient, TMargin, LMargin, Source: Integer;
  PrintFom, AShowSettings: Boolean; PrinterNo, PrintDialog,
  PDFPrint: Integer; PDFPrintName: string): WordBool;

implementation

{$R *.DFM}

uses PT_D7Compat, PT_Imagedsp;

var
  PrinterAborted: Boolean;
  PrintActive: Boolean;
  OldPrinter: Integer;
  Device, Driver, Port: string;
  ModeHandle: THandle;
  SavedPDFPort: string;
  PortChanged: Boolean;

function ScalPrint(FormatFName, DataFName, PrintMessage: PChar;
  PaperSize, Orient, TMargin, LMargin, Source: Integer;
  PrintFom, AShowSettings: Boolean; PrinterNo, PrintDialog,
  PDFPrint: Integer; PDFPrintName: string): WordBool;
begin
  Result := False;
  if GetCurrentThreadId <> MainThreadID then
    raise EPrinter.Create('Printing must run on the main VCL thread.');
  if PrintActive then
    raise EPrinter.Create('A print job is already active.');
  if Printer.Printers.Count = 0 then
    raise EPrinter.Create('No printer is installed.');
  if (DataFName = nil) or (string(DataFName) = '') then
    raise EInOutError.Create('DataFileName is empty.');
  if not FileExists(string(DataFName)) then
    raise EInOutError.CreateFmt('Data file not found: %s', [string(DataFName)]);
  if FormatFName <> nil then
    if (string(FormatFName) <> '') and not FileExists(string(FormatFName)) then
      raise EInOutError.CreateFmt('Format file not found: %s', [string(FormatFName)]);

  if Assigned(ImageDispForm) then
    if (FormatFileName <> string(FormatFName)) or
      (DataFileName <> string(DataFName)) then
      raise EPrinter.Create('Close the current preview before printing another job.');
  OldPrinter := Printer.PrinterIndex;
  PrintActive := True;
  PortChanged := False;
  try
    PrinterAborted := False;
    FormatFileName := string(FormatFName);
    DataFileName := string(DataFName);
    UserTopMargin := TMargin;
    UserLeftMargin := LMargin;
    ScalPrintFom := PrintFom;
    if PDFPrint = 1 then
    begin
      PrinterNo := Printer.Printers.IndexOf('Microsoft Print to PDF');
      if PrinterNo < 0 then
        raise EPrinter.Create('Microsoft Print to PDF is not installed.');
    end;
    Printer.PrinterIndex := PrinterNo;
    if PaperSize > 0 then
      VDB7Prn.PaperSize := PaperSize;
    if Source > 0 then
      VDB7Prn.DefaultSource := Source;
    if Orient = 1 then
      Printer.Orientation := poLandscape
    else
      Printer.Orientation := poPortrait;

    StartPrintDlg := TStartPrintDlg.Create(Application);
    try
      StartPrintDlg.PrintDialog.Options := [poPageNums];
      StartPrintDlg.PrintDialog.MinPage := 1;
      // Format pages can outnumber data pages (including an empty data file).
      if PrintFom then
        CountFormPages
      else
        FormPageNo := CountDataPages(DataFileName);
      StartPrintDlg.PrintDialog.MaxPage := FormPageNo;
      StartPrintDlg.PrintDialog.FromPage := 1;
      StartPrintDlg.PrintDialog.ToPage := FormPageNo;
      if AShowSettings then
        if not StartPrintDlg.PrintDialog.Execute then
          Exit;
      if PDFPrint = 1 then
        if Printer.PrinterIndex <> PrinterNo then
          raise EPrinter.Create('PDF output requires Microsoft Print to PDF.');
      if PDFPrint = 1 then
        if PDFPrintName <> '' then
        begin
          GetVCLPrinterInfo(Device, Driver, Port, ModeHandle);
          SavedPDFPort := Port;
          VDB7Prn.PDFPrintName := PDFPrintName;
          PortChanged := True;
        end;
      NowPrintingDlg := TNowPrintingdlg.Create(Application);
      try
        NowPrintingDlg.PrintMessage.Caption := string(PrintMessage);
        NowPrintingDlg.CancelButton.Kind := bkCustom;
        NowPrintingDlg.CancelButton.ModalResult := mrNone;
        NowPrintingDlg.Timer.Enabled := False;
        NowPrintingDlg.OnCloseQuery := NowPrintingDlg.CheckClose;
        if PrintDialog = 0 then
        begin
          NowPrintingDlg.Timer.OnTimer := NowPrintingDlg.PrintStart;
          NowPrintingDlg.Timer.Enabled := True;
          NowPrintingDlg.ShowModal;
          if NowPrintingDlg.FError <> '' then
            raise EPrinter.Create(NowPrintingDlg.FError);
        end
        else
          NowPrintingDlg.PrintRun;
        Result := not PrinterAborted;
      finally
        FreeAndNil(NowPrintingDlg);
      end;
    finally
      StartPrintDlg.Free;
    end;
  finally
    PrintActive := False;
    if PortChanged then
    begin
      VDB7Prn.PDFPrintName := '';
      SetVCLPrinterInfo(Device, Driver, SavedPDFPort, ModeHandle);
    end;
    Printer.PrinterIndex := OldPrinter;
  end;
end;

procedure TNowPrintingdlg.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_ESCAPE then
    CancelButtonClick(Self);
end;

procedure TNowPrintingdlg.CancelButtonClick(Sender: TObject);
begin
  PrinterAborted := True;
  Close;
end;

procedure TNowPrintingdlg.PrintStart(Sender: TObject);
begin
  Timer.Enabled := False;
  PrintRun;
end;

procedure TNowPrintingdlg.CheckClose(Sender: TObject; var CanClose: Boolean);
begin
  if not PrinterAborted then
    CanClose := (PrintActive = false)
  else
    CanClose := True;
end;

procedure TNowPrintingdlg.PrintRun;
var
  F: TextFile;
  S: string;
begin
  try
    if Assigned(Printer) and not Printer.Abortable then
      raise EPrinter.Create('Cannot print to this printer.');
    if (FormatFileName <> '') and FileExists(FormatFileName) then
    begin
      AssignFile(F, FormatFileName);
      Reset(F);
      while not EOF(F) do
      begin
        ReadLn(F, S);
        if S <> '' then
          PrintLine(S);
      end;
      CloseFile(F);
    end;
    if FileExists(DataFileName) then
    begin
      AssignFile(F, DataFileName);
      Reset(F);
      while not EOF(F) do
      begin
        ReadLn(F, S);
        if S <> '' then
          PrintLine(S);
      end;
      CloseFile(F);
    end;
  except
    on E: Exception do
    begin
      FError := E.Message;
      Printer.Abort;
    end;
  end;
end;

end.