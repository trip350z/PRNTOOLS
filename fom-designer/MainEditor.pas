unit MainEditor;

interface

uses Windows, Messages, SysUtils, Classes, Types, Graphics, Controls, Forms,
  Dialogs, StdCtrls, ExtCtrls, ComCtrls, Grids, FomModel;

type
  TFomDesignerForm = class(TForm)
  private
    FDoc: TFomDocument;
    FHistory, FRedo: TStringList;
    FImage: TBitmap;
    FFileName, FAddKind: string;
    FChanged, FUpdating, FSourceDirty, FDragging, FSaveSucceeded: Boolean;
    FSelected, FDragX, FDragY, FDragDX, FDragDY: Integer;
    FWidth, FHeight, FTop, FLeft: Integer;
    FScale: Double;
    FTabs: TPageControl;
    FDesignTab, FSourceTab: TTabSheet;
    FSource, FErrors: TMemo;
    FObjects: TListBox;
    FGrid: TStringGrid;
    FPages, FZoom: TComboBox;
    FSnap: TCheckBox;
    FPaint: TPaintBox;
    FScroll: TScrollBox;
    FStatus: TLabel;
    function BaseFolder: string;
    function SelectedPage: Integer;
    function AllowDiscard: Boolean;
    function ApplySource: Boolean;
    procedure RecordUndo;
    procedure PushUndoSnapshot(const Value: string);
    procedure Changed;
    procedure RefreshAll;
    procedure RefreshProperties;
    procedure SelectObjectLine(Index: Integer);
    procedure RenderDocument;
    procedure MakeAbsoluteImages(Lines: TStrings);
    procedure SetStatus(const Text: string);
    procedure NewClick(Sender: TObject);
    procedure OpenClick(Sender: TObject);
    procedure SaveClick(Sender: TObject);
    procedure SaveAsClick(Sender: TObject);
    procedure UndoClick(Sender: TObject);
    procedure RedoClick(Sender: TObject);
    procedure AddClick(Sender: TObject);
    procedure PageClick(Sender: TObject);
    procedure DeleteClick(Sender: TObject);
    procedure DuplicateClick(Sender: TObject);
    procedure ApplyProperties(Sender: TObject);
    procedure ApplyClick(Sender: TObject);
    procedure ValidateClick(Sender: TObject);
    procedure PreviewClick(Sender: TObject);
    procedure ObjectClick(Sender: TObject);
    procedure SourceChange(Sender: TObject);
    procedure ViewChange(Sender: TObject);
    procedure TabChanging(Sender: TObject; var AllowChange: Boolean);
    procedure FormCloseCheck(Sender: TObject; var CanClose: Boolean);
    procedure PaintPage(Sender: TObject);
    procedure MouseDownPage(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X,Y: Integer);
    procedure MouseMovePage(Sender: TObject; Shift: TShiftState; X,Y: Integer);
    procedure MouseUpPage(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X,Y: Integer);
    procedure InsertCommand(const Kind: string; X,Y: Integer);
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure LoadDocument(const FileName: string);
    procedure RunSelfTest;
  end;

var FomDesignerForm: TFomDesignerForm;

implementation

uses PT_PRNTOOL, PT_Imagedsp, FomCanvasRenderer;

function TempName(const Extension: string): string;
var Buffer: array[0..MAX_PATH] of Char; ID: TGUID;
begin
  if GetTempPath(SizeOf(Buffer),Buffer)=0 then RaiseLastOSError;
  CreateGUID(ID);
  Result:=IncludeTrailingPathDelimiter(Buffer)+'FomDesigner-'+GUIDToString(ID)+Extension;
end;

function ToolLabel(const Kind: string): string;
begin
  Result:=Kind;
  if Kind='T' then Result:='T 文字';
  if Kind='X' then Result:='X 横揃え';
  if Kind='V' then Result:='V 枠内文字';
  if Kind='VH' then Result:='VH 縦書き';
  if Kind='A' then Result:='A 行番号';
  if Kind='L' then Result:='L 線';
  if Kind='B' then Result:='B 四角';
  if Kind='R' then Result:='R 角丸';
  if Kind='F' then Result:='F 塗り';
  if Kind='C' then Result:='C 楕円';
  if Kind='I' then Result:='I 画像';
  if Kind='Z' then Result:='Z バー';
end;

constructor TFomDesignerForm.Create(AOwner: TComponent);
var TopBar, Tools, Side, Options, Footer: TPanel; Button: TButton;
  I: Integer; Kinds: array[0..11] of string;
  procedure Action(Parent: TWinControl; const CaptionText: string; X, W: Integer; Handler: TNotifyEvent);
  begin
    Button:=TButton.Create(Self); Button.Parent:=Parent; Button.Caption:=CaptionText;
    Button.SetBounds(X,7,W,27); Button.OnClick:=Handler;
  end;
