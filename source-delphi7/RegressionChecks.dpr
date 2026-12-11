program RegressionChecks;

{$APPTYPE CONSOLE}
{$RANGECHECKS ON}

uses
  Windows, SysUtils, Classes, Forms, PT_D7Compat,
  PT_PRNTOOL in 'PT_PRNTOOL.pas',
  PT_ImageOut in 'PT_ImageOut.pas',
  PT_Imagedsp in 'PT_Imagedsp.pas',
  PT_PRINTOUT in 'PT_PRINTOUT.PAS',
  PT_VDBPRN in 'PT_VDBPRN.PAS',
  PT_PRINTDLG in 'PT_PRINTDLG.PAS',
  PT_EDITFILE in 'PT_EDITFILE.PAS',
  PT_PFROM in 'PT_PFROM.PAS';

procedure Check(Condition: Boolean; const MessageText: string);
begin
  if not Condition then
    raise Exception.Create(MessageText);
end;

procedure CheckAnsiText;
var
  Text: string;
begin
  Text := #$93#$FA#$96#$7B + 'A'; // CP932: two Japanese glyphs plus ASCII.
  Check(AnsiCharBytes(Text, 1) = 2, 'First Japanese glyph was split');
  Check(AnsiCharBytes(Text, 3) = 2, 'Second Japanese glyph was split');
  Check(AnsiCharBytes(Text, 5) = 1, 'ASCII glyph length');
  Check(AnsiCharBytes(Text, 6) = 0, 'Past-end glyph length');
end;

procedure CheckFormResources;
var
  Progress: TNowPrintingdlg;
  Preview: TImageDispForm;
  Editor: TFomEditor;
  Viewer: TPfmViewForm;
  Settings: TStartPrintDlg;
begin
  Progress := TNowPrintingdlg.Create(nil);
  try
    Check(Assigned(Progress.CancelButton), 'Print progress DFM');
    // Suppress printer-dependent resize events while testing resource loading.
    NowPrintingDlg := Progress;
    Preview := TImageDispForm.Create(nil);
    try
      Check(Assigned(Preview.ImagePaintBox), 'Preview DFM');
      Check(Preview.ImageList1.Count > 0, 'Preview image resources');
    finally
      Preview.Free;
    end;
    Editor := TFomEditor.Create(nil);
    try
      Check(Assigned(Editor.Memo1), 'Editor DFM');
    finally
      Editor.Free;
    end;
    Viewer := TPfmViewForm.Create(nil);
    try
      Check(Assigned(Viewer.TopMarginSpin), 'Legacy viewer DFM');
    finally
      Viewer.Free;
    end;
    Settings := TStartPrintDlg.Create(nil);
    try
      Check(Assigned(Settings.PrintDialog), 'Print settings DFM');
    finally
      Settings.Free;
    end;
  finally
    NowPrintingDlg := nil;
    Progress.Free;
  end;
end;

procedure CheckComponentStreaming;
var
  Owner: TComponent;
  Original, Restored: TPrintTool;
  Stream, TextStream: TMemoryStream;
  TextData: AnsiString;
begin
  Owner := TComponent.Create(nil);
  try
    Original := TPrintTool.Create(Owner);
    Check(Original.Owner = Owner, 'Component owner was not assigned');
    Check(Owner.ComponentCount = 1, 'Owner does not contain PrintTool');
    Original.Name := 'PrintTool1';
    Original.PrinterIndex := 12345; // Stores configuration without a driver lookup.
    Check(Original.PrinterIndex = 12345, 'PrinterIndex must be deferred');
    Original.PDFPrinterName := 'stream-test.pdf';
    Check(Original.PDFPrinteName = 'stream-test.pdf', 'Legacy PDF alias');
    Original.LeftMargin := 37;
    Original.ShowPD := False;
    Stream := TMemoryStream.Create;
    try
      Stream.WriteComponent(Original);
      TextStream := TMemoryStream.Create;
      try
        Stream.Position := 0;
        ObjectBinaryToText(Stream, TextStream);
        SetLength(TextData, TextStream.Size);
        TextStream.Position := 0;
        if Length(TextData) > 0 then
          TextStream.ReadBuffer(TextData[1], Length(TextData));
        Check(Pos('WorkFile', string(TextData)) = 0,
          'Generated WorkFile must not be serialized');
      finally
        TextStream.Free;
      end;
      Stream.Position := 0;
      Restored := TPrintTool(Stream.ReadComponent(nil));
      try
        Check(Restored.Name = 'PrintTool1', 'Component name did not round-trip');
        Check(Restored.LeftMargin = 37, 'Published margin did not round-trip');
        Check(not Restored.ShowPD, 'Published Boolean did not round-trip');
        Check(Restored.PrinterIndex = 12345, 'Published printer did not round-trip');
        Check(Restored.PDFPrinterName = 'stream-test.pdf', 'PDF name did not round-trip');
        Check(Restored.WorkFile <> Original.WorkFile, 'Generated work file was reused');
      finally
        Restored.Free;
      end;
      Original.WorkFile := 'explicit-work.tmp';
      Stream.Clear;
      Stream.WriteComponent(Original);
      Stream.Position := 0;
      Restored := TPrintTool(Stream.ReadComponent(nil));
      try
        Check(Restored.WorkFile = 'explicit-work.tmp', 'Explicit WorkFile was not stored');
      finally
        Restored.Free;
      end;
    finally
      Stream.Free;
    end;
    Original.Free;
    Check(Owner.ComponentCount = 0, 'Destroyed component remains in owner');
    TPrintTool.Create(Owner); // Freed by Owner.Free below.
  finally
    Owner.Free;
  end;
