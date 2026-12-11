unit MainEditor;

{$mode delphi}{$H+}{$codepage utf8}

interface

uses SysUtils, Classes, Types, Graphics, Controls, Forms,
  Dialogs, StdCtrls, ExtCtrls, ComCtrls, Grids, Menus, FomModel;

type
  TFomDesignerForm = class(TForm)
  private
    FDoc: FomModel.TFomDocument;
    FHistory, FRedo: TStringList;
    FImage: TBitmap;
    FFileName, FAddKind: string;
    FChanged, FUpdating, FSourceDirty, FDragging, FSaveSucceeded: Boolean;
    FSelected, FDragX, FDragY, FDragDX, FDragDY: Integer;
    FWidth, FHeight, FTop, FLeft: Integer;
    FScale: Double;
    FResizeCorner: Integer;
    function CanResize: Boolean;
    function DragBounds: TRect;
    function ResizeSelected: Boolean;
  private
    FTabs: TPageControl;
    FDesignTab, FSourceTab: TTabSheet;
    FSource, FErrors: TMemo;
    FObjects: TListBox;
    FGrid: TStringGrid;
    FFontEditor: TPickListCellEditor;
    FPages, FZoom, FEncoding: TComboBox;
    FSnap, FShowGrid: TCheckBox;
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
    procedure PropertyHint(Sender: TObject; ACol, ARow: Integer; var HintText: string);
    procedure SelectPropertyEditor(Sender: TObject; ACol, ARow: Integer; var Editor: TWinControl);
    procedure SelectObjectLine(Index: Integer);
    procedure RenderDocument;
    procedure MakeAbsoluteImages(Lines: TStrings);
    procedure SetStatus(const Text: string);
    procedure ExitClick(Sender: TObject);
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
    procedure GridVisibilityChange(Sender: TObject);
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

uses PT_PRNTOOL, PT_FomCore, PT_FomRender, LazFileUtils, FomPropertyHelp;

procedure ReplaceSavedFile(const Temp,Target: string);
var Backup: string; ID: TGUID; HadTarget: Boolean;
begin
  CreateGUID(ID); Backup:=Target+'.'+GUIDToString(ID)+'.bak';
  HadTarget:=FileExists(Target);
  if HadTarget and not RenameFile(Target,Backup) then
    raise EInOutError.Create('Cannot back up target: '+Target);
  if not RenameFile(Temp,Target) then
  begin
    if HadTarget and not RenameFile(Backup,Target) then
      raise EInOutError.Create('Save failed. Original retained at '+Backup);
    raise EInOutError.Create('Cannot save: '+Target);
  end;
  if HadTarget then DeleteFile(Backup);
end;

function TempName(const Extension: string): string;
var ID: TGUID;
begin
  CreateGUID(ID);
  Result:=IncludeTrailingPathDelimiter(GetTempDir(False))+'FomDesigner-'+GUIDToString(ID)+Extension;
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
  if Kind='Z' then Result:='Barcode';
end;

constructor TFomDesignerForm.Create(AOwner: TComponent);
var Tools, Side, Options, Footer: TPanel; Button: TButton;
  MainMenu: TMainMenu; FileMenu, EditMenu, DocumentMenu: TMenuItem;
  I: Integer; Kinds: array[0..11] of string;
  function MenuGroup(const Text: string): TMenuItem;
  begin
    Result:=TMenuItem.Create(Self); Result.Caption:=Text;
    MainMenu.Items.Add(Result);
  end;
  procedure MenuAction(Parent: TMenuItem; const Text: string; Handler: TNotifyEvent);
  var Item: TMenuItem;
  begin
    Item:=TMenuItem.Create(Self); Item.Caption:=Text; Item.OnClick:=Handler;
    Parent.Add(Item);
  end;
  procedure Action(Parent: TWinControl; const CaptionText: string; X, W: Integer; Handler: TNotifyEvent);
  begin
    Button:=TButton.Create(Self); Button.Parent:=Parent; Button.Caption:=CaptionText;
    Button.SetBounds(X,7,W,27); Button.OnClick:=Handler;
  end;