begin
  inherited CreateNew(AOwner);
  Caption:='PRNTOOL FOM Designer'; Position:=poScreenCenter;
  Width:=1280; Height:=850; Constraints.MinWidth:=1050; Constraints.MinHeight:=650;
  Font.Name:='Tahoma'; Font.Size:=9; OnCloseQuery:=FormCloseCheck;
  FDoc:=TFomDocument.Create; FHistory:=TStringList.Create; FRedo:=TStringList.Create;
  FImage:=TBitmap.Create; FSelected:=-1; FScale:=96/254;
  TopBar:=TPanel.Create(Self); TopBar.Parent:=Self; TopBar.Align:=alTop; TopBar.Height:=42;
  Action(TopBar,'新規',8,65,NewClick); Action(TopBar,'開く...',78,70,OpenClick);
  Action(TopBar,'保存',153,65,SaveClick); Action(TopBar,'名前で保存',223,75,SaveAsClick);
  Action(TopBar,'元に戻す',310,65,UndoClick); Action(TopBar,'やり直し',380,65,RedoClick);
  Action(TopBar,'コードを反映',460,95,ApplyClick); Action(TopBar,'入力確認',560,75,ValidateClick);
  Action(TopBar,'印刷プレビュー',650,105,PreviewClick);
  Action(TopBar,'ページ追加',770,80,PageClick);
  Tools:=TPanel.Create(Self); Tools.Parent:=Self; Tools.Align:=alTop; Tools.Height:=42;
  Kinds[0]:='T'; Kinds[1]:='X'; Kinds[2]:='V'; Kinds[3]:='VH'; Kinds[4]:='A'; Kinds[5]:='L';
  Kinds[6]:='B'; Kinds[7]:='R'; Kinds[8]:='F'; Kinds[9]:='C'; Kinds[10]:='I'; Kinds[11]:='Z';
  for I:=0 to High(Kinds) do
  begin
    Action(Tools,ToolLabel(Kinds[I]),8+I*78,74,AddClick);
    Button.Hint:=Kinds[I]; Button.ShowHint:=True;
  end;
  Footer:=TPanel.Create(Self); Footer.Parent:=Self; Footer.Align:=alBottom; Footer.Height:=28;
  FStatus:=TLabel.Create(Self); FStatus.Parent:=Footer; FStatus.Align:=alClient; FStatus.Layout:=tlCenter;
  FErrors:=TMemo.Create(Self); FErrors.Parent:=Self; FErrors.Align:=alBottom; FErrors.Height:=75;
  FErrors.ReadOnly:=True; FErrors.ScrollBars:=ssVertical; FErrors.Color:=$00F0F7FF;
  Options:=TPanel.Create(Self); Options.Parent:=Self; Options.Align:=alTop; Options.Height:=38;
  FPages:=TComboBox.Create(Self); FPages.Parent:=Options; FPages.SetBounds(8,7,130,23);
  FPages.Style:=csDropDownList; FPages.OnChange:=ViewChange;
  FZoom:=TComboBox.Create(Self); FZoom.Parent:=Options; FZoom.SetBounds(150,7,90,23);
  FZoom.Style:=csDropDownList; FZoom.Items.Add('50%'); FZoom.Items.Add('75%'); FZoom.Items.Add('100%');
  FZoom.Items.Add('125%'); FZoom.Items.Add('150%'); FZoom.ItemIndex:=2; FZoom.OnChange:=ViewChange;
  FSnap:=TCheckBox.Create(Self); FSnap.Parent:=Options; FSnap.SetBounds(260,7,180,24);
  FSnap.Caption:='1mm単位に吸着'; FSnap.Checked:=True;
  FObjects:=TListBox.Create(Self); FObjects.Parent:=Self; FObjects.Align:=alLeft; FObjects.Width:=215;
  FObjects.OnClick:=ObjectClick; FObjects.Font.Name:='Tahoma';
  Side:=TPanel.Create(Self); Side.Parent:=Self; Side.Align:=alRight; Side.Width:=310;
  Button:=TButton.Create(Self); Button.Parent:=Side; Button.Align:=alBottom; Button.Height:=32;
  Button.Caption:='属性を反映（寸法は0.1mm）'; Button.OnClick:=ApplyProperties;
  Button:=TButton.Create(Self); Button.Parent:=Side; Button.Align:=alBottom; Button.Height:=30;
  Button.Caption:='選択行を複製'; Button.OnClick:=DuplicateClick;
  Button:=TButton.Create(Self); Button.Parent:=Side; Button.Align:=alBottom; Button.Height:=30;
  Button.Caption:='選択行を削除'; Button.OnClick:=DeleteClick;
  FGrid:=TStringGrid.Create(Self); FGrid.Parent:=Side; FGrid.Align:=alClient;
  FGrid.ColCount:=2; FGrid.FixedCols:=1; FGrid.RowCount:=2; FGrid.FixedRows:=1;
  FGrid.ColWidths[0]:=112; FGrid.ColWidths[1]:=170; FGrid.Options:=FGrid.Options+[goEditing];
  FGrid.Cells[0,0]:='項目'; FGrid.Cells[1,0]:='値';
  FTabs:=TPageControl.Create(Self); FTabs.Parent:=Self; FTabs.Align:=alClient; FTabs.OnChanging:=TabChanging;
  FDesignTab:=TTabSheet.Create(Self); FDesignTab.PageControl:=FTabs; FDesignTab.Caption:='画面で編集';
  FSourceTab:=TTabSheet.Create(Self); FSourceTab.PageControl:=FTabs; FSourceTab.Caption:='コマンド編集（CP932）';
  FSource:=TMemo.Create(Self); FSource.Parent:=FSourceTab; FSource.Align:=alClient;
  FSource.ScrollBars:=ssBoth; FSource.WordWrap:=False; FSource.Font.Name:='MS Gothic';
  FSource.Font.Charset:=SHIFTJIS_CHARSET; FSource.OnChange:=SourceChange; FSource.MaxLength:=0;
  FScroll:=TScrollBox.Create(Self); FScroll.Parent:=FDesignTab; FScroll.Align:=alClient; FScroll.Color:=$00D8DEE5;
  FPaint:=TPaintBox.Create(Self); FPaint.Parent:=FScroll; FPaint.OnPaint:=PaintPage;
  FPaint.OnMouseDown:=MouseDownPage; FPaint.OnMouseMove:=MouseMovePage; FPaint.OnMouseUp:=MouseUpPage;
  RefreshAll;
