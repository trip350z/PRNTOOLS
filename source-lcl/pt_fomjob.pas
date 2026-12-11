unit PT_FomJob;

{$mode objfpc}{$H+}{$codepage utf8}

interface

uses Classes, SysUtils, Math, Graphics, PT_FomCore, PT_FomRender;

type
  TFomJob = class
  public
    FormDoc, DataDoc: TFomDocument;
    Width10, Height10, Top10, Left10: Integer;
    PrintForm, ApplyLegacyDrop: Boolean;
    FallbackFont, ImageDirectory: string;
    constructor Create;
    destructor Destroy; override;
    procedure Load(const FormFile, DataFile: string; Encoding: TFomEncoding);
    function PageCount: Integer;
    procedure Render(Canvas: TCanvas; Page: Integer; DPIX,DPIY: Double;
      OriginX: Integer = 0; OriginY: Integer = 0; Preview: Boolean = False);
    procedure RenderBitmap(Bitmap: TBitmap; Page,DPI: Integer; Preview: Boolean = False);
  end;

implementation

constructor TFomJob.Create;
begin
  inherited Create; FormDoc:=TFomDocument.Create; DataDoc:=TFomDocument.Create;
  Width10:=2100; Height10:=2970; PrintForm:=True; FallbackFont:='default';
end;
destructor TFomJob.Destroy;
begin DataDoc.Free; FormDoc.Free; inherited Destroy; end;
procedure TFomJob.Load(const FormFile, DataFile: string; Encoding: TFomEncoding);
begin
  if FormFile<>'' then FormDoc.LoadFromFile(FormFile,Encoding) else FormDoc.LoadText('');
  if DataFile='' then raise EFomError.Create('WorkFile is empty.');
  DataDoc.LoadFromFile(DataFile,Encoding);
end;
function TFomJob.PageCount: Integer;
var FormPages: Integer;
begin
  Result:=DataDoc.PageCount;
  if PrintForm then begin
    FormPages:=FormDoc.PageCount;
    Result:=Max(FormPages,((Result+FormPages-1) div FormPages)*FormPages);
  end;
end;
procedure TFomJob.Render(Canvas: TCanvas; Page: Integer; DPIX,DPIY: Double;
  OriginX, OriginY: Integer; Preview: Boolean);
var Options: TFomRenderOptions;
begin
  if (Page<1) or (Page>PageCount) then raise EFomError.Create('Page is outside the job.');
  Options:=DefaultRenderOptions; Options.DPIX:=DPIX; Options.DPIY:=DPIY;
  Options.MarginTop:=Top10; Options.MarginLeft:=Left10;
  Options.OriginX:=OriginX; Options.OriginY:=OriginY;
  Options.FallbackFont:=FallbackFont; Options.ImageDirectory:=ImageDirectory;
  Options.ApplyLegacyDrop:=ApplyLegacyDrop;
  if PrintForm then RenderFomPage(FormDoc,(Page-1) mod FormDoc.PageCount,Canvas,Options);
  RenderFomPage(DataDoc,Page-1,Canvas,Options);
end;
procedure TFomJob.RenderBitmap(Bitmap: TBitmap; Page,DPI: Integer; Preview: Boolean);
var W,H: Integer;
begin
  if (DPI<36) or (DPI>600) then raise EFomError.Create('DPI must be 36..600.');
  W:=Round(Width10*DPI/254); H:=Round(Height10*DPI/254);
  if (W<1) or (H<1) or (Int64(W)*H>32000000) then raise EFomError.Create('Page bitmap exceeds the 32 megapixel limit.');
  Bitmap.PixelFormat:=pf24bit; Bitmap.SetSize(W,H);
  Bitmap.Canvas.Brush.Style:=bsSolid; Bitmap.Canvas.Brush.Color:=clWhite;
  Bitmap.Canvas.FillRect(0,0,W,H);
  Render(Bitmap.Canvas,Page,DPI,DPI,0,0,Preview);
end;

end.