begin
  inherited CreateNew(AOwner);
  Caption:='PRNTOOL FOM Designer'; Position:=poScreenCenter;
  Width:=1280; Height:=850; Constraints.MinWidth:=1050; Constraints.MinHeight:=650;
  Font.Name:='default'; Font.Size:=9; OnCloseQuery:=FormCloseCheck;
  FDoc:=FomModel.TFomDocument.Create; FHistory:=TStringList.Create; FRedo:=TStringList.Create;
  FImage:=TBitmap.Create; FSelected:=-1; FScale:=96/254;
  MainMenu:=TMainMenu.Create(Self); Menu:=MainMenu;
  FileMenu:=MenuGroup('ファイル(&F)');
  MenuAction(FileMenu,'新規(&N)',NewClick);
  MenuAction(FileMenu,'開く(&O)...',OpenClick);
  MenuAction(FileMenu,'保存(&S)',SaveClick);
  MenuAction(FileMenu,'名前を付けて保存(&A)...',SaveAsClick);
  MenuAction(FileMenu,'-',nil);
  MenuAction(FileMenu,'印刷プレビュー(&P)...',PreviewClick);
  MenuAction(FileMenu,'-',nil);
  MenuAction(FileMenu,'終了(&X)',ExitClick);
  EditMenu:=MenuGroup('編集(&E)');
  MenuAction(EditMenu,'元に戻す(&U)',UndoClick);
  MenuAction(EditMenu,'やり直し(&R)',RedoClick);
  DocumentMenu:=MenuGroup('文書(&D)');
  MenuAction(DocumentMenu,'コードを反映(&A)',ApplyClick);
  MenuAction(DocumentMenu,'入力確認(&V)',ValidateClick);
  MenuAction(DocumentMenu,'ページ追加(&P)',PageClick);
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
  FEncoding:=TComboBox.Create(Self); FEncoding.Parent:=Options;
  FEncoding.SetBounds(460,7,210,23); FEncoding.Style:=csDropDownList;
  FEncoding.Items.Add('保存: UTF-8 (LCL)'); FEncoding.Items.Add('保存: CP932 (Delphi 7)');
  FEncoding.ItemIndex:=0;
  FShowGrid:=TCheckBox.Create(Self); FShowGrid.Parent:=Options;
  FShowGrid.SetBounds(690,7,220,24); FShowGrid.Caption:='グリッド表示（5mm）';
  FShowGrid.Checked:=True; FShowGrid.OnClick:=GridVisibilityChange;
  FObjects:=TListBox.Create(Self); FObjects.Parent:=Self; FObjects.Align:=alLeft; FObjects.Width:=215;
  FObjects.OnClick:=ObjectClick; FObjects.Font.Name:='default';
  Side:=TPanel.Create(Self); Side.Parent:=Self; Side.Align:=alRight; Side.Width:=310;
  Button:=TButton.Create(Self); Button.Parent:=Side; Button.Align:=alBottom; Button.Height:=32;
  Button.Caption:='属性を反映（寸法は0.1mm）'; Button.OnClick:=ApplyProperties;
  Button:=TButton.Create(Self); Button.Parent:=Side; Button.Align:=alBottom; Button.Height:=30;
  Button.Caption:='選択行を複製'; Button.OnClick:=DuplicateClick;
  Button:=TButton.Create(Self); Button.Parent:=Side; Button.Align:=alBottom; Button.Height:=30;
  Button.Caption:='選択行を削除'; Button.OnClick:=DeleteClick;
  FGrid:=TStringGrid.Create(Self); FGrid.Parent:=Side; FGrid.Align:=alClient;
  FFontEditor:=TPickListCellEditor.Create(Self); FFontEditor.Parent:=FGrid;
  FFontEditor.Visible:=False; FFontEditor.Style:=csDropDown;
  FFontEditor.Items.Assign(Screen.Fonts);
  FFontEditor.Items.Insert(0,'default'); FFontEditor.DropDownCount:=16;
  FGrid.OnSelectEditor:=SelectPropertyEditor;
  FGrid.ShowHint:=True; FGrid.OnGetCellHint:=PropertyHint;
  FGrid.Options:=FGrid.Options+[goCellHints];
  FGrid.ColCount:=2; FGrid.FixedCols:=1; FGrid.RowCount:=2; FGrid.FixedRows:=1;
  FGrid.ColWidths[0]:=112; FGrid.ColWidths[1]:=170; FGrid.Options:=FGrid.Options+[goEditing];
  FGrid.Cells[0,0]:='項目'; FGrid.Cells[1,0]:='値';
  FTabs:=TPageControl.Create(Self); FTabs.Parent:=Self; FTabs.Align:=alClient; FTabs.OnChanging:=TabChanging;
  FDesignTab:=TTabSheet.Create(Self); FDesignTab.PageControl:=FTabs; FDesignTab.Caption:='画面で編集';
  FSourceTab:=TTabSheet.Create(Self); FSourceTab.PageControl:=FTabs; FSourceTab.Caption:='コマンド編集（UTF-8）';
  FSource:=TMemo.Create(Self); FSource.Parent:=FSourceTab; FSource.Align:=alClient;
  FSource.ScrollBars:=ssBoth; FSource.WordWrap:=False; FSource.Font.Name:='default';
  FSource.OnChange:=SourceChange; FSource.MaxLength:=0;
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
        if (K<>'') and (K<>'*') then FObjects.Items.AddObject(Name,TObject(PtrInt(I)));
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
    if PtrInt(FObjects.Items.Objects[I])=Index then
    begin FObjects.ItemIndex:=I; Break; end;