end;

destructor TFomDesignerForm.Destroy;
begin
  FImage.Free; FRedo.Free; FHistory.Free; FDoc.Free;
  inherited Destroy;
end;

function TFomDesignerForm.BaseFolder: string;
begin
  if FFileName='' then Result:=GetCurrentDir else Result:=ExtractFilePath(FFileName);
end;

function TFomDesignerForm.SelectedPage: Integer;
begin Result:=FPages.ItemIndex+1; if Result<1 then Result:=1; end;

procedure TFomDesignerForm.SetStatus(const Text: string);
begin FStatus.Caption:='  '+Text; end;

procedure TFomDesignerForm.PushUndoSnapshot(const Value: string);
begin
  FHistory.Add(Value);
  if FHistory.Count>100 then FHistory.Delete(0);
end;

procedure TFomDesignerForm.RecordUndo;
begin
  PushUndoSnapshot(FDoc.Lines.Text);
  FRedo.Clear;
end;

procedure TFomDesignerForm.Changed;
begin FChanged:=True; RefreshAll; end;

procedure TFomDesignerForm.RefreshAll;
var I,Page: Integer; Name,K: string;
begin
  FUpdating:=True;
  try
    FSource.Lines.Assign(FDoc.Lines); FSourceDirty:=False;
    Page:=SelectedPage; FPages.Items.Clear;
    for I:=1 to FDoc.PageCount do FPages.Items.Add('ページ '+IntToStr(I));
    if Page>FDoc.PageCount then Page:=FDoc.PageCount;
    FPages.ItemIndex:=Page-1;
    FObjects.Items.BeginUpdate;
    try
      FObjects.Clear;
      for I:=0 to FDoc.Lines.Count-1 do
      begin
        K:=CommandKind(FDoc.Lines[I]);
        Name:=Format('%d [%s] %s',[I+1,K,Copy(FDoc.Lines[I],Length(K)+1,35)]);
        if (K<>'') and (K<>'*') then FObjects.Items.AddObject(Name,TObject(I));
      end;
      if FSelected>=FDoc.Lines.Count then FSelected:=FDoc.Lines.Count-1;
      SelectObjectLine(FSelected);
    finally FObjects.Items.EndUpdate; end;
    Name:=FFileName; if Name='' then Name:='Untitled.fom';
    if FChanged then Name:='* '+Name;
    Caption:=Name+' - FOMデザイナー';
    RefreshProperties; RenderDocument;
  finally FUpdating:=False; end;
end;

procedure TFomDesignerForm.SelectObjectLine(Index: Integer);
var I: Integer;
begin
  FSelected:=Index;
  FObjects.ItemIndex:=-1;
  for I:=0 to FObjects.Items.Count-1 do
    if Integer(FObjects.Items.Objects[I])=Index then
    begin FObjects.ItemIndex:=I; Break; end;
end;

procedure TFomDesignerForm.RefreshProperties;
var Names,Fields: TStringList; I: Integer; K: string;
begin
  FGrid.RowCount:=2; FGrid.Cells[0,1]:=''; FGrid.Cells[1,1]:='';
  if (FSelected<0) or (FSelected>=FDoc.Lines.Count) then Exit;
  K:=CommandKind(FDoc.Lines[FSelected]);
  Names:=TStringList.Create; Fields:=TStringList.Create;
  try
    if FieldNames(K)='' then
    begin FGrid.Cells[0,1]:='Raw line'; FGrid.Cells[1,1]:=FDoc.Lines[FSelected]; Exit; end;
    SplitCommand('Q'+FieldNames(K)+';',Names); SplitCommand(FDoc.Lines[FSelected],Fields);
    CompleteFields(K,Fields);
    FGrid.RowCount:=Names.Count+1;
    for I:=0 to Names.Count-1 do
    begin
      FGrid.Cells[0,I+1]:=Names[I];
      if I<Fields.Count then FGrid.Cells[1,I+1]:=Fields[I] else FGrid.Cells[1,I+1]:='';
    end;
  finally Fields.Free; Names.Free; end;