end;

procedure Run;
var
  A, B: TPrintTool;
  Lines, Fields: TStringList;
  Folder, FileName, Line: string;
  fp: TextFile;
  Raised: Boolean;
  TempPath: array[0..MAX_PATH] of Char;
  WorkID: TGUID;
begin
  if GetTempPath(SizeOf(TempPath), TempPath) = 0 then
    RaiseLastOSError;
  CreateGUID(WorkID);
  Folder := IncludeTrailingPathDelimiter(TempPath) + 'PRNTOOL-' + GUIDToString(WorkID);
  ForceDirectories(Folder);
  FileName := IncludeTrailingPathDelimiter(Folder) + 'commands.tmp';
  A := TPrintTool.Create;
  try
    B := TPrintTool.Create;
    try
      Lines := TStringList.Create;
      try
        Fields := TStringList.Create;
        try
          A.PDFPrinteName := 'example.pdf';
          Check(A.PDFPrinteName = 'example.pdf', 'PDF getter');
          Check(B.PDFPrinteName = '', 'PDF state leaked between instances');
          Check(A.WorkFile <> B.WorkFile, 'Default work files collide');
          A.LeftMargin := 123;
          Check(B.LeftMargin = 0, 'Margin state leaked between instances');
          A.WorkFile := FileName;
          Raised := False;
          try
            A.DirectWrite('T1;2;test;');
          except
            on E: EInOutError do Raised := True;
          end;
          Check(Raised, 'Writing without BeginDoc must fail');
          A.BeginDoc;
          Raised := False;
          try
            A.BeginDoc;
          except
            on E: EInOutError do Raised := True;
          end;
          Check(Raised, 'Nested BeginDoc must fail');
          A.RoundBox(10, 20, 100, 200, 30, 40, 2, 1, 'R', 'W+', 0);
          A.EndDoc;
          Lines.LoadFromFile(FileName);
          Check(Lines.Count = 1, 'Unexpected blank command line');
          Fields.Delimiter := ';';
          Fields.DelimitedText := Lines[0];
          Check(Fields[0] = 'R10', 'RoundBox command');
          Check(Fields[4] = '30', 'RoundBox RX missing');
          Check(Fields[5] = '40', 'RoundBox RY missing');
          Check(Fields[6] = '2', 'RoundBox pen width shifted');

          Lines.Text := 'T1;1;first;' + sLineBreak + 'E' + sLineBreak;
          Lines.SaveToFile(FileName);
          Check(CountDataPages(FileName) = 1, 'Trailing E adds a blank page');
          Lines.Add('T1;1;second;');
          Lines.SaveToFile(FileName);
          Check(CountDataPages(FileName) = 2, 'Second page missing');
          AssignFile(fp, FileName);
          Reset(fp);
          try
            Check(SkipToCurrent(fp, 2, False), 'Cannot seek second page');
            Readln(fp, Line);
            Check(Line = 'T1;1;second;', 'Wrong second-page start');
            Reset(fp);
            Check(SkipToCurrent(fp, 3, True), 'Cannot cycle format');
            Readln(fp, Line);
            Check(Line = 'T1;1;first;', 'Wrong cyclic page start');
          finally
            CloseFile(fp);
          end;
        finally
          Fields.Free;
        end;
      finally
        Lines.Free;
      end;
    finally
      B.Free;
    end;
  finally
    A.Free;
    if FileExists(FileName) then
      DeleteFile(FileName);
    RemoveDir(Folder);
  end;
end;

begin
  try
    Application.Initialize;
    RegisterClass(TPrintTool);
    try
      CheckAnsiText;
      CheckFormResources;
      CheckComponentStreaming;
      Run;
    finally
      UnRegisterClass(TPrintTool);
    end;
    Writeln('All regression checks passed. No print job was submitted.');
  except
    on E: Exception do
    begin
      Writeln(E.ClassName + ': ' + E.Message);
      ExitCode := 1;
    end;
  end;
end.