end;

procedure TFomDesignerForm.PropertyHint(Sender: TObject; ACol, ARow: Integer; var HintText: string);
begin
  HintText:='';
  if (ARow>0) and (ARow<FGrid.RowCount) then
    HintText:=PropertyHelp(FGrid.Cells[0,ARow]);
  if HintText<>'' then HintText:=FGrid.Cells[0,ARow]+LineEnding+HintText;
end;

procedure TFomDesignerForm.SelectPropertyEditor(Sender: TObject; ACol, ARow: Integer;
  var Editor: TWinControl);
begin
  if (ACol=1) and (ARow>0) and (ARow<FGrid.RowCount) and
    (FGrid.Cells[0,ARow]='Font') then Editor:=FFontEditor;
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
          if not FilenameIsAbsolute(Name) then Name:=ExpandFileName(IncludeTrailingPathDelimiter(BaseFolder)+Name);
          F[4]:=Name; Lines[I]:=JoinCommand('I',F);
        end;
      end;
  finally F.Free; end;
end;

procedure TFomDesignerForm.RenderDocument;
var Errors,Lines: TStringList; RenderDoc: PT_FomCore.TFomDocument;
  Options: TFomRenderOptions; I,N,P: Integer;
  PixelWidth,PixelHeight: Integer;
begin
  if FImage=nil then Exit;
  Errors:=TStringList.Create; Lines:=TStringList.Create;
  try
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
  if FShowGrid.Checked and (FImage.Width>0) and (FImage.Height>0) then
  begin
    FImage.Canvas.Pen.Width:=1; FImage.Canvas.Pen.Style:=psDot;
    for N:=1 to (FWidth-1) div 50 do
    begin
      if N mod 2=0 then FImage.Canvas.Pen.Color:=$00C8B8A8
      else FImage.Canvas.Pen.Color:=$00E4DCD4;
      P:=Round(N*50*FScale);
      FImage.Canvas.MoveTo(P,0); FImage.Canvas.LineTo(P,FImage.Height);
    end;
    for N:=1 to (FHeight-1) div 50 do
    begin
      if N mod 2=0 then FImage.Canvas.Pen.Color:=$00C8B8A8
      else FImage.Canvas.Pen.Color:=$00E4DCD4;
      P:=Round(N*50*FScale);
      FImage.Canvas.MoveTo(0,P); FImage.Canvas.LineTo(FImage.Width,P);
    end;
    FImage.Canvas.Pen.Style:=psSolid;
  end;

    FDoc.PageLines(SelectedPage,Lines); MakeAbsoluteImages(Lines);
    for I:=Lines.Count-1 downto 0 do
      if (FieldNames(CommandKind(Lines[I]))='') and
        (CommandKind(Lines[I])<>'E') then Lines.Delete(I);
    RenderDoc:=PT_FomCore.TFomDocument.Create;
    try
      RenderDoc.BaseDirectory:=BaseFolder; RenderDoc.LoadText(Lines.Text);
      Options:=DefaultRenderOptions;
      Options.DPIX:=FScale*254; Options.DPIY:=Options.DPIX;
      Options.MarginLeft:=FLeft; Options.MarginTop:=FTop;
      if RenderDoc.PageCount>0 then RenderFomPage(RenderDoc,0,FImage.Canvas,Options);
    finally RenderDoc.Free; end;
    FPaint.SetBounds(0,0,PixelWidth+40,PixelHeight+40); FPaint.Invalidate;
    SetStatus('選択してドラッグで移動。寸法は0.1mm単位です。プリンタでの結果は印刷プレビューで確認してください。');
  except
    on E: Exception do
    begin FErrors.Lines.Add('Render: '+E.Message); SetStatus('Could not render. Source has not been discarded.'); end;
  end;
   finally Lines.Free; Errors.Free; end;