end;

procedure TFomDesignerForm.MakeAbsoluteImages(Lines: TStrings);
var F: TStringList; I: Integer; Name: string;
begin
  F:=TStringList.Create;
  try
    for I:=0 to Lines.Count-1 do
      if CommandKind(Lines[I])='I' then
      begin
        SplitCommand(Lines[I],F);
        if F.Count>=5 then
        begin
          Name:=F[4];
          if ExtractFileDrive(Name)='' then Name:=ExpandFileName(IncludeTrailingPathDelimiter(BaseFolder)+Name);
          F[4]:=Name; Lines[I]:=JoinCommand('I',F);
        end;
      end;
  finally F.Free; end;
end;

procedure TFomDesignerForm.RenderDocument;
var Errors,Lines: TStringList; FileName: string; F: TextFile;
  PixelWidth,PixelHeight,DCState: Integer;
begin
  if FImage=nil then Exit;
  Errors:=TStringList.Create; Lines:=TStringList.Create;
  try
    FDoc.Validate(Errors,BaseFolder); FErrors.Lines.Assign(Errors);
    if Errors.Count>0 then
    begin
      FImage.Width:=0; FImage.Height:=0; FPaint.Invalidate;
      SetStatus('入力エラーを修正すると用紙を再描画します。コマンド内容は保持しています。'); Exit;
    end;
    FDoc.Paper(FWidth,FHeight,FTop,FLeft);
    FScale:=96/254 * StrToIntDef(StringReplace(FZoom.Text,'%','',[]),100)/100;
    PixelWidth:=Round(FWidth*FScale); PixelHeight:=Round(FHeight*FScale);
    if (PixelWidth>6000) or (PixelHeight>6000) or (PixelWidth*Int64(PixelHeight)>24000000) then
    begin SetStatus('Canvas too large. Reduce zoom or paper size.'); Exit; end;
    FImage.PixelFormat:=pf24bit; FImage.Width:=PixelWidth; FImage.Height:=PixelHeight;
    FImage.Canvas.Brush.Style:=bsSolid; FImage.Canvas.Brush.Color:=clWhite;
    FImage.Canvas.FillRect(Rect(0,0,PixelWidth,PixelHeight));
    PT_Imagedsp.LeftMargin:=FLeft; PT_Imagedsp.TopMargin:=FTop;
    FomCanvasRenderer.UXDropLen:=0; FomCanvasRenderer.UYDropLen:=0;
    FomCanvasRenderer.IsDropLen:=False;
    FDoc.PageLines(SelectedPage,Lines); MakeAbsoluteImages(Lines);
    FileName:=TempName('.fom');
    try
      Lines.SaveToFile(FileName); AssignFile(F,FileName); Reset(F);
      try
        DCState:=SaveDC(FImage.Canvas.Handle);
        try
          FomCanvasRenderer.ImageOutPut(F,FImage.Canvas,FScale,FScale,10);
        finally RestoreDC(FImage.Canvas.Handle,DCState); end;
      finally CloseFile(F); end;
    finally DeleteFile(FileName); end;
    FPaint.SetBounds(0,0,PixelWidth+40,PixelHeight+40); FPaint.Invalidate;
    SetStatus('選択してドラッグで移動。寸法は0.1mm単位です。プリンタでの結果は印刷プレビューで確認してください。');
  except
    on E: Exception do
    begin FErrors.Lines.Add('Render: '+E.Message); SetStatus('Could not render. Source has not been discarded.'); end;
  end;
  Lines.Free; Errors.Free;
end;

procedure TFomDesignerForm.PaintPage(Sender: TObject);
var R: TRect;
begin
  FPaint.Canvas.Brush.Color:=FScroll.Color; FPaint.Canvas.FillRect(FPaint.ClientRect);
  FPaint.Canvas.Draw(20,20,FImage);
  if (FSelected>=0) and (FSelected<FDoc.Lines.Count) then
    if FDoc.PageOfLine(FSelected)=SelectedPage then
    begin
      R:=FDoc.Bounds(FSelected);
      if IsDrawing(CommandKind(FDoc.Lines[FSelected])) then
      begin
        R.Left:=20+Round((R.Left+FLeft+FDragDX)*FScale)-3;
        R.Right:=20+Round((R.Right+FLeft+FDragDX)*FScale)+3;
        R.Top:=20+Round((R.Top+FTop+FDragDY)*FScale)-3;
        R.Bottom:=20+Round((R.Bottom+FTop+FDragDY)*FScale)+3;
        FPaint.Canvas.Brush.Style:=bsClear; FPaint.Canvas.Pen.Color:=clRed;
        FPaint.Canvas.Pen.Style:=psDash; FPaint.Canvas.Pen.Width:=1;
        FPaint.Canvas.Rectangle(R); FPaint.Canvas.Brush.Style:=bsSolid;
      end;
    end;
