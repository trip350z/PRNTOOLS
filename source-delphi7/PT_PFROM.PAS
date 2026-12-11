unit PT_PFROM;


interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls,
  Forms, Dialogs, StdCtrls, FileCtrl, Spin, Buttons,
	PT_PRINTOUT, PT_Imagedsp, PT_EditFile;
type
  TPfmViewForm = class(TForm)
    DirectoryListBox1: TDirectoryListBox;
    DriveComboBox1: TDriveComboBox;
    FileListBox1: TFileListBox;
    TopMarginSpin: TSpinEdit;
    LeftMarginSpin: TSpinEdit;
    Label6: TLabel;
    Label7: TLabel;
    GroupBox1: TGroupBox;
    Label1: TLabel;
    XSpin: TSpinEdit;
    Label3: TLabel;
    WSpin: TSpinEdit;
    Label4: TLabel;
    HSpin: TSpinEdit;
    YSpin: TSpinEdit;
    Label2: TLabel;
    GroupBox2: TGroupBox;
    Label5: TLabel;
    PaperSize: TComboBox;
    ProtButton: TRadioButton;
    LandButton: TRadioButton;
    CloseButton: TBitBtn;
    ViewButton: TBitBtn;
    PrintButton: TBitBtn;
    EditButton: TBitBtn;
    PFomBox: TCheckBox;
    PDCheck: TCheckBox;
    procedure ViewButtonOnclick(Sender: TObject);
    procedure PrintButtonOnClick(Sender: TObject);
    procedure DriveComboBox1Change(Sender: TObject);
    procedure DirectoryListBox1Change(Sender: TObject);
    procedure EditFileButtonClick(Sender: TObject);
    procedure FormActivate(Sender: TObject);
  private
    { Private 宣言 }
  public
    { Public 宣言 }
  end;

var
  PfmViewForm: TPfmViewForm;

const
 DefaultFileName = '無題.fom';
 
implementation

{$R *.DFM}

procedure TPfmViewForm.PrintButtonOnClick(Sender: TObject);
var
{ long filename に対応 }
  FormatFName: string;
  TmpName: array[0..10] of Char;
  Orient: Integer;
  fp: TextFile;
  RanNum: Integer;
  STName: string;
begin
  FormatFName := FileListBox1.FileName;
  if (ProtButton.Checked) then
    Orient := 0
  else
    Orient := 1;

  { ﾃﾞｰﾀ用の空のﾌｧｲﾙ作成 }
  RanNum := Random(9999);
  STName := concat('P', IntToStr(RanNum), '.tmp');
  StrPCopy(TmpName, STName);
  AssignFile(fp, STName);
  Rewrite(fp);
  CloseFile(fp);

  { 印刷 }
  try
    ScalPrint(PChar(FormatFName), TmpName, '只今印刷テスト中...',
       StrToIntdef(Copy(PaperSize.Text, 1, 3), 0), Orient, TopMarginSpin.Value,
       LeftMarginSpin.Value, 0, PFomBox.Checked, PDCheck.Checked, -1, 0, 0, '');
  except
    MessageDlg('Error: SCLPRN32EX.DLL', mtError, [mbOK], 0);
  end;
  Erase(fp);
end;

procedure TPfmViewForm.ViewButtonOnclick(Sender: TObject);
var
{ long filename に対応 }
  FormatFName: string;
  TmpName: array[0..10] of Char;
  Orient: Integer;
  fp: TextFile;
  RanNum: Integer;
  STName: string;
begin
  FormatFName := FileListBox1.FileName;
  if (ProtButton.Checked) then
    Orient := 0
  else
    Orient := 1;

  { ﾃﾞｰﾀ用の空のﾌｧｲﾙ作成 }
  RanNum := Random(9999);
  STName := concat('V', IntToStr(RanNum), '.tmp');
  StrPCopy(TmpName, STName);
  AssignFile(fp, STName);
  Rewrite(fp);
  CloseFile(fp);

  { 印刷ﾌﾟﾚﾋﾞｭｰ表示 }
  try
    PrintImageDisp('', PChar(FormatFName), TmpName,
        StrToIntdef(Copy(PaperSize.Text, 1, 3), 0), Orient,
        TopMarginSpin.Value, LeftMarginSpin.Value, 0,
        XSpin.Value ,YSpin.Value, WSpin.Value, HSpin.Value,
        PFomBox.Checked, PDCheck.Checked, '');
  except
    MessageDlg('Error: SCLPRN32EX.DLL', mtError, [mbOK], 0);
  end;
  Erase(fp);
end;

procedure TPfmViewForm.DriveComboBox1Change(Sender: TObject);
begin
  DirectoryListBox1.Drive := DriveComboBox1.Drive;
end;

procedure TPfmViewForm.DirectoryListBox1Change(Sender: TObject);
begin
  FileListBox1.Directory := DirectoryListBox1.Directory;
end;

procedure TPfmViewForm.EditFileButtonClick(Sender: TObject);
var
{ long filename に対応 }
  FormatFName: string;
  fp: TextFile;
begin
  FormatFName := FileListBox1.FileName;
  { ﾃﾞｰﾀ用の空のﾌｧｲﾙ作成 }
  AssignFile(fp, DefaultFileName);
  Rewrite(fp);
  CloseFile(fp);
  
  try
  StartEditFile(PChar(FormatFName), DefaultFileName);
  except
    MessageDlg('Error: SCALPRNEX.DLL', mtError, [mbOK], 0);
  end;
  Erase(fp);
end;

procedure TPfmViewForm.FormActivate(Sender: TObject);
begin
Randomize;
end;

end.