end;

function TFomDesignerForm.CanResize: Boolean;
var K: string;
begin
  Result:=False;
  if (FSelected<0) or (FSelected>=FDoc.Lines.Count) then Exit;
  K:=CommandKind(FDoc.Lines[FSelected]);
  Result:=(K='L') or (K='B') or (K='R') or (K='F') or (K='C') or (K='I') or
    (K='X') or (K='V') or (K='VH') or (K='Z');
end;

function TFomDesignerForm.DragBounds: TRect;
var F: TStringList;
begin
  if CommandKind(FDoc.Lines[FSelected])='L' then begin
    F:=TStringList.Create;
    try
      SplitCommand(FDoc.Lines[FSelected],F);
      Result:=Rect(StrToIntDef(F[0],0),StrToIntDef(F[1],0),
        StrToIntDef(F[2],0),StrToIntDef(F[3],0));
    finally F.Free; end;
    if FResizeCorner=0 then OffsetRect(Result,FDragDX,FDragDY)
    else if FResizeCorner=1 then begin
      Inc(Result.Left,FDragDX); Inc(Result.Top,FDragDY);
    end else begin Inc(Result.Right,FDragDX); Inc(Result.Bottom,FDragDY); end;
    Exit;
  end;
  Result:=FDoc.Bounds(FSelected);
  if FResizeCorner=0 then begin OffsetRect(Result,FDragDX,FDragDY); Exit; end;
  if FResizeCorner in [1,3] then Result.Left:=Result.Left+FDragDX
  else Result.Right:=Result.Right+FDragDX;
  if CommandKind(FDoc.Lines[FSelected])<>'X' then
    if FResizeCorner in [1,2] then Result.Top:=Result.Top+FDragDY
    else Result.Bottom:=Result.Bottom+FDragDY;
  if Result.Right<=Result.Left then Result.Right:=Result.Left+10;
  if Result.Bottom<=Result.Top then Result.Bottom:=Result.Top+10;
end;

function TFomDesignerForm.ResizeSelected: Boolean;
var R: TRect; F: TStringList; K: string;
begin
  Result:=CanResize; if not Result then Exit;
  R:=DragBounds; K:=CommandKind(FDoc.Lines[FSelected]); F:=TStringList.Create;
  try
    SplitCommand(FDoc.Lines[FSelected],F);
    if K='Z' then begin
      F[1]:=IntToStr(R.Left); F[2]:=IntToStr(R.Top);
      F[3]:=IntToStr(R.Bottom-R.Top); F[4]:=IntToStr(R.Right-R.Left);
    end else begin
      F[0]:=IntToStr(R.Left); F[1]:=IntToStr(R.Top);
      if (K='X') or (K='V') or (K='VH') then begin
        F[2]:=IntToStr(R.Right-R.Left);
        if K<>'X' then F[3]:=IntToStr(R.Bottom-R.Top);
      end else begin F[2]:=IntToStr(R.Right); F[3]:=IntToStr(R.Bottom); end;
    end;
    FDoc.Lines[FSelected]:=JoinCommand(K,F);
  finally F.Free; end;
end;

procedure TFomDesignerForm.GridVisibilityChange(Sender: TObject);
begin
  if FPaint<>nil then RenderDocument;
end;