end;

procedure TFomDesignerForm.ObjectClick(Sender: TObject);
var Page: Integer;
begin
  if not ApplySource then Exit;
  if FObjects.ItemIndex<0 then Exit;
  FSelected:=Integer(FObjects.Items.Objects[FObjects.ItemIndex]);
  if FSelected>=0 then
  begin
    Page:=FDoc.PageOfLine(FSelected); if Page>FDoc.PageCount then Page:=FDoc.PageCount;
    if FPages.ItemIndex<>Page-1 then begin FPages.ItemIndex:=Page-1; RenderDocument; end;
  end;
  RefreshProperties; FPaint.Invalidate;
end;

procedure TFomDesignerForm.InsertCommand(const Kind: string; X,Y: Integer);
var Index,I,Page: Integer;
begin
  RecordUndo; Index:=FDoc.Lines.Count; Page:=1;
  for I:=0 to FDoc.Lines.Count-1 do
    if CommandKind(FDoc.Lines[I])='E' then
    begin
      if Page=SelectedPage then begin Index:=I; Break; end;
      Inc(Page);
    end;
  FDoc.Lines.Insert(Index,DefaultCommand(Kind,X,Y)); FSelected:=Index; Changed;
end;

procedure TFomDesignerForm.AddClick(Sender: TObject);
var Dialog: TOpenDialog;
begin
  if not ApplySource then Exit;
  FAddKind:=TButton(Sender).Hint;
  if FAddKind='I' then
  begin
    Dialog:=TOpenDialog.Create(Self);
    try
      Dialog.Filter:='Images (*.bmp;*.png)|*.bmp;*.png|PNG (*.png)|*.png|Bitmap (*.bmp)|*.bmp';
      if not Dialog.Execute then begin FAddKind:=''; Exit; end;
      InsertCommand('I',100,100);
      FGrid.Cells[1,5]:=Dialog.FileName; ApplyProperties(nil); FAddKind:='';
    finally Dialog.Free; end;
  end
  else SetStatus('用紙をクリックして配置：'+FAddKind+'.');
end;

procedure TFomDesignerForm.MouseDownPage(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X,Y: Integer);
var PX,PY,I: Integer; R: TRect;
begin
  if Button<>mbLeft then Exit;
  if not ApplySource then Exit;
  PX:=Round((X-20)/FScale)-FLeft; PY:=Round((Y-20)/FScale)-FTop;
  if FAddKind<>'' then
  begin
    if (X<20) or (Y<20) or (X>FImage.Width+20) or (Y>FImage.Height+20) then Exit;
    if FSnap.Checked then begin PX:=Round(PX/10)*10; PY:=Round(PY/10)*10; end;
    InsertCommand(FAddKind,PX,PY); FAddKind:=''; Exit;
  end;
  FSelected:=-1;
  for I:=FDoc.Lines.Count-1 downto 0 do
    if (FDoc.PageOfLine(I)=SelectedPage) and IsDrawing(CommandKind(FDoc.Lines[I])) then
    begin
      R:=FDoc.Bounds(I); InflateRect(R,15,15);
      if PtInRect(R,Point(PX,PY)) then begin FSelected:=I; Break; end;
    end;
  SelectObjectLine(FSelected); RefreshProperties;
  FDragging:=FSelected>=0; FDragX:=PX; FDragY:=PY; FDragDX:=0; FDragDY:=0;
  FPaint.Invalidate;
end;

procedure TFomDesignerForm.MouseMovePage(Sender: TObject; Shift: TShiftState; X,Y: Integer);
begin
  if not FDragging then Exit;
  FDragDX:=Round((X-20)/FScale)-FLeft-FDragX;
  FDragDY:=Round((Y-20)/FScale)-FTop-FDragY;
  if FSnap.Checked then begin FDragDX:=Round(FDragDX/10)*10; FDragDY:=Round(FDragDY/10)*10; end;
  FPaint.Invalidate;
end;

procedure TFomDesignerForm.MouseUpPage(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X,Y: Integer);
var OldText: string; Errors: TStringList;
begin
  if not FDragging then Exit;
  FDragging:=False;
  if (FDragDX<>0) or (FDragDY<>0) then
  begin
    OldText:=FDoc.Lines.Text; Errors:=TStringList.Create;
    try
      if FDoc.MoveLine(FSelected,FDragDX,FDragDY) then
      begin
        FDoc.Validate(Errors,BaseFolder);
        if Errors.Count=0 then begin PushUndoSnapshot(OldText); FRedo.Clear; FChanged:=True; end
        else begin FDoc.Lines.Text:=OldText; FErrors.Lines.Assign(Errors); end;
      end;
    finally Errors.Free; end;
  end;
  FDragDX:=0; FDragDY:=0; RefreshAll;
