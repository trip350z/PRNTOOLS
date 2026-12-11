program PngChecks;
{$APPTYPE CONSOLE}
uses SysUtils, Graphics, PT_PngImage;
var B:TBitmap;
begin
 B:=TBitmap.Create;
 try
  LoadPrintImage(B,ParamStr(1));
  if (B.Width<>20) or (B.Height<>20) then raise Exception.Create('PNG dimensions');
  if ColorToRGB(B.Canvas.Pixels[2,10])<>ColorToRGB(clRed) then raise Exception.Create('PNG red pixel');
  if ColorToRGB(B.Canvas.Pixels[17,10])<>ColorToRGB(clWhite) then raise Exception.Create('PNG white background');
  Writeln('Delphi 7 PNG load and white background passed.');
 finally B.Free; end;
end.