procedure TFomDesignerForm.PaintPage(Sender: TObject);
var R: TRect; N, HX, HY: Integer;
begin
  FPaint.Canvas.Brush.Color:=FScroll.Color; FPaint.Canvas.FillRect(FPaint.ClientRect);
  FPaint.Canvas.Draw(20,20,FImage);
  if (FSelected>=0) and (FSelected<FDoc.Lines.Count) then
    if FDoc.PageOfLine(FSelected)=SelectedPage then
    begin
      R:=DragBounds;
      if CommandKind(FDoc.Lines[FSelected])='L' then begin
        R.Left:=20+Round((R.Left+FLeft)*FScale);
        R.Top:=20+Round((R.Top+FTop)*FScale);
        R.Right:=20+Round((R.Right+FLeft)*FScale);
        R.Bottom:=20+Round((R.Bottom+FTop)*FScale);
        FPaint.Canvas.Pen.Color:=clRed; FPaint.Canvas.Pen.Width:=1;
        FPaint.Canvas.Pen.Style:=psDash;
        FPaint.Canvas.MoveTo(R.Left,R.Top); FPaint.Canvas.LineTo(R.Right,R.Bottom);
        FPaint.Canvas.Pen.Style:=psSolid; FPaint.Canvas.Brush.Style:=bsSolid;
        FPaint.Canvas.Brush.Color:=clWhite;
        FPaint.Canvas.Rectangle(R.Left-4,R.Top-4,R.Left+5,R.Top+5);
        FPaint.Canvas.Rectangle(R.Right-4,R.Bottom-4,R.Right+5,R.Bottom+5);
        Exit;
      end;
      if IsDrawing(CommandKind(FDoc.Lines[FSelected])) then
      begin
        R.Left:=20+Round((R.Left+FLeft)*FScale)-3;
        R.Right:=20+Round((R.Right+FLeft)*FScale)+3;
        R.Top:=20+Round((R.Top+FTop)*FScale)-3;
        R.Bottom:=20+Round((R.Bottom+FTop)*FScale)+3;
        FPaint.Canvas.Brush.Style:=bsClear; FPaint.Canvas.Pen.Color:=clRed;
        FPaint.Canvas.Pen.Style:=psDash; FPaint.Canvas.Pen.Width:=1;
        FPaint.Canvas.Rectangle(R); FPaint.Canvas.Brush.Style:=bsSolid;
        if CanResize then begin
          FPaint.Canvas.Pen.Style:=psSolid; FPaint.Canvas.Brush.Color:=clWhite;
          for N:=1 to 4 do begin
            if N in [1,3] then HX:=R.Left+3 else HX:=R.Right-3;
            if N in [1,2] then HY:=R.Top+3 else HY:=R.Bottom-3;
            FPaint.Canvas.Rectangle(HX-4,HY-4,HX+5,HY+5);
          end;
        end;
      end;
    end;
end;

procedure TFomDesignerForm.ObjectClick(Sender: TObject);
var Page: Integer;
begin
  if not ApplySource then Exit;
  if FObjects.ItemIndex<0 then Exit;
  FSelected:=PtrInt(FObjects.Items.Objects[FObjects.ItemIndex]);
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
var PX,PY,I,HX,HY,HandleCount: Integer; R: TRect;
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
  FResizeCorner:=0;
  if CanResize and (FDoc.PageOfLine(FSelected)=SelectedPage) then begin
    R:=FDoc.Bounds(FSelected); HandleCount:=4;
    if CommandKind(FDoc.Lines[FSelected])='L' then begin
      FDragDX:=0; FDragDY:=0; R:=DragBounds; HandleCount:=2;
    end;
    for I:=1 to HandleCount do begin
      if I in [1,3] then HX:=20+Round((R.Left+FLeft)*FScale)
      else HX:=20+Round((R.Right+FLeft)*FScale);
      if I in [1,2] then HY:=20+Round((R.Top+FTop)*FScale)
      else HY:=20+Round((R.Bottom+FTop)*FScale);
      if HandleCount=2 then begin
        if I=1 then begin HX:=20+Round((R.Left+FLeft)*FScale); HY:=20+Round((R.Top+FTop)*FScale); end
        else begin HX:=20+Round((R.Right+FLeft)*FScale); HY:=20+Round((R.Bottom+FTop)*FScale); end;
      end;
      if (Abs(X-HX)<=6) and (Abs(Y-HY)<=6) then begin
        FResizeCorner:=I; FDragging:=True; FDragX:=PX; FDragY:=PY;
        FDragDX:=0; FDragDY:=0; SetCaptureControl(FPaint); Exit;
      end;
    end;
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
var OldText: string; Errors: TStringList; Applied: Boolean;
begin
  if not FDragging then Exit;
  MouseMovePage(Sender,Shift,X,Y);
  FDragging:=False; SetCaptureControl(nil);
  if (FDragDX<>0) or (FDragDY<>0) then
  begin
    OldText:=FDoc.Lines.Text; Errors:=TStringList.Create;
    try
      if FResizeCorner<>0 then Applied:=ResizeSelected
      else Applied:=FDoc.MoveLine(FSelected,FDragDX,FDragDY);
      if Applied then
      begin
        FDoc.Validate(Errors,BaseFolder);
        if Errors.Count=0 then begin PushUndoSnapshot(OldText); FRedo.Clear; FChanged:=True; end
        else begin FDoc.Lines.Text:=OldText; FErrors.Lines.Assign(Errors); end;
      end;
    finally Errors.Free; end;
  end;
  FResizeCorner:=0; FDragDX:=0; FDragDY:=0; RefreshAll;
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
var Candidate: FomModel.TFomDocument; Errors: TStringList;
begin
  Result:=True; if not FSourceDirty then Exit;
  Candidate:=FomModel.TFomDocument.Create; Errors:=TStringList.Create;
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
var D: FomModel.TFomDocument; Errors: TStringList;
begin
  D:=FomModel.TFomDocument.Create; Errors:=TStringList.Create;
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