end;

procedure TFomDesignerForm.ApplyProperties(Sender: TObject);
var Fields,Errors: TStringList; K,Old: string; I: Integer;
begin
  if not ApplySource then Exit;
  if (FSelected<0) or (FSelected>=FDoc.Lines.Count) then Exit;
  K:=CommandKind(FDoc.Lines[FSelected]); Fields:=TStringList.Create; Errors:=TStringList.Create;
  Old:=FDoc.Lines[FSelected];
  try
    for I:=1 to FGrid.RowCount-1 do
    begin
      if (Pos(#13,FGrid.Cells[1,I])>0) or (Pos(#10,FGrid.Cells[1,I])>0) then
        raise EConvertError.Create('Use one line per command.');
      if (FieldNames(K)<>'') and (Pos(';',FGrid.Cells[1,I])>0) then
        raise EConvertError.Create('A field cannot contain a semicolon.');
      Fields.Add(FGrid.Cells[1,I]);
    end;
    if FieldNames(K)='' then FDoc.Lines[FSelected]:=FGrid.Cells[1,1]
    else FDoc.Lines[FSelected]:=JoinCommand(K,Fields);
    FDoc.Validate(Errors,BaseFolder);
    if Errors.Count>0 then
    begin FDoc.Lines[FSelected]:=Old; FErrors.Lines.Assign(Errors); SetStatus('Properties rejected; fix the values.'); Exit; end;
    FDoc.Lines[FSelected]:=Old; RecordUndo;
    if FieldNames(K)='' then FDoc.Lines[FSelected]:=FGrid.Cells[1,1]
    else FDoc.Lines[FSelected]:=JoinCommand(K,Fields);
    Changed;
  finally Fields.Free; Errors.Free; end;
end;

procedure TFomDesignerForm.SourceChange(Sender: TObject);
begin
  if FUpdating then Exit;
  FSourceDirty:=True; SetStatus('コマンド編集中です。「コードを反映」で画面へ反映してから保存してください。');
end;

function TFomDesignerForm.ApplySource: Boolean;
var Candidate: TFomDocument; Errors: TStringList;
begin
  Result:=True; if not FSourceDirty then Exit;
  Candidate:=TFomDocument.Create; Errors:=TStringList.Create;
  try
    Candidate.Lines.Assign(FSource.Lines); Candidate.Validate(Errors,BaseFolder);
    if Errors.Count>0 then
    begin FErrors.Lines.Assign(Errors); SetStatus('Source has errors; designer state was not replaced.'); Result:=False; Exit; end;
    RecordUndo; FDoc.Lines.Assign(Candidate.Lines); FChanged:=True; RefreshAll;
  finally Errors.Free; Candidate.Free; end;
end;

procedure TFomDesignerForm.ApplyClick(Sender: TObject);
begin ApplySource; end;

procedure TFomDesignerForm.ValidateClick(Sender: TObject);
var D: TFomDocument; Errors: TStringList;
begin
  D:=TFomDocument.Create; Errors:=TStringList.Create;
  try
    if FSourceDirty then D.Lines.Assign(FSource.Lines) else D.Lines.Assign(FDoc.Lines);
    D.Validate(Errors,BaseFolder); FErrors.Lines.Assign(Errors);
    if Errors.Count=0 then SetStatus('Known commands validated. Unknown lines are retained but not rendered.');
  finally Errors.Free; D.Free; end;
end;

procedure TFomDesignerForm.TabChanging(Sender: TObject; var AllowChange: Boolean);
begin AllowChange:=ApplySource; end;

procedure TFomDesignerForm.ViewChange(Sender: TObject);
begin if not FUpdating then if ApplySource then RenderDocument; end;

procedure TFomDesignerForm.UndoClick(Sender: TObject);
begin
  if FSourceDirty then
  begin FSourceDirty:=False; RefreshAll; Exit; end;
  if FHistory.Count=0 then Exit;
  FRedo.Add(FDoc.Lines.Text); FDoc.Lines.Text:=FHistory[FHistory.Count-1]; FHistory.Delete(FHistory.Count-1);
  FChanged:=True; RefreshAll;
end;

procedure TFomDesignerForm.RedoClick(Sender: TObject);
begin
  if FSourceDirty or (FRedo.Count=0) then Exit;
  PushUndoSnapshot(FDoc.Lines.Text); FDoc.Lines.Text:=FRedo[FRedo.Count-1]; FRedo.Delete(FRedo.Count-1);
  FChanged:=True; RefreshAll;
end;

procedure TFomDesignerForm.DeleteClick(Sender: TObject);
begin
  if not ApplySource then Exit;
  if FSelected<0 then Exit;
  RecordUndo; FDoc.Lines.Delete(FSelected); Changed;
end;

procedure TFomDesignerForm.DuplicateClick(Sender: TObject);
begin
  if not ApplySource then Exit;
  if FSelected<0 then Exit;
  RecordUndo; FDoc.Lines.Insert(FSelected+1,FDoc.Lines[FSelected]); Inc(FSelected); Changed;
end;

procedure TFomDesignerForm.PageClick(Sender: TObject);
begin
  if not ApplySource then Exit;
  RecordUndo;
  if (FDoc.Lines.Count=0) or (CommandKind(FDoc.Lines[FDoc.Lines.Count-1])<>'E') then FDoc.Lines.Add('E');
  FDoc.Lines.Add('* New page'); Changed;
  FPages.ItemIndex:=FDoc.PageCount-1; RenderDocument;
end;

function TFomDesignerForm.AllowDiscard: Boolean;
var Answer: Integer;
begin
  Result:=True; if not FChanged and not FSourceDirty then Exit;
  Answer:=MessageDlg('変更内容を保存してから続けますか？',mtConfirmation,[mbYes,mbNo,mbCancel],0);
  if Answer=mrCancel then Result:=False
  else if Answer=mrYes then
  begin SaveClick(nil); Result:=not FChanged and not FSourceDirty; end;
end;

procedure TFomDesignerForm.NewClick(Sender: TObject);
begin
  if not AllowDiscard then Exit;
  FDoc.NewDocument; FFileName:=''; FChanged:=False; FSourceDirty:=False; FSelected:=-1;
  FHistory.Clear; FRedo.Clear; RefreshAll;
end;

procedure TFomDesignerForm.LoadDocument(const FileName: string);
var Candidate: TFomDocument;
begin
  Candidate:=TFomDocument.Create;
  try
    Candidate.LoadFromFile(FileName); FDoc.Lines.Assign(Candidate.Lines);
    FFileName:=ExpandFileName(FileName); FChanged:=False; FSourceDirty:=False; FSelected:=-1;
    FHistory.Clear; FRedo.Clear; RefreshAll;
  finally Candidate.Free; end;
end;

procedure TFomDesignerForm.OpenClick(Sender: TObject);
var Dialog: TOpenDialog;
begin
  if not AllowDiscard then Exit;
  Dialog:=TOpenDialog.Create(Self);
  try
    Dialog.Filter:='FOM files (*.fom)|*.fom|All files|*.*';
    Dialog.InitialDir:=ExpandFileName(ExtractFilePath(ParamStr(0))+'..\examples');
    if Dialog.Execute then LoadDocument(Dialog.FileName);
  finally Dialog.Free; end;
end;

procedure TFomDesignerForm.SaveClick(Sender: TObject);
var Temp, BeforeHeader: string; ID: TGUID; Errors: TStringList;
begin
  FSaveSucceeded:=False;
  if not ApplySource then Exit;
  if FFileName='' then begin SaveAsClick(nil); Exit; end;
  Errors:=TStringList.Create;
  try
    FDoc.Validate(Errors,BaseFolder);
    if Errors.Count>0 then begin FErrors.Lines.Assign(Errors); SetStatus('Fix errors before saving.'); Exit; end;
  finally Errors.Free; end;
  BeforeHeader:=FDoc.Lines.Text;
  FDoc.EnsureHeader(ExtractFileName(FFileName));
  if FDoc.Lines.Text<>BeforeHeader then
  begin
    PushUndoSnapshot(BeforeHeader); FRedo.Clear; FChanged:=True; RefreshAll;
  end;
  CreateGUID(ID); Temp:=FFileName+'.'+GUIDToString(ID)+'.tmp';
  try
    FDoc.SaveToFile(Temp);
    if not MoveFileEx(PChar(Temp),PChar(FFileName),MOVEFILE_REPLACE_EXISTING or MOVEFILE_WRITE_THROUGH) then RaiseLastOSError;
  finally if FileExists(Temp) then DeleteFile(Temp); end;
  FChanged:=False; FSaveSucceeded:=True; RefreshAll; SetStatus('保存しました：'+FFileName);
end;

procedure TFomDesignerForm.SaveAsClick(Sender: TObject);
var Dialog: TSaveDialog; Previous,PreviousText: string; WasChanged: Boolean;
begin
  if not ApplySource then Exit;
  Dialog:=TSaveDialog.Create(Self);
  try
    Dialog.Filter:='FOM files (*.fom)|*.fom'; Dialog.DefaultExt:='fom';
    Dialog.Options:=Dialog.Options+[ofOverwritePrompt]; Dialog.FileName:=FFileName;
    if Dialog.Execute then
    begin
      Previous:=FFileName; PreviousText:=FDoc.Lines.Text; WasChanged:=FChanged;
      MakeAbsoluteImages(FDoc.Lines);
      FFileName:=Dialog.FileName; FChanged:=True;
      try
        SaveClick(nil);
      finally
        if not FSaveSucceeded then
        begin FFileName:=Previous; FDoc.Lines.Text:=PreviousText; FChanged:=WasChanged; RefreshAll; end;
      end;
    end;
  finally Dialog.Free; end;
end;

procedure TFomDesignerForm.PreviewClick(Sender: TObject);
var Tool: TPrintTool; Lines: TStringList; FormFile,DataFile: string; I: Integer;
begin
  if not ApplySource then Exit;
  ValidateClick(nil); if FErrors.Lines.Count>0 then Exit;
  FormFile:=TempName('.fom'); DataFile:=TempName('.tmp');
  Lines:=TStringList.Create; Tool:=TPrintTool.Create(nil);
  try
    Lines.Assign(FDoc.Lines); MakeAbsoluteImages(Lines); Lines.SaveToFile(FormFile);
    Lines.Clear; Lines.SaveToFile(DataFile);
    Tool.FormatFile:=FormFile; Tool.WorkFile:=DataFile; Tool.PaperSize:=DMPAPER_A4;
    for I:=0 to FDoc.Lines.Count-1 do
      if CommandKind(FDoc.Lines[I])='P' then Tool.PaperSize:=DMPAPER_USER;
    Tool.ViewTitle:='FOM Designer - printer preview'; Tool.PrintImageView;
  finally
    Tool.Free; Lines.Free; DeleteFile(FormFile); DeleteFile(DataFile);
  end;
end;

procedure TFomDesignerForm.FormCloseCheck(Sender: TObject; var CanClose: Boolean);
begin CanClose:=AllowDiscard; end;

procedure TFomDesignerForm.RunSelfTest;
var Folder, Before: string; Capture: TBitmap; PX,PY: Integer; Fields: TStringList;
  procedure PrepareHandles(Control: TWinControl);
  var I: Integer; R: TRect;
  begin
    GetWindowRect(Control.Handle,R);
    for I:=0 to Control.ControlCount-1 do
      if Control.Controls[I] is TWinControl then PrepareHandles(TWinControl(Control.Controls[I]));
  end;
begin
  Folder:=ExtractFilePath(ParamStr(0));
  FDoc.NewDocument; FDoc.Lines.Add(DefaultCommand('T',100,100));
  FDoc.Lines.Add(DefaultCommand('B',100,250)); FSelected:=FDoc.Lines.Count-1;
  RefreshAll;
  if FErrors.Lines.Count<>0 then raise Exception.Create(FErrors.Text);
  InsertCommand('X',100,700);
  FGrid.Cells[1,4]:='Editor self-test'; ApplyProperties(nil);
  if Pos('Editor self-test',FDoc.Lines[FSelected])=0 then raise Exception.Create('Property editing failed.');
  UndoClick(nil); RedoClick(nil);
  if Pos('Editor self-test',FDoc.Lines[FSelected])=0 then raise Exception.Create('Undo/redo failed.');
  PX:=20+Round(110*FScale); PY:=20+Round(710*FScale);
  MouseDownPage(FPaint,mbLeft,[],PX,PY);
  MouseMovePage(FPaint,[ssLeft],PX+Round(100*FScale),PY+Round(100*FScale));
  MouseUpPage(FPaint,mbLeft,[],PX+Round(100*FScale),PY+Round(100*FScale));
  Fields:=TStringList.Create;
  try
    SplitCommand(FDoc.Lines[FSelected],Fields);
    if (Fields[0]<>'200') or (Fields[1]<>'800') then
      raise Exception.Create('Mouse placement/drag coordinates failed.');
  finally Fields.Free; end;
  Before:=FDoc.Lines.Text;
  FSource.Lines.Add('B0;0;100;100;2;99;0;14;1;');
  if ApplySource then raise Exception.Create('Invalid source was accepted.');
  if FDoc.Lines.Text<>Before then raise Exception.Create('Invalid source replaced the document.');
  UndoClick(nil);
  FImage.SaveToFile(Folder+'editor-selftest.bmp');
  FSource.Lines.Add(DefaultCommand('C',100,950));
  if not ApplySource then raise Exception.Create('Source sync failed.');
  if FErrors.Lines.Count>0 then raise Exception.Create(FErrors.Text);
  FFileName:=Folder+'editor-selftest.fom'; SaveClick(nil);
  if FChanged then raise Exception.Create('Save failed.');
  LoadDocument(FFileName);
  if FErrors.Lines.Count>0 then raise Exception.Create(FErrors.Text);
  if ParamCount>1 then LoadDocument(ParamStr(2));
  if FErrors.Lines.Count>0 then raise Exception.Create(FErrors.Text);
  FImage.SaveToFile(Folder+'sample-page.bmp');
  Capture:=TBitmap.Create;
  try
    PrepareHandles(Self);
    Capture.Width:=Width; Capture.Height:=Height;
    PaintTo(Capture.Canvas,0,0);
    Capture.SaveToFile(Folder+'editor-window.bmp');
  finally Capture.Free; end;
  FDoc.NewDocument; FFileName:=''; FChanged:=False; FSourceDirty:=False;
end;

end.
