unit PT_EditFile;


interface

uses Windows, SysUtils, Forms,
   Classes, Controls, Dialogs, Menus, StdCtrls, Clipbrd;

const
  Head0 = '*******************************************************************************';
  Head1 = '*  PROGRAM:      .FOM';
  Head2 = '*';
  Head3 = '*  WRITTEN BY:   ';
  Head4 = '*';
  Head5 = '*  DATE:         ';
  Head6 = '*';
  Head7 = '*                ﾊﾟﾗﾒｰﾀ:  Txxx;xxx;....;←最後は必ずﾊﾟﾗﾒｰﾀの区切り文字'';''で終る';
  Head8 = '*                        ↑';
  Head9 = '*                        先頭の1文字が印刷ｵﾌﾞｼﾞｪｸﾄ種類を指定';
  Head10 = '*';
  Head11 = '*                        大きさ、位置共に1/10mm単位で指定  1cm = "100"';
  Head12 = '*';
  Head13 = '*                        ※ﾊﾟﾗﾒｰﾀは、必ず１行でなくてはならない。(254文字以内)';
  Head14 = '*';
  Head15 = '*                <ﾃｷｽﾄ>        T<X位置>;<Y位置>;<印刷ﾃﾞｰﾀ>;';
  Head16 = '*                               [<ﾌｫﾝﾄ名>;][<ﾌｫﾝﾄｻｲｽﾞ>;][<ﾌｫﾝﾄｵﾌﾟｼｮﾝ>;]';
  Head17 = '*                               [<ﾊﾞｯｸｸﾞﾗｳﾝﾄﾞﾌﾞﾗｼｸﾘｱｰﾓｰﾄﾞ>;<回転方向>;]' + '*';
  Head18 = '*';
  Head19 = '*                <ﾚｲｱｳﾄﾃｷｽﾄ>   X<X位置>;<Y位置>;<印字幅>;<印刷ﾃﾞｰﾀ>;<ﾚｲｱｳﾄ>;';
  Head20 = '*                               [<ﾌｫﾝﾄ名>;][<ﾌｫﾝﾄｻｲｽﾞ>;][<ﾌｫﾝﾄｵﾌﾟｼｮﾝ>;]';
  Head21 = '*                               [<ﾊﾞｯｸｸﾞﾗｳﾝﾄﾞﾌﾞﾗｼｸﾘｱｰﾓｰﾄﾞ>;]' + '*';
  Head22 = '*';
  Head23 = '*                <ﾚｲｱｳﾄﾃｷｽﾄHV> X<X位置>;<Y位置>;<印字幅>;<印字高さ>;<印刷ﾃﾞｰﾀ>;';
  Head24 = '*                               <幅方向ﾚｲｱｳﾄ>;<高さ方向ﾚｲｱｳﾄ>;';
  Head25 = '*                               [<ﾌｫﾝﾄ名>;][<ﾌｫﾝﾄｻｲｽﾞ>;][<ﾌｫﾝﾄｵﾌﾟｼｮﾝ>;]';
  Head26 = '*                               [<ﾊﾞｯｸｸﾞﾗｳﾝﾄﾞﾌﾞﾗｼｸﾘｱｰﾓｰﾄﾞ>;]' + '*';
  Head27 = '*';
  Head28 = '*                <ﾗｲﾝﾃｷｽﾄ>     A<X位置>;<Y位置>;<印刷ﾃﾞｰﾀ>;';
  Head29 = '*                               [<ﾌｫﾝﾄ名>;][<ﾌｫﾝﾄｻｲｽﾞ>;][<ﾌｫﾝﾄｵﾌﾟｼｮﾝ>;]';
  Head30 = '*                               [<ﾊﾞｯｸｸﾞﾗｳﾝﾄﾞﾌﾞﾗｼｸﾘｱｰﾓｰﾄﾞ>;]' + '*';
  Head31 = '*';
  Head32 = '*                <ﾗｲﾝ>         L<X位置>;<Y位置>;<X2位置>;<Y2位置>;';
  Head33 = '*                               [<ﾍﾟﾝ幅>;][<ﾍﾟﾝｽﾀｲﾙ>;][<ﾍﾟﾝｶﾗｰ>;]';
  Head34 = '*';
  Head35 = '*                <ﾎﾞｯｸｽ>       B<X位置>;<Y位置>;<X2位置>;<Y2位置>;';
  Head36 = '*                               [<ﾍﾟﾝ幅>;][<ﾍﾟﾝｽﾀｲﾙ>;][<ﾍﾟﾝｶﾗｰ>;]';
  Head37 = '*                               [<ﾌﾞﾗｼｶﾗｰ>;][<ﾌﾞﾗｼｽﾀｲﾙ>;]';
  Head38 = '*';
  Head39 = '*                <角丸ﾎﾞｯｸｽ>   R<X位置>;<Y位置>;<X2位置>;<Y2位置>;';
  Head40 = '*                               [<ﾍﾟﾝ幅>;][<ﾍﾟﾝｽﾀｲﾙ>;][<ﾍﾟﾝｶﾗｰ>;]';
  Head41 = '*                               [<ﾌﾞﾗｼｶﾗｰ>;][<ﾌﾞﾗｼｽﾀｲﾙ>;]';
  Head42 = '*';
  Head43 = '*                <塗潰ﾎﾞｯｸｽ>   F<X位置>;<Y位置>;<X2位置>;<Y2位置>;<ｶﾗｰ>;';
  Head44 = '*';
  Head45 = '*                <ｻｰｸﾙ>        C<X位置>;<Y位置>;<X2位置>;<Y2位置>;';
  Head46 = '*                               [<ﾍﾟﾝ幅>;][<ﾍﾟﾝｽﾀｲﾙ>;][<ﾍﾟﾝｶﾗｰ>;]';
  Head47 = '*                               [<ﾌﾞﾗｼｶﾗｰ>;][<ﾌﾞﾗｼｽﾀｲﾙ>;]';
  Head48 = '*';
  Head49 = '*                <ｲﾒｰｼﾞ>       I<X位置>;<Y位置>;<X2位置>;<Y2位置>;<ﾌｧｲﾙ名>;';
  Head50 = '*';
  Head51 = '*                <ﾊﾞｰｺｰﾄﾞ>     Z<X位置>;<Y位置>;<印字幅>;<印字高さ>;<ｺｰﾄﾞ>;';
  Head52 = '*                               <種類>;<回転方向>;';
  Head53 = '*';
  Head54 = '*                <改ﾍﾟｰｼﾞ>     E';
  Head55 = '*';
  Head56 = '*******************************************************************************';

