program PRNToolDemo;

{$mode objfpc}{$H+}{$codepage utf8}
uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Interfaces, Forms, Classes, SysUtils, Controls, StdCtrls, Dialogs, PT_PrnTool;

type
  TDemoForm=class(TForm)
    Tool: TPrintTool;
    procedure PreviewClick(Sender: TObject);
    procedure PDFClick(Sender: TObject);
    procedure Prepare;
    constructor Create(AOwner: TComponent); override;
  end;
var DemoForm: TDemoForm; Report: TStringList;

constructor TDemoForm.Create(AOwner: TComponent);
var Button: TButton;
begin
  inherited CreateNew(AOwner); Caption:='PRNTOOL LCL'; Width:=480; Height:=180;
  Position:=poScreenCenter; Tool:=TPrintTool.Create(Self); Tool.PaperSize:=DMPAPER_A4;
  Tool.ViewTitle:='LCL 帳票プレビュー';
  Button:=TButton.Create(Self); Button.Parent:=Self; Button.SetBounds(30,35,180,45);
  Button.Caption:='プレビュー'; Button.OnClick:=@PreviewClick;
  Button:=TButton.Create(Self); Button.Parent:=Self; Button.SetBounds(240,35,180,45);
  Button.Caption:='PDF保存'; Button.OnClick:=@PDFClick;
end;
procedure TDemoForm.Prepare;
begin
  Tool.BeginDoc;
  try
    Tool.Text(100,100,'PRNTOOL / Lazarus LCL','default',20,'B');
    Tool.Text(100,250,'Windows・Linux・macOS向けの共通ソースです。');
    Tool.Box(100,450,1900,1000,2,0,'B+','W+',1);
    Tool.LayoutHV(100,450,1800,550,'日本語の帳票','C','C','default',18);
    Tool.BarCode(100,1200,150,900,'12345678','ITF');
  finally Tool.EndDoc; end;
end;
procedure TDemoForm.PreviewClick(Sender: TObject);
begin Prepare; Tool.PrintImageView; end;
procedure TDemoForm.PDFClick(Sender: TObject);
var D: TSaveDialog;
begin
  D:=TSaveDialog.Create(Self);
  try
    D.Filter:='PDF|*.pdf'; D.DefaultExt:='pdf'; D.Options:=D.Options+[ofOverwritePrompt];
    if D.Execute then begin Prepare; Tool.ExportPDF(D.FileName); ShowMessage(string('保存しました：')+D.FileName); end;
  finally D.Free; end;
end;

begin
  Application.Initialize; Application.CreateForm(TDemoForm,DemoForm);
  if (ParamCount>0) and (ParamStr(1)='--selftest') then
  begin
    Report:=TStringList.Create;
    try
      try
        DemoForm.Prepare;
        DemoForm.Tool.ExportPDF(ExtractFilePath(ParamStr(0))+'demo-selftest.pdf');
        Report.Add('Demo form constructed; portable API and PDF export passed. No print job submitted.');
      except on E: Exception do begin Report.Add(E.Message); ExitCode:=1; end; end;
      Report.SaveToFile(ExtractFilePath(ParamStr(0))+'demo-selftest.log');
    finally Report.Free; DemoForm.Free; end;
  end
  else Application.Run;
end.