procedure TFomDesignerForm.ExitClick(Sender: TObject);
begin
  Close;
end;

procedure TFomDesignerForm.NewClick(Sender: TObject);
begin
  if not AllowDiscard then Exit;
  FDoc.NewDocument; FFileName:=''; FChanged:=False; FSourceDirty:=False; FSelected:=-1;
  FHistory.Clear; FRedo.Clear; RefreshAll;
end;

procedure TFomDesignerForm.LoadDocument(const FileName: string);
var Candidate: FomModel.TFomDocument;
begin
  Candidate:=FomModel.TFomDocument.Create;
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
    Dialog.InitialDir:=ExpandFileName(ExtractFilePath(ParamStr(0))+'../examples');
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
    if FEncoding.ItemIndex=1 then FDoc.SaveEncoding:=feCP932 else FDoc.SaveEncoding:=feUTF8;
    FDoc.SaveToFile(Temp);
    ReplaceSavedFile(Temp,FFileName);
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
    Lines.Assign(FDoc.Lines); MakeAbsoluteImages(Lines);
    for I:=Lines.Count-1 downto 0 do
      if (FieldNames(CommandKind(Lines[I]))='') and
        (CommandKind(Lines[I])<>'E') then Lines.Delete(I);
    Lines.SaveToFile(FormFile);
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
var Folder, Before: string; PX,PY: Integer; Fields: TStringList;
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
  PX:=20+Round(150*FScale); PY:=20+Round(730*FScale);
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
  PX:=20+Round((FDoc.Bounds(FSelected).Right+FLeft)*FScale);
  PY:=20+Round((FDoc.Bounds(FSelected).Bottom+FTop)*FScale);
  MouseDownPage(FPaint,mbLeft,[],PX,PY);
  if FResizeCorner=0 then raise Exception.Create('Resize handle not detected');
  MouseMovePage(FPaint,[ssLeft],PX+Round(100*FScale),PY);
  MouseUpPage(FPaint,mbLeft,[],PX+Round(100*FScale),PY);
  Fields:=TStringList.Create;
  try
    SplitCommand(FDoc.Lines[FSelected],Fields);
    if Fields[2]<>'700' then raise Exception.Create('Resize width failed');
  finally Fields.Free; end;
  UndoClick(nil);
  if FDoc.Lines.Text<>Before then raise Exception.Create('Resize undo failed');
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
  FDoc.Lines.Text:='P2100;2970;'+LineEnding+'L100;100;500;100;';
  FSelected:=1; RefreshAll;
  PX:=20+Round(500*FScale); PY:=20+Round(100*FScale);
  MouseDownPage(FPaint,mbLeft,[],PX,PY);
  MouseUpPage(FPaint,mbLeft,[],20+Round(100*FScale),20+Round(500*FScale));
  if FDoc.Lines[1]<>'L100;100;100;500;' then raise Exception.Create('Vertical line resize failed: '+FDoc.Lines[1]);
  PX:=20+Round(100*FScale); PY:=20+Round(100*FScale);
  MouseDownPage(FPaint,mbLeft,[],PX,PY);
  MouseUpPage(FPaint,mbLeft,[],20+Round(600*FScale),20+Round(700*FScale));
  if FDoc.Lines[1]<>'L600;700;100;500;' then raise Exception.Create('Reverse diagonal resize failed');
  UndoClick(nil);
  if FDoc.Lines[1]<>'L100;100;100;500;' then raise Exception.Create('Line resize undo failed');
  FShowGrid.Checked:=False; RenderDocument;
  PX:=Round(100*FScale); PY:=Round(300*FScale);
  if ColorToRGB(FImage.Canvas.Pixels[PX,PY])<>ColorToRGB(clBlack) then
    raise Exception.Create('Baseline line pixel not black');
  FShowGrid.Checked:=True; RenderDocument;
  if ColorToRGB(FImage.Canvas.Pixels[PX,PY])<>ColorToRGB(clBlack) then
    raise Exception.Create('Grid obscured line');

  FDoc.NewDocument; FFileName:=''; FChanged:=False; FSourceDirty:=False;
end;

end.