type
  TFomEditor = class(TForm)
    MainMenu1: TMainMenu;
    Edit1: TMenuItem;
    Paste1: TMenuItem;
    Copy1: TMenuItem;
    Cut1: TMenuItem;
    File1: TMenuItem;
    Exit1: TMenuItem;
    N1: TMenuItem;
    SaveAs1: TMenuItem;
    Save1: TMenuItem;
    Open1: TMenuItem;
    Memo1: TMemo;
    Delete1: TMenuItem;
    OpenFileDialog: TOpenDialog;
    SaveFileDialog: TSaveDialog;
    New1: TMenuItem;
    SelectAll1: TMenuItem;
    procedure Exit1Click(Sender: TObject);
    procedure Cut1Click(Sender: TObject);
    procedure Copy1Click(Sender: TObject);
    procedure Paste1Click(Sender: TObject);
    procedure Delete1Click(Sender: TObject);
    procedure EditClick(Sender: TObject);
    procedure Open1Click(Sender: TObject);
    procedure FormCloseQuery(Sender: TObject; var CanClose: Boolean);
    procedure Save1Click(Sender: TObject);
    procedure SaveAs1Click(Sender: TObject);
    procedure New1Click(Sender: TObject);
    procedure SelectAll1Click(Sender: TObject);
    procedure Header_Set;
  private
    { Private 宣言 }
    PathName: String;
  public
    { Public 宣言 }
    procedure Open(const FileName: string);
  end;

var
  FomEditor: TFomEditor;
  FOMFileName: string;
  procedure StartEditFile(FormatFName, TempFileName: PChar); export;

const
 DefaultFileName = '無題.fom';

implementation

{$R *.DFM}

