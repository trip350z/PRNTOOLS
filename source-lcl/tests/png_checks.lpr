program PngChecks;
{$mode objfpc}{$H+}
uses {$IFDEF UNIX}cthreads,{$ENDIF} Interfaces, Forms, SysUtils, Graphics, PT_FomCore, PT_FomRender, PT_PrnTool;
var D: TFomDocument; B:TBitmap; O:TFomRenderOptions; T:TPrintTool;
begin
 Application.Initialize;
 D:=TFomDocument.Create; B:=TBitmap.Create; T:=TPrintTool.Create(nil);
 try
  D.LoadText('I0;0;200;200;'+ExpandFileName(ParamStr(1))+';');
  B.SetSize(200,200); B.Canvas.Brush.Color:=clBlue; B.Canvas.FillRect(0,0,200,200);
  O:=DefaultRenderOptions; O.DPIX:=254; O.DPIY:=254; RenderFomPage(D,0,B.Canvas,O);
  if ColorToRGB(B.Canvas.Pixels[25,100])<>ColorToRGB(clRed) then raise Exception.Create('PNG red pixel');
  if ColorToRGB(B.Canvas.Pixels[175,100])<>ColorToRGB(clBlue) then raise Exception.Create('PNG transparency');
  T.BeginDoc; try T.Image(100,100,1100,1100,ExpandFileName(ParamStr(1))); finally T.EndDoc; end;
  T.ExportPDF(ParamStr(2));
  Writeln('PNG load, alpha compositing and PDF export passed.');
 finally T.Free;B.Free;D.Free;end;
end.
