program GenerateSamples;

{$APPTYPE CONSOLE}

uses
  Windows, SysUtils, Classes, Graphics, Forms, PT_PRNTOOL;

procedure Generate(const Folder: string);
var
  Tool: TPrintTool;
  Bitmap: TBitmap;
  Base, ImageName: string;
  Page: Integer;
begin
  Base := IncludeTrailingPathDelimiter(ExpandFileName(Folder));
  ForceDirectories(Base);
  ImageName := Base + 'demo.bmp';
  Bitmap := TBitmap.Create;
  try
    Bitmap.PixelFormat := pf24bit;
    Bitmap.Width := 240;
    Bitmap.Height := 120;
    Bitmap.Canvas.Brush.Color := clNavy;
    Bitmap.Canvas.FillRect(Rect(0, 0, 240, 120));
    Bitmap.Canvas.Font.Name := 'Arial';
    Bitmap.Canvas.Font.Size := 24;
    Bitmap.Canvas.Font.Color := clWhite;
    Bitmap.Canvas.TextOut(20, 40, 'PRNTOOL');
    Bitmap.SaveToFile(ImageName);
  finally
    Bitmap.Free;
  end;

  Tool := TPrintTool.Create(nil);
  try
    Tool.WorkFile := Base + 'demo.fom';
    Tool.BeginDoc;
    try
      Tool.DirectWrite('* Fixed form; CP932 text; A4 portrait.');
      Tool.DirectWrite('P2100;2970;');
      Tool.DirectWrite('M0;0;');
      Tool.DirectWrite('D0;0;');
      // Start each page with a solid white brush, then demonstrate FillBox.
      Tool.Box(100, 100, 1900, 2800, 0, 5, 'N', 'W+', 0);
      Tool.FillBox(100, 350, 1900, 550, 'W');
      Tool.Layout(100, 130, 1800, '印刷コマンドのサンプル', 'C',
        'ＭＳ ゴシック', 20, 'B', 'B+');
      Tool.Line(100, 300, 1900, 300, 2, 0, 'N');
      Tool.Text(150, 400, '固定フォームと可変データを重ねます',
        'ＭＳ 明朝', 12);
      Tool.Box(100, 600, 1900, 850, 2, 0, 'N', 'W+', 1);
      Tool.LayoutHV(100, 600, 1800, 250, '縦横中央の横書き', 'C', 'C');
      Tool.RoundBox(100, 950, 900, 1250, 80, 80, 2, 0, 'N', 'W+', 1);
      Tool.LayoutHV(100, 950, 800, 300, '角丸長方形', 'C', 'C');
      Tool.Circle(1050, 950, 1450, 1250, 2, 0, 'B+', 'W+', 1);
      Tool.LayoutV(1700, 950, 200, 700, '日本語の縦書き', 'C', 'T',
        'ＭＳ 明朝', 12, '', 'N', '0', 10);
      Tool.Image(100, 1400, 700, 1700, ImageName);
      Tool.LineText(35, 800, 700, '行番号による配置', 6, 'L');
      Tool.Text(100, 1850, 'ITF / CODE39 / NW7', 'ＭＳ ゴシック', 12, 'B');
      Tool.BarCode(100, 1950, 140, 700, '12345678', 'ITF', 0);
      Tool.BarCode(1000, 1950, 140, 800, 'ABC123', 'CODE39', 0);
      Tool.BarCode(100, 2200, 140, 700, 'A123456A', 'NW7', 0);
      Tool.Line(100, 2450, 1900, 2450, 2, 0, 'N');
    finally
      Tool.EndDoc;
    end;

    Tool.WorkFile := Base + 'demo.tmp';
    Tool.BeginDoc;
    try
      for Page := 1 to 2 do
      begin
        Tool.Text(150, 2550, '可変データ：第' + IntToStr(Page) + 'ページ',
          'ＭＳ 明朝', 14, 'B', 'R+');
        Tool.Layout(100, 2700, 1800, IntToStr(Page) + ' / 2', 'R');
        if Page < 2 then
          Tool.Ejectpage;
      end;
    finally
      Tool.EndDoc;
    end;
    Writeln('Generated: ' + Base + 'demo.fom');
    Writeln('Generated: ' + Base + 'demo.tmp');
    Writeln('Generated: ' + ImageName);
    Writeln('No preview was opened and no print job was submitted.');
  finally
    Tool.Free;
  end;
end;

begin
  try
    Application.Initialize;
    if ParamCount > 0 then
      Generate(ParamStr(1))
    else
      Generate('examples\generated');
  except
    on E: Exception do
    begin
      Writeln(E.ClassName + ': ' + E.Message);
      ExitCode := 1;
    end;
  end;
end.
