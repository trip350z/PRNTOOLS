unit PT_FomPrint;

{$mode objfpc}{$H+}{$codepage utf8}

interface

uses Classes, SysUtils, Types, Math, Forms, Controls, StdCtrls, Dialogs,
  Printers, PrintersDlgs, OSPrinters, PT_FomCore, PT_FomJob;

function PrintFomJob(Job: TFomJob; PrinterIndex,Orientation,PaperSize: Integer;
  const PaperName,BinName,Title: string; ShowSettings,ShowProgress: Boolean): Boolean;

implementation

type
  TPrinterAccess=class(TPrinter);
  TProgressForm=class(TForm)
  public
    Cancelled,Running: Boolean;
    MessageLabel: TLabel;
    constructor Create(AOwner: TComponent); override;
    procedure CancelClick(Sender: TObject);
    procedure CloseCheck(Sender: TObject; var CanClose: Boolean);
  end;

var PrintActive: Boolean=False;

constructor TProgressForm.Create(AOwner: TComponent);
var Button: TButton;
begin
  inherited CreateNew(AOwner);
  Caption:='印刷'; Width:=360; Height:=140; Position:=poScreenCenter;
  BorderStyle:=bsDialog; OnCloseQuery:=@CloseCheck;
  MessageLabel:=TLabel.Create(Self); MessageLabel.Parent:=Self; MessageLabel.SetBounds(20,16,310,24);
  Button:=TButton.Create(Self); Button.Parent:=Self; Button.SetBounds(120,56,110,28);
  Button.Caption:='キャンセル'; Button.OnClick:=@CancelClick;
end;
procedure TProgressForm.CancelClick(Sender: TObject);
begin Cancelled:=True; end;
procedure TProgressForm.CloseCheck(Sender: TObject; var CanClose: Boolean);
begin Cancelled:=True; CanClose:=not Running; end;

function StandardPaper(Number: Integer): string;
begin
  case Number of
    1: Result:='Letter'; 5: Result:='Legal'; 8: Result:='A3'; 9: Result:='A4';
    11: Result:='A5'; 12: Result:='B4'; 13: Result:='B5';
    else raise EFomError.Create('Use PaperName for this native paper size.');
  end;
end;

function PrintFomJob(Job: TFomJob; PrinterIndex,Orientation,PaperSize: Integer;
  const PaperName,BinName,Title: string; ShowSettings,ShowProgress: Boolean): Boolean;
var Dlg: PrintersDlgs.TPrintDialog; Progress: TProgressForm;
  OldIndex,First,Last,Page,CopyCount,ManualCopies,Step,Total,PageTotal,I: Integer;
  Collate,Started: Boolean; TargetPaper,ActualPaper: string; PaperRect: TPaperRect;
  DPIX,DPIY: Integer;
