unit FomHeader;

{$mode delphi}{$H+}{$codepage utf8}

interface

uses SysUtils, Classes, PT_FomCore;

const HeaderMarker = '*  PRNTOOL FOM COMMAND REFERENCE';
procedure BuildFomHeader(const ProgramName: string; Lines: TStrings);

implementation

procedure BuildFomHeader(const ProgramName: string; Lines: TStrings);
var Template: TStringList; FileName, Value: string; I: Integer;
begin
  Template:=TStringList.Create;
  try
    FileName:=ExtractFilePath(ParamStr(0))+'FOM_HEADER.txt';
    if not FileExists(FileName) then
      FileName:=ExpandFileName(ExtractFilePath(ParamStr(0))+'../FOM_HEADER.txt');
    if FileExists(FileName) then Template.Text:=ReadFomFile(FileName,feAuto)
    else
    begin
      Template.Add('*******************************************************************************');
      Template.Add('*  PRNTOOL FOM COMMAND REFERENCE');
      Template.Add('*  PROGRAM:      {PROGRAM}');
      Template.Add('*');
      Template.Add('*  WRITTEN BY:');
      Template.Add('*');
      Template.Add('*  DATE:         {DATE}');
      Template.Add('*');
      Template.Add('*                ﾊﾟﾗﾒｰﾀ: Txxx;xxx;...; ←最後は区切り文字'';''で終る');
      Template.Add('*                        先頭が印刷ｵﾌﾞｼﾞｪｸﾄ種類。VHのみ2文字の命令。');
      Template.Add('*                        1行に1命令。文字項目中の'';''・改行は使用不可。');
      Template.Add('*                        位置・寸法は原則1/10mm。1cm="100"。');
      Template.Add('*                        ﾌｫﾝﾄｻｲｽﾞはpt。Aの第1項目は行番号。');
      Template.Add('*                        旧形式互換の目安は1行254文字以内。');
      Template.Add('*                        []は省略可能な項目。途中を省略する時は'';;''とする。');
      Template.Add('*                        この説明はすべて''*''で始まるため印刷されない。');
      Template.Add('*');
      Template.Add('*                <ﾃｷｽﾄ>        T<X位置>;<Y位置>;<印刷ﾃﾞｰﾀ>;');
      Template.Add('*                               [<ﾌｫﾝﾄ名>;][<ﾌｫﾝﾄｻｲｽﾞ>;][<ﾌｫﾝﾄｵﾌﾟｼｮﾝ>;]');
      Template.Add('*                               [<ｶﾗｰ>;][<背景ﾓｰﾄﾞ>;][<回転角度>;]');
      Template.Add('*');
      Template.Add('*                <ﾚｲｱｳﾄﾃｷｽﾄ>   X<X位置>;<Y位置>;<印字幅>;<印刷ﾃﾞｰﾀ>;');
      Template.Add('*                               [<横配置>;][<ﾌｫﾝﾄ名>;][<ﾌｫﾝﾄｻｲｽﾞ>;]');
      Template.Add('*                               [<ﾌｫﾝﾄｵﾌﾟｼｮﾝ>;][<ｶﾗｰ>;][<背景ﾓｰﾄﾞ>;]');
      Template.Add('*');
      Template.Add('*                <ﾚｲｱｳﾄﾃｷｽﾄHV> V<X位置>;<Y位置>;<印字幅>;<印字高さ>;');
      Template.Add('*                               <印刷ﾃﾞｰﾀ>;[<横配置>;][<縦配置>;]');
      Template.Add('*                               [<ﾌｫﾝﾄ名>;][<ﾌｫﾝﾄｻｲｽﾞ>;][<ﾌｫﾝﾄｵﾌﾟｼｮﾝ>;]');
      Template.Add('*                               [<ｶﾗｰ>;][<背景ﾓｰﾄﾞ>;][<文字間隔>;]');
      Template.Add('*');
      Template.Add('*                <縦書きﾃｷｽﾄ>   VH<X位置>;<Y位置>;<印字幅>;<印字高さ>;');
      Template.Add('*                               <印刷ﾃﾞｰﾀ>;[<横配置>;][<縦配置>;]');
      Template.Add('*                               [<ﾌｫﾝﾄ名>;][<ﾌｫﾝﾄｻｲｽﾞ>;][<ﾌｫﾝﾄｵﾌﾟｼｮﾝ>;]');
      Template.Add('*                               [<ｶﾗｰ>;][<背景ﾓｰﾄﾞ>;][<文字間隔>;]');
      Template.Add('*');
      Template.Add('*                <ﾗｲﾝﾃｷｽﾄ>     A<行番号>;<X位置>;<印字幅>;<印刷ﾃﾞｰﾀ>;');
      Template.Add('*                               [<行密度6/8>;][<横配置>;][<ﾌｫﾝﾄ名>;]');
      Template.Add('*                               [<ﾌｫﾝﾄｻｲｽﾞ>;][<ﾌｫﾝﾄｵﾌﾟｼｮﾝ>;]');
      Template.Add('*                               [<ｶﾗｰ>;][<背景ﾓｰﾄﾞ>;]');
      Template.Add('*');
      Template.Add('*                <ﾗｲﾝ>         L<X位置>;<Y位置>;<X2位置>;<Y2位置>;');
      Template.Add('*                               [<ﾍﾟﾝ幅>;][<ﾍﾟﾝｽﾀｲﾙ>;][<ﾍﾟﾝｶﾗｰ>;]');
      Template.Add('*');
      Template.Add('*                <ﾎﾞｯｸｽ>       B<X位置>;<Y位置>;<X2位置>;<Y2位置>;');
      Template.Add('*                               [<ﾍﾟﾝ幅>;][<ﾍﾟﾝｽﾀｲﾙ>;][<ﾍﾟﾝｶﾗｰ>;]');
      Template.Add('*                               [<ﾌﾞﾗｼｶﾗｰ>;][<ﾌﾞﾗｼｽﾀｲﾙ>;]');
      Template.Add('*');
      Template.Add('*                <角丸ﾎﾞｯｸｽ>   R<X位置>;<Y位置>;<X2位置>;<Y2位置>;');
      Template.Add('*                               <角丸幅>;<角丸高さ>;');
      Template.Add('*                               [<ﾍﾟﾝ幅>;][<ﾍﾟﾝｽﾀｲﾙ>;][<ﾍﾟﾝｶﾗｰ>;]');
      Template.Add('*                               [<ﾌﾞﾗｼｶﾗｰ>;][<ﾌﾞﾗｼｽﾀｲﾙ>;]');
      Template.Add('*');
      Template.Add('*                <塗潰ﾎﾞｯｸｽ>   F<X位置>;<Y位置>;<X2位置>;<Y2位置>;[<ｶﾗｰ>;]');
      Template.Add('*');
      Template.Add('*                <ｻｰｸﾙ>        C<X位置>;<Y位置>;<X2位置>;<Y2位置>;');
      Template.Add('*                               [<ﾍﾟﾝ幅>;][<ﾍﾟﾝｽﾀｲﾙ>;][<ﾍﾟﾝｶﾗｰ>;]');
      Template.Add('*                               [<ﾌﾞﾗｼｶﾗｰ>;][<ﾌﾞﾗｼｽﾀｲﾙ>;]');
      Template.Add('*');
      Template.Add('*                <ｲﾒｰｼﾞ>       I<X位置>;<Y位置>;<X2位置>;<Y2位置>;<BMP/PNGﾌｧｲﾙ名>;');
      Template.Add('*');
      Template.Add('*                <ﾊﾞｰｺｰﾄﾞ>     Z<種類>;<X位置>;<Y位置>;<印字高さ>;<印字幅>;');
      Template.Add('*                               <ｺｰﾄﾞ>;[<回転方向>;]');
      Template.Add('*                               種類=ITF/CODE39/NW7。ITFは偶数桁の数字。');
      Template.Add('*                               NW7は開始・終了のA～Dを含める。');
      Template.Add('*');
      Template.Add('*                <改ﾍﾟｰｼﾞ>     E');
      Template.Add('*                <用紙寸法>     P<幅>;<高さ>;              ※FOM全体の設定');
      Template.Add('*                <余白>         M<上余白>;<左余白>;        ※上→左の順');
      Template.Add('*                <旧位置補正>   D<X補正>;<Y補正>;          ※旧形式互換用');
      Template.Add('*');
      Template.Add('*                横配置=L:左/C:中央/R:右、縦配置=T:上/C:中央/B:下');
      Template.Add('*                ﾌｫﾝﾄｵﾌﾟｼｮﾝ=空/B/I/U/S/BI/BU/BS/IU/IS/BIU/BIS');
      Template.Add('*                Tの回転は0.1度単位(900=90度)。Zは通常0を使う。');
      Template.Add('*                ｶﾗｰ番号=0黒/1暗赤/2緑/3ｵﾘｰﾌﾞ/4紺/5紫/6青緑/7灰');
      Template.Add('*                          8銀/9赤/10明緑/11青/12赤紫/13水/14白/15黄');
      Template.Add('*                ﾍﾟﾝｽﾀｲﾙ=0実線/1破線/2点線/3一点鎖/4二点鎖/5なし/6枠内');
      Template.Add('*                ﾌﾞﾗｼｽﾀｲﾙ=0塗潰/1透明/2横/3縦/4斜/5逆斜/6格子/7斜格子');
      Template.Add('*                背景ﾓｰﾄﾞ=0白ﾌﾞﾗｼ設定、0以外は既存状態を維持。');
      Template.Add('*                D補正・回転ﾊﾞｰｺｰﾄﾞ・背景の詳細は使用ｶﾞｲﾄﾞを参照。');
      Template.Add('*******************************************************************************');
    end;
    Lines.Clear;
    for I:=0 to Template.Count-1 do
    begin
      Value:=Template[I];
      if Copy(Value,1,1)<>'*' then Value:='* '+Value;
      Value:=StringReplace(Value,'{PROGRAM}',ProgramName,[rfReplaceAll]);
      Value:=StringReplace(Value,'{DATE}',FormatDateTime('yyyy-mm-dd',Date),[rfReplaceAll]);
      Lines.Add(Value);
    end;
    if Lines.IndexOf(HeaderMarker)<0 then Lines.Insert(0,HeaderMarker);
  finally Template.Free; end;
end;

end.
