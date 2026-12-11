unit PT_IMAGEDSP;


interface

uses SysUtils, Windows, Graphics, Forms, Dialogs, StdCtrls, Buttons, ExtCtrls,
  Menus, Printers, Classes, Controls, ImgList, ComCtrls, ToolWin,
  PT_ImageOut, PT_PrintOut;

type
  TImageDispForm = class(TForm)
    ImagePaintScrollBox: TScrollBox;
    Panel2: TPanel;
    PrinterSetupDialog: TPrinterSetupDialog;
    Panel3: TPanel;
    Menu: TMainMenu;
    File_Menu: TMenuItem;
    Close_Menu: TMenuItem;
    View_Menu: TMenuItem;
    MenuZoom100: TMenuItem;
    MenuZoom80: TMenuItem;
    MenuZoom50: TMenuItem;
    MenuZoom30: TMenuItem;
    MenuZoom150: TMenuItem;
    MenuZoom200: TMenuItem;
    Option_Menu: TMenuItem;
    SpeedBar_Menu: TMenuItem;
    FullScreen_Menu: TMenuItem;
    N2: TMenuItem;
    PrinterSetup_Menu: TMenuItem;
    Print_Menu: TMenuItem;
    PaperPanel: TPanel;
    ImagePaintBox: TPaintBox;
    KeyIn: TEdit;
    ESCButton: TButton;
    SpeedBar: TToolBar;
    ToolButton1: TToolButton;
    CloseButton: TToolButton;
    ToolButton3: TToolButton;
    PrintSetupButton: TToolButton;
    PrintButton: TToolButton;
    ToolButton6: TToolButton;
    DispZoom: TEdit;
    ToolButton7: TToolButton;
    ZoomInButton: TToolButton;
    ZoomOutButton: TToolButton;
    ToolButton10: TToolButton;
    PrevPage: TToolButton;
    NextPage: TToolButton;
    ToolButton13: TToolButton;
    WherePage: TEdit;
    ImageList1: TImageList;
    procedure ImagePaintBoxPaint(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure MenuZoomClick(Sender: TObject);
    procedure ZoomDisp(Sender: TObject);
    procedure ZoomMenuChecked;
    procedure FormResize(Sender: TObject);
    procedure SpeedBar_MenuClick(Sender: TObject);
    procedure FullScreen_MenuClick(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure KeyInKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure ESCButtonClick(Sender: TObject);
    procedure Top_PageClick(Sender: TObject);
    procedure Bottom_PageClick(Sender: TObject);
    procedure Selected_PageClick(Sender: TObject);
    procedure CloseButtonClick(Sender: TObject);
    procedure PrintSetupButtonClick(Sender: TObject);
    procedure PrintButtonClick(Sender: TObject);
    procedure ZoomInButtonClick(Sender: TObject);
    procedure ZoomOutButtonClick(Sender: TObject);
    procedure PrevPageClick(Sender: TObject);
    procedure NextPageClick(Sender: TObject);
  private
  public
  end;

  TBigHintWindow = class(THintWindow)
    constructor Create(AOwner: TComponent); override;
  end;

var
  ImageDispForm: TImageDispForm;
  FormatFileName, DataFileName: string;
  NowPainting: Boolean;
  FormHeight, FormWidth, FormTop, FormLeft, Zoom: Integer;
  LeftMargin, TopMargin, UserLeftMargin, UserTopMargin: Integer;
procedure PrintImageDisp(FormCaption, FormatFName, DataFName: PChar;
  PaperSize, Orient, TMargin, LMargin, Source, WX, WY, WX2, WY2: Integer;
  PrintFom, FShowSettings: Boolean; PDFPrintName: string);

procedure PrintSettings;

implementation

{$R *.DFM}

var
  UserPFom, UserSSet: Boolean;

  { ***************************************************************************** }
  {
    {    印刷ﾌﾟﾚﾋﾞｭｰ表示                           PrintImageDisp
    {
    {    引数    PChar      FormCaption            印刷ﾌﾟﾚﾋﾞｭｰﾌｫｰﾑのCaption設定
    {            PChar      FormatFName            印刷ﾌｫｰﾏｯﾄﾌｧｲﾙ名
    {            PChar      DataFName              印刷ﾃﾞｰﾀﾌｧｲﾙ名
    {            Integer    PaperSize              用紙サイズ番号
    {            Integer    Orient                 用紙向き(0:縦 1:横)
    {            Integer    TMargin                上ﾏｰｼﾞﾝ
    {            Integer    LMargin                左ﾏｰｼﾞﾝ
    {            Integer    WX                     ﾌｫｰﾑ表示開始X位置
    {            Integer    WY                     ﾌｫｰﾑ表示開始Y位置
    {            Integer    WX2                    ﾌｫｰﾑ表示終了X位置
    {            Integer    WY2                    ﾌｫｰﾑ表示終了Y位置
    {
    {***************************************************************************** }
procedure PrintImageDisp(FormCaption, FormatFName, DataFName: PChar;
  PaperSize, Orient, TMargin, LMargin, Source, WX, WY, WX2, WY2: Integer;
  PrintFom, FShowSettings: Boolean; PDFPrintName: string);
begin
  if GetCurrentThreadId <> MainThreadID then
    raise EInvalidOperation.Create('Preview must run on the main VCL thread.');
  if Assigned(ImageDispForm) or Assigned(NowPrintingDlg) then
    raise EInvalidOperation.Create('A preview or print job is already active.');
  FormatFileName := StrPas(FormatFName);
  DataFileName := StrPas(DataFName);
  UserTopMargin := TMargin;
  UserLeftMargin := LMargin;
  UserPFom := PrintFom;
  { BORLAND SUZUKI: 印刷設定ﾀﾞｲｱﾛｸﾞ表示選択ﾌﾟﾛﾊﾟﾃｨを変数に受け取る }
  UserSSet := FShowSettings;

  if PaperSize > 0 then
    VDB7Prn.PaperSize := PaperSize;
  if Orient = 1 then
    Printer.Orientation := poLandscape
  else
    Printer.Orientation := poPortrait;
  if Source > 0 then
    VDB7Prn.DefaultSource := Source;
  ImageDispForm := TImageDispForm.Create(Application);
  try
    with ImageDispForm do
    begin
      { 表示位置指定 }
      if ((WX >= 0) or (WY >= 0)) then
      begin
        Position := poDefaultSizeOnly;
        if WY >= 0 then Top := WY;
        if WX >= 0 then Left := WX;
      end;
      { 表示の大きさ指定 }
      if ((WX2 > 0) or (WY2 > 0)) then
      begin
        Position := poDesigned;
        if WY2 > 0 then Height := WY2;
        if WX2 > 0 then Width := WX2;
      end;
      { Caption }
      if (Length(StrPas(FormCaption)) > 0) then
        Caption := StrPas(FormCaption);

      { 用紙設定 }
      if (PaperSize > 0) then
      begin
        VDb7Prn.PaperSize := PaperSize;
      end;
      { 用紙向き }
      if (Orient = 1) then
        Printer.Orientation := poLandscape
      else
        Printer.Orientation := poPortrait;
      { 用紙トレイ }
      if (Source > 0) then
      begin
        VDb7Prn.DefaultSource := Source;
      end;

      ShowModal; { ﾌｫｰﾑ表示 }
    end;
  finally
    FreeAndNil(ImageDispForm);
  end;
end;

{ ***************************************************************************** }
{
  {  OnPint処理
  {
  {***************************************************************************** }
procedure TImageDispForm.ImagePaintBoxPaint(Sender: TObject);
var
  XPixel, YPixel: Real;
  FormatFile, DataFile: TextFile;
  FormatOpen, DataOpen: Boolean;
begin
  if Assigned(NowPrintingDlg) then
    Exit;
  if NowPainting then
    Exit;
  NowPainting := True;
  FormatOpen := False;
  DataOpen := False;
  try
    if FormatFileName <> '' then
    begin
      AssignFile(FormatFile, FormatFileName);
      Reset(FormatFile);
      FormatOpen := True;
    end;
    if DataFileName = '' then
      raise EInOutError.Create('DataFileName is empty.');
    AssignFile(DataFile, DataFileName);
    Reset(DataFile);
    DataOpen := True;
    XPixel := PixelsPerInch / 254;
    YPixel := PixelsPerInch / 254;
    with ImagePaintBox.Canvas do
    begin
      Brush.Color := clWhite;
      Brush.Style := bsSolid;
      Pen.Style := psDot;
      Pen.Color := clBlue;
      Rectangle(0, 0, ImagePaintBox.Width - 1, ImagePaintBox.Height - 1);
      Pen.Style := psSolid;
      Pen.Color := clBlack;
    end;
    if FormatOpen then
      if SkipToCurrent(FormatFile, CFormPageNo, True) then
        ImageOutPut(FormatFile, ImagePaintBox.Canvas, XPixel, YPixel, Zoom);
    if SkipToCurrent(DataFile, CFormPageNo, False) then
      ImageOutPut(DataFile, ImagePaintBox.Canvas, XPixel, YPixel, Zoom);
  finally
    try
      if DataOpen then
        CloseFile(DataFile);
    finally
      try
        if FormatOpen then
          CloseFile(FormatFile);
      finally
        NowPainting := False;
      end;
    end;
  end;
end;

{ ***************************************************************************** }
{
  {  印刷処理
  {
  {***************************************************************************** }
procedure TImageDispForm.PrintButtonClick(Sender: TObject);
var
  Orient: Integer;
  PDFFlg: integer;
begin
  PDFFlg := 0;

  if (Printer.Orientation = poLandscape) then
    Orient := 1
  else
    Orient := 0;
  { 印刷設定ﾀﾞｲｱﾛｸﾞ表示選択定義変数をﾊﾟﾗﾒｰﾀとして追加
    さらに、ﾌﾟﾚﾋﾞｭｰからの印刷毎にｲﾒｰｼﾞがずれる現象の修正を盛り込む }
  ScalPrint(PChar(FormatFileName), PChar(DataFileName), '只今印刷中...', 0, Orient, UserTopMargin,
    UserLeftMargin, VDb7Prn.DefaultSource, UserPFom, UserSSet,
    VDb7Prn.PrinterIndex, 0, PDFFlg, VDb7Prn.PDFPrintName);
  // DMBIN_USER
  FormResize(Sender);
end;

{ ***************************************************************************** }
{
  {  表示ﾒﾆｭｰ項目のﾁｪｯｸ処理
  {
  {***************************************************************************** }
procedure TImageDispForm.ZoomMenuChecked;
begin
  MenuZoom200.Checked := FALSE;
  MenuZoom150.Checked := FALSE;
  MenuZoom100.Checked := FALSE;
  MenuZoom80.Checked := FALSE;
  MenuZoom50.Checked := FALSE;
  MenuZoom30.Checked := FALSE;

  case Zoom of
    20:
      MenuZoom200.Checked := TRUE;
    15:
      MenuZoom150.Checked := TRUE;
    10:
      MenuZoom100.Checked := TRUE;
    8:
      MenuZoom80.Checked := TRUE;
    5:
      MenuZoom50.Checked := TRUE;
    3:
      MenuZoom30.Checked := TRUE;
  end;
end;

{ ***************************************************************************** }
{
  {  拡大縮小表示処理
  {
  {***************************************************************************** }
procedure TImageDispForm.ZoomDisp(Sender: TObject);
begin
  { 印刷可能範囲再表示 }
  with ImagePaintBox.Canvas do
  begin
    Pen.Color := ImagePaintBox.Color;
    Rectangle(0, 0, ImagePaintBox.Width, ImagePaintBox.Height);
    Pen.Color := clBLACK;
  end;

  { ｽﾋﾟｰﾄﾞﾊﾞｰのｽﾞｰﾑﾎﾞﾀﾝの選択/非選択設定 }
  if (Zoom = 20) then
  begin
    ZoomInButton.Enabled := FALSE;
    ZoomOutButton.Enabled := TRUE;
  end
  else
  begin
    if (Zoom = 3) then
      ZoomOutButton.Enabled := FALSE
    else
      ZoomOutButton.Enabled := TRUE;
    ZoomInButton.Enabled := TRUE;
  end;

  { 表示比率表示処理 }
  if (Zoom < 10) then
    DispZoom.Text := ' ' + IntToStr(Zoom) + '0%'
  else
    DispZoom.Text := IntToStr(Zoom) + '0%';
  ZoomMenuChecked;

  { 再表示 }
  FormResize(Sender);
end;

{ ***************************************************************************** }
{
  {  拡大指示
  {
  {***************************************************************************** }
procedure TImageDispForm.ZoomInButtonClick(Sender: TObject);
begin
  if (Zoom < 20) then
  Begin
    Zoom := Zoom + 1;
    ZoomDisp(Sender);
  end;
end;

{ ***************************************************************************** }
{
  {  縮小指示
  {
  {***************************************************************************** }
procedure TImageDispForm.ZoomOutButtonClick(Sender: TObject);
begin
  if (Zoom > 3) then
  begin
    Zoom := Zoom - 1;
    ZoomDisp(Sender);
  end;
end;

{ ***************************************************************************** }
{
  {  ﾌﾟﾘﾝﾀｰｾｯﾄｱｯﾌﾟ処理
  {
  {***************************************************************************** }
procedure TImageDispForm.PrintSetupButtonClick(Sender: TObject);
begin
  PrinterSetupDialog.Execute;
  FormResize(Sender);
end;

{ ***************************************************************************** }
{
  {  ﾌｫｰﾑを閉じる
  {
  {***************************************************************************** }
procedure TImageDispForm.CloseButtonClick(Sender: TObject);
begin
  Self.Close;
end;

{ ***************************************************************************** }
{
  {  ﾌｫｰﾑ作成時、初期化処理
  {
  {***************************************************************************** }
procedure TImageDispForm.FormCreate(Sender: TObject);
begin
  { 表示比率を100%にｾｯﾄ }
  Zoom := 10;
  SetMapMode(ImagePaintBox.Canvas.Handle, MM_ISOTROPIC);
  SetWindowExtEx(ImagePaintBox.Canvas.Handle, 10, 10, nil);
  SetViewportExtEx(ImagePaintBox.Canvas.Handle, Zoom, Zoom, nil);
  CountFormPages; { ﾌｫｰﾑのﾍﾟｰｼﾞ数を数える }
  FormResize(Sender);
  PrevPage.Enabled := FALSE;
  if (FormPageNo > 1) then
    NextPage.Enabled := TRUE
  else
    NextPage.Enabled := FALSE;
  WherePage.Text := IntToStr(CFormPageNo) + '/' + IntToStr(FormPageNo);
end;

{ ***************************************************************************** }
{
  {  表示ﾒﾆｭｰ選択処理
  {
  {***************************************************************************** }
procedure TImageDispForm.MenuZoomClick(Sender: TObject);
begin
  with Sender as TMenuItem do
  begin
    Zoom := Tag;
    ZoomDisp(Sender);
  end;
end;

{ ***************************************************************************** }
{
  {  ﾌｫｰﾑｻｲｽﾞ変更時、再描画処理
  {
  {***************************************************************************** }
procedure TImageDispForm.FormResize(Sender: TObject);
var
  tmp, XLen, YLen, X: Integer;
  FormatFile: TextFile;
  CurPaperSize: Integer;
begin
  if (csLoading in ComponentState) or not Assigned(ImagePaintScrollBox) then
    Exit;
  if Assigned(NowPrintingDlg) then
    Exit;
  ImagePaintScrollBox.HorzScrollBar.Position := 0;
  ImagePaintScrollBox.VertScrollBar.Position := 0;

  UXLen := 0;
  UYLen := 0;
  UXDropLen := 0;
  UYDropLen := 0;
  IsDropLen := False;
  HasMSet := FALSE;
  if (GetFile(FormatFile, FormatFileName) = TRUE) then
  begin
    Reset(FormatFile);
    try
    GetUsersPaperSize(FormatFile);
    Reset(FormatFile);
    GetUsersMargin(FormatFile);
    { 32 bit New }
    Reset(FormatFile);
    GetUsersCutMargin(FormatFile);
    finally
      CloseFile(FormatFile);
    end;
  end;
  { 用紙ｻｲｽﾞ }
  CurPaperSize := VDb7Prn.PaperSize;
  PaperSize(CurPaperSize, XLen, YLen);
  if ((CurPaperSize = DMPAPER_USER) and (PaperStatus = UserDefined)) then
    VDb7Prn.SetUserPaperSize(UYLen, UXLen)
  else
    VDb7Prn.ResetUserPaperSize;
  with PaperPanel do
  begin
    case PaperStatus of
      Preset, UserDefined:
        begin
          if (Printer.Orientation = poLandscape) then
          begin
            tmp := XLen;
            XLen := YLen;
            YLen := tmp;
          end;
          Width := Round(((XLen / 25.4) * Self.PixelsPerInch) *
            (Zoom * 0.1));
          Height := Round(((YLen / 25.4) * Self.PixelsPerInch) *
            (Zoom * 0.1));
        end;
      SystemDefault:
        begin
          Width := Round((((GetDeviceCaps(Printer.Handle, HORZSIZE) + 20) /
            25.4) * Self.PixelsPerInch) * (Zoom * 0.1)) + 2;
          Height := Round((((GetDeviceCaps(Printer.Handle, VERTSIZE) + 20) /
            25.4) * Self.PixelsPerInch) * (Zoom * 0.1)) + 2;
        end;
    end;
    X := Round(((Self.Width - 15) - Width) / 2);
    if (X > 15) then
      Left := X
    else
      Left := 15;
  end;

  { 印刷可能範囲 }
  with ImagePaintBox do
  begin
    Width := Round(((GetDeviceCaps(Printer.Handle, HORZSIZE) / 25.4) *
      Self.PixelsPerInch) * (Zoom * 0.1)) + 2;
    Height := Round(((GetDeviceCaps(Printer.Handle, VERTSIZE) / 25.4) *
      Self.PixelsPerInch) * (Zoom * 0.1)) + 2;
    Left := Round((PaperPanel.Width - Width) / 2);
    Top := Round((PaperPanel.Height - Height) / 2);
  end;

  { 用紙の一番角を0,0にする為にﾏｰｼﾞﾝを変更する }
  if HasMSet then
  begin
    LeftMargin := MLeft;
    TopMargin := MTop;
  end
  else
  begin
    LeftMargin := UserLeftMargin;
    TopMargin := UserTopMargin;
  end;
  LeftMargin := LeftMargin - MulDiv(GetDeviceCaps(Printer.Handle, PHYSICALOFFSETX),
    254, GetDeviceCaps(Printer.Handle, LOGPIXELSX));
  TopMargin := TopMargin - MulDiv(GetDeviceCaps(Printer.Handle, PHYSICALOFFSETY),
    254, GetDeviceCaps(Printer.Handle, LOGPIXELSY));

end;

{ ***************************************************************************** }
{
  {  ｽﾋﾟｰﾄﾞﾊﾞｰ表示/非表示処理
  {
  {***************************************************************************** }
procedure TImageDispForm.SpeedBar_MenuClick(Sender: TObject);
begin
  if (SpeedBar.Visible) then
  begin
    SpeedBar.Visible := FALSE;
    SpeedBar_Menu.Checked := FALSE;
  end
  else
  begin
    SpeedBar.Visible := TRUE;
    SpeedBar_Menu.Checked := TRUE;
  end;
end;

{ ***************************************************************************** }
{
  {  ﾌﾙｽｸﾘｰﾝ表示処理
  {
  {***************************************************************************** }
procedure TImageDispForm.FullScreen_MenuClick(Sender: TObject);
begin
  with Self do
  begin
    Visible := FALSE;
    { 現在のﾌｫｰﾑの大きさを保存しておく }
    FormHeight := Height;
    FormWidth := Width;
    FormTop := Top;
    FormLeft := Left;

    { 最大可表示 }
    BorderStyle := bsNone;
    WindowState := wsMaximized;
    SpeedBar.Visible := FALSE;
    File_Menu.Visible := FALSE;
    View_Menu.Visible := FALSE;
    Option_Menu.Visible := FALSE;
    ESCButton.Visible := TRUE;
    Visible := TRUE;
  end;
end;

{ ***************************************************************************** }
{
  {  ﾌﾙｽｸﾘｰﾝ時、ESCｷｰで戻す処理
  {
  {***************************************************************************** }
procedure TImageDispForm.FormKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if ((Key = VK_ESCAPE) and (Self.BorderStyle = bsNone)) then
    ESCButtonClick(nil);
end;

{ ***************************************************************************** }
{
  {  ﾌﾙｽｸﾘｰﾝから元の表示に戻す処理
  {
  {***************************************************************************** }
procedure TImageDispForm.ESCButtonClick(Sender: TObject);
begin
  ESCButton.Visible := FALSE;
  with Self do
  begin
    Visible := FALSE;
    BorderStyle := bsSizeable;
    WindowState := wsNormal;
    Top := FormTop;
    Left := FormLeft;
    Height := FormHeight;
    Width := FormWidth;
    SpeedBar.Visible := TRUE;
    File_Menu.Visible := TRUE;
    View_Menu.Visible := TRUE;
    Option_Menu.Visible := TRUE;
    Visible := TRUE;
  end;
end;

{ ***************************************************************************** }
{
  {  DispPrevﾎﾞﾀﾝがクリックされた時の処理
  {
  {***************************************************************************** }
procedure TImageDispForm.PrevPageClick(Sender: TObject);
begin
  if ((FormPageNo > 1) and (CFormPageNo > 1)) then
  begin
    NextPage.Enabled := TRUE;
    CFormPageNo := CFormPageNo - 1;
    if (CFormPageNo > 1) then
      PrevPage.Enabled := TRUE
    else
      PrevPage.Enabled := FALSE;
    ImagePaintBoxPaint(Sender);
  end
  else
    PrevPage.Enabled := FALSE;
  WherePage.Text := IntToStr(CFormPageNo) + '/' + IntToStr(FormPageNo);
end;

{ ***************************************************************************** }
{
  {  DispNextﾎﾞﾀﾝがクリックされた時の処理
  {
  {***************************************************************************** }
procedure TImageDispForm.NextPageClick(Sender: TObject);
begin
  if ((FormPageNo > 1) and (FormPageNo > CFormPageNo)) then
  begin
    PrevPage.Enabled := TRUE;
    CFormPageNo := CFormPageNo + 1;
    if (CFormPageNo < FormPageNo) then
      NextPage.Enabled := TRUE
    else
      NextPage.Enabled := FALSE;
    ImagePaintBoxPaint(Sender);
  end
  else
    NextPage.Enabled := FALSE;
  WherePage.Text := IntToStr(CFormPageNo) + '/' + IntToStr(FormPageNo);
end;

{ ***************************************************************************** }
{
  {  矢印ｷｰでｽｸﾛｰﾙさせる処理
  {
  {***************************************************************************** }
procedure TImageDispForm.KeyInKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  with ImagePaintScrollBox.VertScrollBar do
  begin
    if (Key = VK_UP) then
      Position := Position - 10;
    if (Key = VK_DOWN) then
      Position := Position + 10;
  end;
  with ImagePaintScrollBox.HorzScrollBar do
  begin
    if (Key = VK_LEFT) then
      Position := Position - 10;
    if (Key = VK_RIGHT) then
      Position := Position + 10;
  end;
end;

{ ***************************************************************************** }
{
  {  ﾋﾝﾄ表示をｼｽﾃﾑﾌｫﾝﾄに変更
  {
  {***************************************************************************** }
constructor TBigHintWindow.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  Canvas.Font.Name := 'System';
end;

{ BORLABD SUZUKI: 印刷設定ﾀﾞｲｱﾛｸﾞ表示ﾒｿｯﾄﾞ }
{ ***************************************************************************** }
{
  {  印刷設定ﾀﾞｲｱﾛｸﾞの表示
  {
  {***************************************************************************** }
procedure PrintSettings;
var
  PrinterSetupDialog: TPrinterSetupDialog;
begin
  PrinterSetupDialog := TPrinterSetupDialog.Create(Application);
  PrinterSetupDialog.Execute;
  PrinterSetupDialog.Free;
end;

{ 先頭ページへのジャンプ処理 }
procedure TImageDispForm.Top_PageClick(Sender: TObject);
begin
  { if (CFormPageNo<>1) then }
  CFormPageNo := 1;
  PrevPage.Enabled := FALSE;
  if (FormPageNo <> 1) then
    NextPage.Enabled := TRUE
  else
    NextPage.Enabled := FALSE;
  ImagePaintBoxPaint(Sender);
  WherePage.Text := IntToStr(CFormPageNo) + '/' + IntToStr(FormPageNo);
end;

{ 最終ページへのジャンプ処理 }
procedure TImageDispForm.Bottom_PageClick(Sender: TObject);
begin
  if (CFormPageNo <> FormPageNo) then
    CFormPageNo := FormPageNo;
  NextPage.Enabled := FALSE;
  if (FormPageNo <> 1) then
    PrevPage.Enabled := TRUE
  else
    PrevPage.Enabled := FALSE;
  ImagePaintBoxPaint(Sender);
  WherePage.Text := IntToStr(CFormPageNo) + '/' + IntToStr(FormPageNo);
end;

{ 指定ページへのジャンプ処理 }
procedure TImageDispForm.Selected_PageClick(Sender: TObject);
var
  JumpPageNo: Integer;
begin
  try
    JumpPageNo := StrToInt(InputBox('指定ﾍﾟｰｼﾞにｼﾞｬﾝﾌﾟ',
      '表示したいﾍﾟｰｼﾞ番号を入力してください', '1'));
  except
    on EConvertError do
      JumpPageNo := CFormPageNo;
  end;
  if (JumpPageNo <= 1) then
  begin
    JumpPageNo := 1;
    PrevPage.Enabled := FALSE;
    if (FormPageNo = 1) then
      NextPage.Enabled := FALSE
    else
      NextPage.Enabled := TRUE;
  end;
  if (JumpPageNo >= FormPageNo) then
  begin
    JumpPageNo := FormPageNo;
    NextPage.Enabled := FALSE;
    if (FormPageNo = 1) then
      PrevPage.Enabled := FALSE
    else
      PrevPage.Enabled := TRUE;
  end;
  CFormPageNo := JumpPageNo;
  ImagePaintBoxPaint(Sender);
  WherePage.Text := IntToStr(CFormPageNo) + '/' + IntToStr(FormPageNo);
end;

end.