begin
  Result:=False;
  if GetCurrentThreadID<>MainThreadID then raise EFomError.Create('Printing must run on the main LCL thread.');
  if PrintActive then raise EFomError.Create('Another print job is active.');
  if not Assigned(Printer) then raise EFomError.Create('Native printer backend is unavailable. Include Printer4Lazarus for this widgetset.');
  if Printer.Printers.Count=0 then raise EFomError.Create('No native printer is available.');
  OldIndex:=Printer.PrinterIndex; PrintActive:=True; Started:=False; Dlg:=nil; Progress:=nil;
  try
    Printer.PrinterIndex:=PrinterIndex;
    TargetPaper:=PaperName;
    if (TargetPaper='') and (PaperSize<>0) and (PaperSize<>256) then TargetPaper:=StandardPaper(PaperSize);
    if TargetPaper<>'' then
    begin
      ActualPaper:='';
      for I:=0 to Printer.PaperSize.SupportedPapers.Count-1 do
        if SameText(Printer.PaperSize.SupportedPapers[I],TargetPaper) then ActualPaper:=Printer.PaperSize.SupportedPapers[I];
      if ActualPaper='' then raise EFomError.Create('Printer does not advertise paper: '+TargetPaper);
      Printer.PaperSize.PaperName:=ActualPaper;
    end;
    if Orientation=1 then Printer.Orientation:=poLandscape else Printer.Orientation:=poPortrait;
    if PaperSize=256 then
    begin
      DPIX:=Printer.XDPI; DPIY:=Printer.YDPI;
      if (DPIX<=0) or (DPIY<=0) then raise EFomError.Create('Invalid printer resolution.');
      PaperRect.PhysicalRect:=Rect(0,0,Round(Job.Width10*DPIX/254),Round(Job.Height10*DPIY/254));
      PaperRect.WorkRect:=PaperRect.PhysicalRect;
      if not TPrinterAccess(Printer).DoSetPaperRect(PaperRect) then
        raise EFomError.Create('The native backend cannot set custom paper. Choose a supported PaperName.');
      Printer.PaperSize.PaperRect:=PaperRect;
    end;
    if BinName<>'' then
    begin
      if Printer.SupportedBins.IndexOf(BinName)<0 then raise EFomError.Create('Printer does not advertise bin: '+BinName);
      Printer.BinName:=BinName;
    end
    else Printer.RestoreDefaultBin;
    First:=1; Last:=Job.PageCount; CopyCount:=1; Collate:=True;
    if ShowSettings then
    begin
      Dlg:=PrintersDlgs.TPrintDialog.Create(nil);
      Dlg.Options:=[poPageNums]; Dlg.MinPage:=1; Dlg.MaxPage:=Last;
      Dlg.FromPage:=1; Dlg.ToPage:=Last;
      if not Dlg.Execute then Exit;
      if Dlg.PrintRange=prPageNums then begin First:=Dlg.FromPage; Last:=Dlg.ToPage; end;
      CopyCount:=Max(1,Dlg.Copies); Collate:=Dlg.Collate;
    end;
    if (First<1) or (Last<First) or (Last>Job.PageCount) then raise EFomError.Create('Invalid page range.');
    if (CopyCount>999) then raise EFomError.Create('Copies exceed 999.');
    if Printer.CanRenderCopies then begin Printer.Copies:=CopyCount; ManualCopies:=1; end
    else begin Printer.Copies:=1; ManualCopies:=CopyCount; end;
    DPIX:=Printer.XDPI; DPIY:=Printer.YDPI;
    if (DPIX<=0) or (DPIY<=0) then raise EFomError.Create('Invalid printer resolution.');
    PaperRect:=Printer.PaperSize.PaperRect;
    Printer.Title:=Title;
    if ShowProgress then begin Progress:=TProgressForm.Create(nil); Progress.Running:=True; Progress.Show; end;
    Started:=True; Printer.BeginDoc;
    PageTotal:=Last-First+1; Total:=PageTotal*ManualCopies;
    for Step:=0 to Total-1 do
    begin
      Application.ProcessMessages;
      if Application.Terminated then Break;
      if Assigned(Progress) and Progress.Cancelled then Break;
      if Printer.Aborted then Break;
      if Step>0 then Printer.NewPage;
      if Collate then Page:=First+(Step mod PageTotal) else Page:=First+(Step div ManualCopies);
      if Assigned(Progress) then Progress.MessageLabel.Caption:=Format('印刷中：%d / %d',[Step+1,Total]);
      Job.Render(Printer.Canvas,Page,DPIX,DPIY,
        -(PaperRect.WorkRect.Left-PaperRect.PhysicalRect.Left),
        -(PaperRect.WorkRect.Top-PaperRect.PhysicalRect.Top));
    end;
    if (Assigned(Progress) and Progress.Cancelled) or Printer.Aborted or Application.Terminated then Printer.Abort
    else begin Printer.EndDoc; Result:=True; end;
    Started:=False;
  finally
    try
      if Started and Printer.Printing then Printer.Abort;
    finally
      if Assigned(Progress) then begin Progress.Running:=False; Progress.Free; end;
      Dlg.Free;
      try Printer.PrinterIndex:=OldIndex; finally PrintActive:=False; end;
    end;
  end;
end;

end.