procedure StartEditFile(FormatFName, TempFileName: PChar);
{var
  {FormatFile: TextFile;}
begin
  FOMFileName := StrPas(FormatFName);
  try
     FomEditor := TFomEditor.Create(Application);
     with FomEditor do begin
     if (Length(FOMFileName) > 0) then begin
       if (FileExists(FOMFileName)) then begin
          PathName := FOMFileName;
       end else begin
        MessageDlg('"'+FOMFileName+'"が見つかりません!', mtError, [mbOK], 0);
        exit;
       end;
     end else begin
       PathName := StrPas(TempFileName);
     end;
     Open(PathName);
     Show;
  end;
  finally
  {ｸﾘｰﾝｱｯﾌﾟ}
  end;
end;

procedure TFomEditor.Open(const FileName: string);
begin
     PathName := FileName;
     if (PathName <> DefaultFileName) then 
        Memo1.Lines.LoadFromFile(PathName)
     else
        Header_Set;
     Memo1.SelStart := 0;
     Caption := ExtractFileName(PathName);
     Memo1.Modified := False;
end;

procedure TFomEditor.Exit1Click(Sender: TObject);
var
CanClose: Boolean;
begin
     CanClose := True;
     if (Memo1.Modified = True) then
        FormCloseQuery(Sender, CanClose);
     if (CanClose = True) then
        FomEditor.Release;
end;


procedure TFomEditor.Cut1Click(Sender: TObject);
begin
     Memo1.CutToClipboard;
end;

procedure TFomEditor.Copy1Click(Sender: TObject);
begin
     Memo1.CopyToClipBoard;
end;

procedure TFomEditor.Paste1Click(Sender: TObject);
begin
     Memo1.PasteFromClipboard;
end;

procedure TFomEditor.Delete1Click(Sender: TObject);
begin
     Memo1.ClearSelection;
end;

procedure TFomEditor.EditClick(Sender: TObject);
var
   HasSelection: Boolean;
begin
     Paste1.Enabled:= Clipboard.HasFormat(CF_TEXT);
     HasSelection := Memo1.SelLength > 0;
     Copy1.Enabled := HasSelection;
     Delete1.Enabled := HasSelection;
     Cut1.Enabled := HasSelection;
end;

procedure TFomEditor.Open1Click(Sender: TObject);
var
CanClose: Boolean;
begin
     CanClose := True;
     FormCloseQuery(Sender, CanClose);
     if (CanClose = True) then begin
        if (OpenFileDialog.Execute) then begin
           Memo1.Clear;
           FomEditor.Open(OpenFileDialog.FileName);
        end;
     end;
end;

procedure TFomEditor.FormCloseQuery(Sender: TObject;
  var CanClose: Boolean);
  const
  SWarningText = '%sは変更されています. 保存しますか?';
begin
     if (Memo1.Modified = True) then begin
        case MessageDlg(Format(SWarningText, [PathName]), mtConfirmation,
        [mbYes, mbNo, mbCancel], 0) of
        id_Yes: Save1Click(Self);
        id_Cancel: CanClose := False;
        end;
      end;
end;

procedure TFomEditor.Save1Click(Sender: TObject);
begin
     if (PathName = DefaultFileName) then 
        SaveAs1Click(Sender)
     else begin
          Memo1.Lines.SaveToFile(PathName);
          Memo1.Modified := False;
     end;
end;

procedure TFomEditor.SaveAs1Click(Sender: TObject);
begin
     SaveFileDialog.FileName := PathName;
     if SaveFileDialog.Execute then begin
        PathName := SaveFileDialog.FileName;
        Caption := ExtractFileName(PathName);
        Save1Click(Sender);
     end;
end;


procedure TFomEditor.New1Click(Sender: TObject);
var
CanClose: Boolean;
begin
     CanClose := True;
     FormCloseQuery(Sender, CanClose);
     if (CanClose = True) Then begin
        Memo1.Clear;
        FomEditor.Open(DefaultFileName);
     end;
end;

procedure TFomEditor.SelectAll1Click(Sender: TObject);
begin
     Memo1.SelectAll;
end;

procedure TFomEditor.Header_Set;
begin
  Memo1.Clear;
//  Memo1.Text := Head;
  Memo1.Lines.Add(Head1);
  Memo1.Lines.Add(Head2);
  Memo1.Lines.Add(Head3);
  Memo1.Lines.Add(Head4);
  Memo1.Lines.Add(Head5);
  Memo1.Lines.Add(Head6);
  Memo1.Lines.Add(Head7);
  Memo1.Lines.Add(Head8);
  Memo1.Lines.Add(Head9);
  Memo1.Lines.Add(Head10);
  Memo1.Lines.Add(Head11);
  Memo1.Lines.Add(Head12);
  Memo1.Lines.Add(Head13);
  Memo1.Lines.Add(Head14);
  Memo1.Lines.Add(Head15);
  Memo1.Lines.Add(Head16);
  Memo1.Lines.Add(Head17);
  Memo1.Lines.Add(Head18);
  Memo1.Lines.Add(Head19);
  Memo1.Lines.Add(Head20);
  Memo1.Lines.Add(Head21);
  Memo1.Lines.Add(Head22);
  Memo1.Lines.Add(Head23);
  Memo1.Lines.Add(Head24);
  Memo1.Lines.Add(Head25);
  Memo1.Lines.Add(Head26);
  Memo1.Lines.Add(Head27);
  Memo1.Lines.Add(Head28);
  Memo1.Lines.Add(Head29);
  Memo1.Lines.Add(Head30);
  Memo1.Lines.Add(Head31);
  Memo1.Lines.Add(Head32);
  Memo1.Lines.Add(Head33);
  Memo1.Lines.Add(Head34);
  Memo1.Lines.Add(Head35);
  Memo1.Lines.Add(Head36);
  Memo1.Lines.Add(Head37);
  Memo1.Lines.Add(Head38);
  Memo1.Lines.Add(Head39);
  Memo1.Lines.Add(Head40);
  Memo1.Lines.Add(Head41);
  Memo1.Lines.Add(Head42);
  Memo1.Lines.Add(Head43);
  Memo1.Lines.Add(Head44);
  Memo1.Lines.Add(Head45);
  Memo1.Lines.Add(Head46);
  Memo1.Lines.Add(Head47);
  Memo1.Lines.Add(Head48);
  Memo1.Lines.Add(Head49);
  Memo1.Lines.Add(Head50);
  Memo1.Lines.Add(Head51);
  Memo1.Lines.Add(Head52);
  Memo1.Lines.Add(Head53);
  Memo1.Lines.Add(Head54);
  Memo1.Lines.Add(Head55);
end;

end.
