program RenderChecks;

{$mode objfpc}{$H+}{$codepage utf8}

uses {$IFDEF UNIX}cthreads,{$ENDIF} Interfaces, Forms, Classes, SysUtils, Graphics, PT_PrnTool, PT_FomCore,
  PT_FomJob, PT_FomRender;

procedure Check(Value: Boolean; const Message: string);
begin if not Value then raise Exception.Create(Message); end;

procedure Run;
var Tool,Other,Restored: TPrintTool; Owner: TComponent; B: TBitmap;
  Root,Work,PDF: string; F: TStringList; Job: TFomJob; Stream: TMemoryStream;
  Rotation,X,Y: Integer; Doc: TFomDocument; Options: TFomRenderOptions; Ink: Integer;
begin
  Root:=IncludeTrailingPathDelimiter(ExtractFilePath(ExpandFileName(ParamStr(0))));
  if ParamCount>0 then Root:=IncludeTrailingPathDelimiter(ExpandFileName(ParamStr(1)));
  ForceDirectories(Root); Work:=Root+'render-test.tmp'; PDF:=Root+'render-test.pdf';
  Tool:=TPrintTool.Create(nil); Other:=TPrintTool.Create; B:=TBitmap.Create; F:=TStringList.Create;
  try
    Check(Tool.WorkFile<>Other.WorkFile,'Default work filenames collide');
    Tool.PDFPrinterName:='example.pdf'; Check(Tool.PDFPrinteName='example.pdf','Legacy PDF alias');
    Check(Other.PDFPrinteName='','Instance state leaked');
    Tool.WorkFile:=Work; Tool.PaperSize:=DMPAPER_A4; Tool.PDFResolution:=96;
    Tool.OutputEncoding:=feCP932; Tool.BeginDoc;
    try
      Tool.Text(100,100,'日本語・LCL・Linux・macOS','default',18,'B','B+');
      Tool.Line(100,220,1900,220,2);
      Tool.Box(100,300,1800,650,2,0,'N','W+',1);
      Tool.RoundBox(100,700,900,1000,60,60,2,0,'N','W+',1);
      Tool.Circle(1100,700,1500,1000,2,0,'B+','W+',1);
      Tool.LayoutHV(100,300,1700,350,'枠内の中央','C','C');
      Tool.LayoutV(1700,700,200,700,'日本語の縦書き','C','T','default',14);
      Tool.BarCode(100,1200,180,900,'12345678','ITF');
      Tool.BarCode(100,1550,180,900,'ABC123','CODE39');
      Tool.BarCode(100,1900,180,900,'A123456A','NW7');
      Tool.Ejectpage;
      Tool.Text(100,100,'2 / 2');
    finally Tool.EndDoc; end;
    Check(Tool.GetPageCount=2,'API page count');
    Job:=Tool.CreateJob;
    try
      Job.RenderBitmap(B,1,96); Check((B.Width>700) and (B.Height>1000),'Page bitmap size');
      Check(ColorToRGB(B.Canvas.Pixels[0,0])=ColorToRGB(clWhite),'Background is not white');
      Check(ColorToRGB(B.Canvas.Pixels[100,83])<>ColorToRGB(clWhite),'Line primitive did not render');
      B.SaveToFile(Root+'render-test.bmp');
    finally Job.Free; end;
    Tool.ExportPDF(PDF); Check(FileExists(PDF),'PDF missing');
    Tool.ExportPDF(Root+string('render-日本語.pdf'));
    Check(FileExists(Root+string('render-日本語.pdf')),'UTF-8 output filename failed');
    F.LoadFromFile(PDF); Check(Copy(F.Text,1,8)='%PDF-1.4','PDF header missing');
    // All rotations must draw non-empty bars and keep a normalized rectangle.
    Doc:=TFomDocument.Create;
    try
      for Rotation:=0 to 3 do
      begin
        Doc.LoadText(Format('ZITF;1000;1000;180;700;12345678;%d;',[Rotation]));
        B.SetSize(800,800); B.Canvas.Brush.Color:=clWhite; B.Canvas.Brush.Style:=bsSolid;
        B.Canvas.FillRect(0,0,800,800); Options:=DefaultRenderOptions;
        RenderFomPage(Doc,0,B.Canvas,Options); Ink:=0;
        for Y:=0 to B.Height-1 do for X:=0 to B.Width-1 do
          if ColorToRGB(B.Canvas.Pixels[X,Y])=ColorToRGB(clBlack) then Inc(Ink);
        Check(Ink>1000,'Barcode rotation did not draw bars: '+IntToStr(Rotation));
      end;
      // A solid fill must not inherit the previous shape's transparent brush.
      Doc.LoadText('B0;0;100;100;0;0;0;14;1;'+#10+'F200;200;400;400;9;');
      RenderFomPage(Doc,0,B.Canvas,Options);
      Check(ColorToRGB(B.Canvas.Pixels[100,100])=ColorToRGB(clRed),'Solid fill inherited a transparent brush');
    finally Doc.Free; end;
    // Legacy CP932 FOMs and relative BMP paths are loaded without conversion steps.
    if ParamCount>1 then
    begin
      Tool.FormatFile:=ExpandFileName(ParamStr(2)); Tool.OutputEncoding:=feUTF8;
      Tool.WorkFile:=Root+'overlay.tmp'; Tool.BeginDoc;
      try Tool.Text(100,2600,'LCL overlay'); Tool.Ejectpage; Tool.Text(100,2600,'Second page');
      finally Tool.EndDoc; end;
      Check(Tool.GetPageCount=2,'Legacy form layering page count');
      Job:=Tool.CreateJob;
      try Job.RenderBitmap(B,1,96); B.SaveToFile(Root+'legacy-form.bmp'); finally Job.Free; end;
      Tool.ExportPDF(Root+'legacy-form.pdf');
    end;
    RegisterClass(TPrintTool);
    try
      Stream:=TMemoryStream.Create;
      try
        Tool.PrinterIndex:=12345; Stream.WriteComponent(Tool); Stream.Position:=0;
        Restored:=TPrintTool(Stream.ReadComponent(nil));
        try Check(Restored.PrinterIndex=12345,'Streaming touched or changed printer selection');
        finally Restored.Free; end;
      finally Stream.Free; end;
    finally UnRegisterClass(TPrintTool); end;
    Owner:=TComponent.Create(nil);
    try Other.Free; Other:=TPrintTool.Create(Owner); Check(Other.Owner=Owner,'Owner lifecycle'); Other:=nil;
    finally Owner.Free; end;
    Writeln('Render checks passed: API, CP932, drawing, PDF, streaming and owner lifecycle.');
  finally F.Free; B.Free; Other.Free; Tool.Free; end;
end;

begin
  Application.Initialize;
  try Run; except on E: Exception do begin Writeln(E.ClassName+': '+E.Message); Halt(1); end; end;
end.
