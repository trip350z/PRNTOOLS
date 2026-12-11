unit PT_FomPreview;

{$mode objfpc}{$H+}{$codepage utf8}

interface

uses Classes, SysUtils, Math, Forms, Controls, StdCtrls, ExtCtrls, Dialogs,
  Graphics, PT_PrnTool, PT_FomJob;

procedure ShowFomPreview(Tool: TPrintTool; Left,Top,Width,Height: Integer);

implementation

type
  TPreviewForm=class(TForm)
  private
    FTool: TPrintTool;
    FJob: TFomJob;
    FPage: Integer;
    FImage: TImage;
    FStatus: TLabel;
    FZoom: TComboBox;
    procedure RefreshPage(Sender: TObject);
    procedure PreviousClick(Sender: TObject);
    procedure NextClick(Sender: TObject);
    procedure PrintClick(Sender: TObject);
    procedure PDFClick(Sender: TObject);
  public
    constructor CreatePreview(Tool: TPrintTool);
    destructor Destroy; override;
  end;

constructor TPreviewForm.CreatePreview(Tool: TPrintTool);
var Panel: TPanel; Scroll: TScrollBox; Button: TButton;
  procedure AddButton(const Text: string; X,W: Integer; Handler: TNotifyEvent);
  begin
    Button:=TButton.Create(Self); Button.Parent:=Panel; Button.Caption:=Text;
    Button.SetBounds(X,6,W,30); Button.OnClick:=Handler;
  end;
begin
  inherited CreateNew(nil); FTool:=Tool; FJob:=Tool.CreateJob; FPage:=1;
  Caption:=Tool.ViewTitle; if Caption='' then Caption:='PRNTOOL プレビュー';
  Width:=960; Height:=760; Position:=poScreenCenter;
  Panel:=TPanel.Create(Self); Panel.Parent:=Self; Panel.Align:=alTop; Panel.Height:=42;
  AddButton('前へ',8,70,@PreviousClick); AddButton('次へ',82,70,@NextClick);
  AddButton('印刷...',160,90,@PrintClick); AddButton('PDF保存...',260,100,@PDFClick);
  FZoom:=TComboBox.Create(Self); FZoom.Parent:=Panel; FZoom.SetBounds(380,8,100,25);
  FZoom.Style:=csDropDownList; FZoom.Items.Add('50'); FZoom.Items.Add('75');
  FZoom.Items.Add('100'); FZoom.Items.Add('150'); FZoom.Items.Add('200');
  FZoom.ItemIndex:=1; FZoom.OnChange:=@RefreshPage;
  FStatus:=TLabel.Create(Self); FStatus.Parent:=Self; FStatus.Align:=alBottom;
  FStatus.AutoSize:=False; FStatus.Height:=28;
  Scroll:=TScrollBox.Create(Self); Scroll.Parent:=Self; Scroll.Align:=alClient;
  Scroll.Color:=clGray;
  FImage:=TImage.Create(Self); FImage.Parent:=Scroll; FImage.SetBounds(12,12,10,10);
  FImage.AutoSize:=True; RefreshPage(nil);
end;
destructor TPreviewForm.Destroy;
begin FJob.Free; inherited Destroy; end;
procedure TPreviewForm.RefreshPage(Sender: TObject);
var Bitmap: TBitmap; DPI: Integer;
begin
  DPI:=EnsureRange(Round(Screen.PixelsPerInch*StrToIntDef(FZoom.Text,100)/100),36,600);
  Bitmap:=TBitmap.Create;
  try FJob.RenderBitmap(Bitmap,FPage,DPI); FImage.Picture.Bitmap.Assign(Bitmap); finally Bitmap.Free; end;
  FStatus.Caption:=Format(string('  ページ %d / %d    倍率 %s%%    印字位置はプリンタ・フォントによって異なります。'),[FPage,FJob.PageCount,FZoom.Text]);
end;
procedure TPreviewForm.PreviousClick(Sender: TObject);
begin if FPage>1 then begin Dec(FPage); RefreshPage(nil); end; end;
procedure TPreviewForm.NextClick(Sender: TObject);
begin if FPage<FJob.PageCount then begin Inc(FPage); RefreshPage(nil); end; end;
procedure TPreviewForm.PrintClick(Sender: TObject);
begin if not FTool.PrintStart then FStatus.Caption:='印刷はキャンセルされました。'; end;
procedure TPreviewForm.PDFClick(Sender: TObject);
var Dialog: TSaveDialog;
begin
  Dialog:=TSaveDialog.Create(Self);
  try
    Dialog.Filter:='PDF files|*.pdf'; Dialog.DefaultExt:='pdf';
    Dialog.Options:=Dialog.Options+[ofOverwritePrompt];
    if Dialog.Execute then begin FTool.ExportPDF(Dialog.FileName); FStatus.Caption:=string('保存しました：')+Dialog.FileName; end;
  finally Dialog.Free; end;
end;

procedure ShowFomPreview(Tool: TPrintTool; Left,Top,Width,Height: Integer);
var Form: TPreviewForm;
begin
  Form:=TPreviewForm.CreatePreview(Tool);
  try
    if (Left>=0) or (Top>=0) then
    begin Form.Position:=poDesigned; if Left>=0 then Form.Left:=Left; if Top>=0 then Form.Top:=Top; end;
    if Width>0 then Form.Width:=Width; if Height>0 then Form.Height:=Height;
    Form.ShowModal;
  finally Form.Free; end;
end;

end.
