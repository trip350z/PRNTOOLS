unit PT_PngImage;

interface
uses Windows, SysUtils, Graphics;
procedure LoadPrintImage(Bitmap: TBitmap; const FileName: string);
implementation
type
  TGdiStartup = record
    Version: Cardinal;
    Callback: Pointer;
    SuppressThread, SuppressCodecs: BOOL;
  end;
function GdiplusStartup(var Token: Cardinal; const Input: TGdiStartup; Output: Pointer): Integer; stdcall; external 'gdiplus.dll';
procedure GdiplusShutdown(Token: Cardinal); stdcall; external 'gdiplus.dll';
function GdipCreateBitmapFromFile(Name: PWideChar; var Image: Pointer): Integer; stdcall; external 'gdiplus.dll';
function GdipCreateHBITMAPFromBitmap(Image: Pointer; var Handle: HBITMAP; Background: Cardinal): Integer; stdcall; external 'gdiplus.dll';
function GdipDisposeImage(Image: Pointer): Integer; stdcall; external 'gdiplus.dll';
procedure Check(Status: Integer);
begin
  if Status<>0 then raise EInvalidGraphic.CreateFmt('PNG decoding failed (GDI+ status %d).',[Status]);
end;
procedure LoadPrintImage(Bitmap: TBitmap; const FileName: string);
var Token: Cardinal; Input: TGdiStartup; Image: Pointer; Handle: HBITMAP; Name: WideString;
begin
  if not SameText(ExtractFileExt(FileName),'.png') then begin Bitmap.LoadFromFile(FileName); Exit; end;
  FillChar(Input,SizeOf(Input),0); Input.Version:=1; Token:=0;
  Check(GdiplusStartup(Token,Input,nil));
  try
    Image:=nil; Name:=WideString(FileName);
    Check(GdipCreateBitmapFromFile(PWideChar(Name),Image));
    try
      Handle:=0;
      Check(GdipCreateHBITMAPFromBitmap(Image,Handle,$FFFFFFFF));
      try Bitmap.Handle:=Handle; Handle:=0; Bitmap.PixelFormat:=pf24bit;
      finally if Handle<>0 then DeleteObject(Handle); end;
    finally GdipDisposeImage(Image); end;
  finally GdiplusShutdown(Token); end;
end;
end.
