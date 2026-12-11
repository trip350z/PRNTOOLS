# PRNTOOL 使用方法・印刷コマンド解説（Delphi 7／Linux LCL）

対象：第1～11章はDelphi 7版、第12章はLinux向けLazarus/LCL版です。作成日：2026年10月23日。Linux版追記：2026年12月11日。

Linuxで使用する場合は、まず[第12章 Linux版の導入と使用方法](#sec-12)を参照してください。第1～11章に記載したWindows専用パッケージ・パス・文字コード・PDFの制約は、Linux版にそのまま適用しません。

このライブラリは、文字や図形の命令をテキストファイルに保存し、あとからプレビューまたはWindowsプリンタへ出力します。Delphiのメソッド呼出と、ファイルへ直接書く命令の両方を説明します。記述は同梱ソースの実装に合わせています。

## 目次

- [1. 導入と処理の流れ](#sec-1)
- [2. 最初の帳票を作る](#sec-2)
- [3. プロパティ一覧](#sec-3)
- [4. プレビュー・印刷・PDF](#sec-4)
- [5. 座標・文字・色・線の共通ルール](#sec-5)
- [6. Delphiメソッドの使い方](#sec-6)
- [7. ファイル命令の完全な書式](#sec-7)
- [8. FOM・複数ページ・特殊設定](#sec-8)
- [9. サンプルの生成と使い方](#sec-9)
- [10. エラー対応と実装上の注意](#sec-10)
- [11. 確認済みの範囲とソースの対応](#sec-11)
- [12. Linux版の導入と使用方法](#sec-12)

<a id="sec-1"></a>
## 1. 導入と処理の流れ

### 1.1 IDEへの登録

`build-d7.cmd "E:\Program Files\Borland\Delphi7\Bin"` でビルド後、Delphi 7の「コンポーネント」→「パッケージのインストール」から `build\PRNToolsDesignD7.bpl` を追加します。依存するRuntime BPLをIDEが見つけられるようにしてください。詳細は [README.ja.md](README.ja.md) を参照してください。

ツールパレットのPRNToolsページからTPrintToolをフォームへ配置します。アプリの検索パスにこのソースフォルダーを追加します。RuntimeとDesignの役割は次のとおりです。

| パッケージ | 用途 |
| --- | --- |
| PRNToolsRuntimeD7 | 実行時の描画・印刷・関連フォーム |
| PRNToolsDesignD7 | IDEのツールパレット登録。アプリからdesignideを参照する必要はありません |

### 1.2 ファイルの役割

| 名前 | 内容・役割 |
| --- | --- |
| WorkFile | 可変データを書き込む命令ファイル。拡張子は任意で、例では.tmpを使用 |
| FormatFile | 固定の罫線・見出しなどを持つ命令ファイル。慣例として.fomを使用 |

通常は「FOMの固定部分を描く→WorkFileの可変部分を重ねる」の順です。FOMを使わず、WorkFileだけにすべての文字・図形を書いても構いません。どちらも同じ描画命令を使用します。

### 1.3 処理の順序

1. WorkFile、用紙、余白などを設定します。
2. BeginDocでWorkFileを新規作成します。既存ファイルは上書きされます。
3. Text、Line、Boxなどで命令を書きます。必要な位置でEjectpageを呼びます。
4. EndDocでファイルを閉じます。
5. PrintImageViewで確認するか、PrintStartで印刷します。

**TPrintTool.BeginDocはプリンタの印刷開始ではありません。** WorkFileへの書込み開始です。印刷処理はPrintStartの呼出時に行われます。

<a id="sec-2"></a>
## 2. 最初の帳票を作る

### 2.1 フォーム配置済みのPrintTool1を使う

次はフォームのボタンクリックイベント等へ記述する例です。usesにWindows、SysUtils、PT_PRNTOOLを追加します。サンプルの保存先は事前に作成してください。

```pascal
procedure TForm1.Button1Click(Sender: TObject);
begin
  ForceDirectories('C:\Temp\PRNTOOL');
  PrintTool1.WorkFile := 'C:\Temp\PRNTOOL\sample.tmp';
  PrintTool1.FormatFile := '';
  PrintTool1.PaperSize := DMPAPER_A4;
  PrintTool1.Orientation := 0;
  PrintTool1.LeftMargin := 0;
  PrintTool1.TopMargin := 0;
  PrintTool1.ViewTitle := '帳票プレビュー';

  PrintTool1.BeginDoc;
  try
    // 10mm, 10mmから文字を描画します。
    PrintTool1.Text(100, 100, '初めての帳票', 'ＭＳ 明朝', 16, 'B');
    PrintTool1.Line(100, 200, 1900, 200, 2);
    PrintTool1.Box(100, 250, 1900, 800, 2, 0, 'N', 'W+', 1);
    PrintTool1.Text(150, 300, '内容をここに記載します');
  finally
    PrintTool1.EndDoc;
  end;

  PrintTool1.PrintImageView;
end;
```

BeginDocが成功したあとにtryへ入る形にします。BeginDoc自体が失敗した場合にEndDocを呼ばないためです。途中の命令作成に失敗した場合もEndDocでファイルは閉じられますが、そのファイルは途中までしかできていないため、印刷しないでください。

### 2.2 コードからコンポーネントを生成する

```pascal
var
  Tool: TPrintTool;
begin
  Tool := TPrintTool.Create(nil);
  try
    Tool.WorkFile := 'C:\Temp\PRNTOOL\sample.tmp';
    Tool.BeginDoc;
    try
      Tool.Text(100, 100, 'Hello');
    finally
      Tool.EndDoc;
    end;
    Tool.PrintImageView;
  finally
    Tool.Free;
  end;
end;
```

引数なしの `TPrintTool.Create` もOwner=nilと同じ用途で使えます。フォームへ配置した場合はフォームが解放します。`Create(Self)`の場合もSelfが所有します。

生成したWorkFileは自動では削除されません。プレビュー・印刷が終了してから、必要に応じてアプリ側でDeleteFileしてください。

<a id="sec-3"></a>
## 3. プロパティ一覧

| プロパティ | 型・初期値 | 内容 |
| --- | --- | --- |
| WorkFile | string／pdbwork-{GUID}.tmp | 書込・読込対象。自動名はカレントフォルダー基準。保存先を明示する運用を推奨 |
| FormatFile | string／空 | 固定帳票ファイル。空ならFOMなし |
| PaperSize | Integer／0 | 0は現在のプリンタ設定を維持。例：DMPAPER_A4=9、A3=8、A5=11、USER=256 |
| Orientation | Integer／0 | 0=縦、1=横。ほかの値も実装上は縦扱い |
| LeftMargin | Integer／0 | 左への追加オフセット。単位0.1mm。正なら右へ移動 |
| TopMargin | Integer／0 | 上への追加オフセット。単位0.1mm。正なら下へ移動 |
| DefaultSource | Integer／DMBIN_AUTO | 給紙トレイ。プリンタが対応するWindows定数を使用 |
| PrinterIndex | Integer／-1 | -1=既定プリンタ、0以上=Printer.Printersのインデックス。代入時は設定を保存するだけ |
| ViewTitle | string／空 | プレビューのタイトル。空の場合はフォームの既定表示 |
| PrintMessage | string／「只今、印刷中」 | PrintStart時の進行画面に表示する文字列 |
| PrintFom | Boolean／True | 印刷時にFOMを重ねるか。FalseでもプレビューではFOMを表示する点に注意 |
| ShowPD | Boolean／True | 印刷前のプリンタ・ページ範囲の設定ダイアログを表示するか |
| PDFPrinterName | string／空 | PDF出力時の保存ファイル名を指定するためのプロパティ。PDFプリンタの選択名ではありません |
| PDFPrinteName | string | PDFPrinterNameと同じ値を扱う旧API名。コード互換用のpublicプロパティ |
| PageNo | Integer／1 | BeginDocで1に戻り、Ejectpageで増加。文字として自動印字されません |

PageNoとPDFPrinteName以外の上記設定はObject Inspectorに表示されます。自動生成されたWorkFileはDFMへ保存されず、明示的に変更した値は保存されます。PageNoを書き換えても、WorkFileの改ページ位置は変わりません。DirectWriteでEを書いてもPageNoは増加しません。

FOMにM命令がある場合、LeftMargin/TopMarginよりM命令の指定が優先されます。余白はプリンタの印字開始位置を補正するため、印刷できない紙端まで描画可能になるわけではありません。

<a id="sec-4"></a>
## 4. プレビュー・印刷・PDF

### 4.1 プレビュー

```pascal
PrintTool1.PrintImageView;                    // 位置・サイズは既定
PrintTool1.PrintImageView(100, 80, 1000, 700); // 左・上・幅・高さ
```

引数は `ivLeft=-1, ivTop=-1, ivWidth=0, ivHeight=0` が既定です。**プレビューの位置・サイズは画面のピクセル単位**で、帳票の0.1mmとは異なります。左・上は0以上の項目だけ、幅・高さは正の項目だけ適用します。モーダル画面なので、閉じるまで呼出元へ戻りません。

ページ移動、倍率変更、プリンタ設定、印刷ボタンを利用できます。プレビューにはプリンタの用紙情報が必要です。プレビューの印刷ボタンは通常印刷の経路を呼び、PDFモードを自動では選択しません。

### 4.2 印刷を実行する

```pascal
PrintTool1.ShowPD := True;
if not PrintTool1.PrintStart then
  ShowMessage('印刷がキャンセルされました');
```

| PrintStartの引数 | 既定 | 意味 |
| --- | --- | --- |
| pidx | -1 | -1ならコンポーネントのPrinterIndexを使用。0以上ならそのプリンタを今回だけ指定 |
| PDlg | 0 | 0なら進行画面をモーダル表示。0以外なら画面を表示せず直接実行 |
| PDF | 0 | 1ならMicrosoft Print to PDFを選択。0なら通常印刷 |

ShowPDとPDlgは別の設定です。ShowPDは印刷設定ダイアログ、PDlgは印刷進行画面を制御します。

```pascal
// 設定ダイアログ・進行画面とも表示せず印刷する例です。
PrintTool1.ShowPD := False;
PrintTool1.PrintStart(-1, 1, 0);
```

Trueはライブラリの印刷処理が完了したことを示し、紙が実際に排出されたことまでは保証しません。キャンセルはFalse、ファイル不正やプリンタエラー等は例外になります。無表示モードでも処理は同期実行です。

### 4.3 プリンタを選択する

```pascal
uses Printers;

var
  Index: Integer;
begin
  Index := Printer.Printers.IndexOf('使用するプリンタの表示名');
  if Index < 0 then
    raise Exception.Create('対象プリンタが見つかりません');
  PrintTool1.PrinterIndex := Index;
  PrintTool1.PrintStart;
end;
```

インデックスはプリンタの追加・削除で変わるため、固定値の永続保存より、使用時に表示名から検索する方法が適しています。PaperSizeとDefaultSourceもプリンタ・ドライバが対応する値を指定してください。

### 4.4 PDFへ出力する

```pascal
PrintTool1.PDFPrinterName := 'C:\Temp\PRNTOOL\report.pdf';
PrintTool1.ShowPD := False;
if not PrintTool1.PrintStart(-1, 0, 1) then
  ShowMessage('PDF出力がキャンセルされました');
```

OSにMicrosoft Print to PDFが必要です。存在しない場合は例外で中止し、別のプリンタへ代替出力しません。PDFモードで設定ダイアログを表示し、通常プリンタへ切り替えた場合も中止します。

保存名は出力ポート設定を通じてドライバへ渡しています。指定したファイルへ保存されるか、保存ダイアログが出るかは実環境で確認してください。この版でPDFファイル生成の実機確認はしていません。

<a id="sec-5"></a>
## 5. 座標・文字・色・線の共通ルール

### 5.1 座標と寸法

| 数値 | 長さ |
| --- | --- |
| 1 | 0.1mm |
| 10 | 1mm |
| 100 | 10mm |
| 1000 | 100mm |

Xは右向き、Yは下向きです。通常は紙の左上を基準に余白を加算します。プリンタの解像度への丸めにより、厳密に0.1mm刻みになるとは限りません。

`X2,Y2`を持つLine/Box/RoundBox/FillBox/Circle/Imageは、2点の座標を指定します。幅・高さを渡す形式ではありません。例えばBox(100,100,600,400)は、左10mm・上10mm、幅50mm・高さ30mmです。

Layout系のW/HとBarCodeのHeight/Widthは寸法です。LineTextのLは行番号、FontSizeはポイント、PrintImageViewの4引数はピクセルです。

### 5.2 文字列とフォント

Delphi 7版のPAS・命令ファイルはCP932/Shift-JISを使用します。FOMや作業ファイルをUTF-8/BOM付きで保存しないでください。日本語の編集・表示は日本語ANSI環境を前提に確認してください。

文字列項目にはセミコロン、CR、LFを含められません。API側で例外になります。引用符で囲んでもエスケープにはなりません。複数行はTextを複数回呼び出してください。

既定フォントは「ＭＳ 明朝」、サイズは12ポイントです。フォント名は実際にインストールされた名前を指定します。長い文字列の自動折返し・縮小・枠でのクリッピングは行いません。

| FontOption | 書式 |
| --- | --- |
| 空文字 | 通常 |
| B / I / U / S | 太字／斜体／下線／取消線 |
| BI / BU / BS / IU / IS | 表記した2種類の組合せ |
| BIU / BIS | 表記した3種類の組合せ |

上表の文字列をその順番で指定してください。例えばIB、UI、US、BIUS等は実装が認識する組合せに含まれません。

BkClearは既定'0'です。0では文字描画前に白い塗りブラシを設定します。0以外はそのブラシ更新を省略しますが、描画直前のブラシ状態を引き継ぐため、**'1'を指定すれば常に透明になるという保証はありません。** 下地と重ねる文字は実際の表示・出力で確認してください。

### 5.3 色：Delphi APIと生コマンドの違い

APIではColor_等に色の別名を渡します。保存された命令では0～15等の番号に変換されます。生コマンドの色項目へNやRを書くのではなく、番号を書いてください。

| APIの別名 | 命令の番号 | 実際の色 |
| --- | --- | --- |
| N | 0 | clBlack・黒 |
| R | 1 | clMaroon・暗赤 |
| G | 2 | clGreen・緑 |
| GR / RG | 3 | clOlive・オリーブ |
| B | 4 | clNavy・濃紺 |
| BR / RB | 5 | clPurple・紫 |
| BG / GB | 6 | clTeal・青緑 |
| N+ / N* | 7 | clGray・灰 |
| W | 8 | clSilver・銀 |
| R+ / R* | 9 | clRed・赤 |
| G+ / G* | 10 | clLime・明るい緑 |
| B+ / B* | 11 | clBlue・青 |
| BR+ / RB+ / BR* / RB* | 12 | clFuchsia・赤紫 |
| BG+ / GB+ / BG* / GB* | 13 | clAqua・水色 |
| W+ / W* | 14 | clWhite・白 |
| GR+ / RG+ / GR* / RG* | 15 | clYellow・黄 |

APIへ'9'のような番号文字列を渡すこともできます。空や不明な別名は黒になります。任意のRGB値をDelphiのTColor値のまま渡す形式ではありません。色解析に独自の数値処理もありますが、通常はこの表の0～15を使用してください。

16～35はWindowsシステム色です。画面設定に依存するため、帳票の固定色には通常使いません。

| 番号 | TColor | 番号 | TColor |
| --- | --- | --- | --- |
| 16 | clBackground | 26 | clInactiveBorder |
| 17 | clActiveCaption | 27 | clAppWorkSpace |
| 18 | clInactiveCaption | 28 | clHighlight |
| 19 | clMenu | 29 | clHighlightText |
| 20 | clWindow | 30 | clBtnFace |
| 21 | clWindowFrame | 31 | clBtnShadow |
| 22 | clMenuText | 32 | clGrayText |
| 23 | clWindowText | 33 | clBtnText |
| 24 | clCaptionText | 34 | clInactiveCaptionText |
| 25 | clActiveBorder | 35 | clBtnHighlight |

### 5.4 線種・塗りつぶし

PenWidthは0.1mm単位です。0はピクセル単位の細線として扱われます。実際の線幅・破線の表現はプリンタやGDIの制約を受けます。

| PenStyle | 値 | BrushStyle | 値 |
| --- | --- | --- | --- |
| psSolid・実線 | 0 | bsSolid・塗りつぶし | 0 |
| psDash・破線 | 1 | bsClear・塗りなし | 1 |
| psDot・点線 | 2 | bsHorizontal・横線ハッチ | 2 |
| psDashDot | 3 | bsVertical・縦線ハッチ | 3 |
| psDashDotDot | 4 | bsFDiagonal・斜線 | 4 |
| psClear・線なし | 5 | bsBDiagonal・逆斜線 | 5 |
| psInsideFrame | 6 | bsCross・格子 | 6 |
| — | — | bsDiagCross・斜め格子 | 7 |

Box等の既定値はBrushColor='W+'、BrushStyle=0なので、内側を白く塗ります。線だけの枠にするならBrushStyle=1を明示します。範囲外の列挙値は検証されないため、表の範囲内だけを使用してください。

<a id="sec-6"></a>
## 6. Delphiメソッドの使い方

以下の命令作成メソッドはBeginDocとEndDocの間で呼びます。座標・寸法は特記のない限り0.1mmです。コード例のToolは作成済みTPrintToolを表します。

### 6.1 Text：指定座標に文字を書く／T命令

```pascal
Text(X, Y, Dat, FontName_='ＭＳ 明朝', FontSize_=12,
     FontOption_='', Color_='N', BkClear_='0', Rotate_=0)
```

X/Yは文字の描画開始位置、Datは文字列です。Rotateは0.1度単位で、900=90度、1800=180度、2700=270度です。BarCodeと異なり、1を指定しても90度にはなりません。

```pascal
Tool.Text(100, 100, '見出し', 'ＭＳ ゴシック', 18, 'B', 'B+');
Tool.Text(1800, 500, '回転文字', 'ＭＳ 明朝', 12, '', 'N', '0', 900);
```

### 6.2 Layout：横方向に揃える／X命令

```pascal
Layout(X, Y, W, Dat, Layout_='C', FontName_='ＭＳ 明朝',
       FontSize_=12, FontOption_='', Color_='N', BkClear_='0')
```

X/Yを左上、Wを配置幅とし、Layout_にL=左、C=中央、R=右を指定します。配置用の枠線は描きません。

```pascal
Tool.Layout(100, 300, 1800, '中央見出し', 'C');
Tool.Layout(1200, 500, 700, '123,456円', 'R');
```

文字がWより広くても縮小・折返しせず、左右にはみ出します。

### 6.3 LayoutHV：横書きで縦横の配置を指定／V命令

```pascal
LayoutHV(X, Y, W, H, Dat, LayoutW_='C', LayoutH_='C',
         FontName_='ＭＳ 明朝', FontSize_=12, FontOption_='',
         Color_='N', BkClear_='0', Space_=0)
```

W/Hは配置領域の幅・高さです。LayoutW_はL/C/R、LayoutH_はT=上、C=中央、B=下です。横書きで1行を配置します。Space_はファイルへ保存されますが、この横書きの配置計算では使用しません。

```pascal
Tool.LayoutHV(100, 600, 1800, 200, '領域の中央', 'C', 'C');
```

### 6.4 LayoutV：文字を縦に並べる／VH命令

引数と既定値はLayoutHVと同じです。CP932の文字境界を単位に、文字を上から下へ1列に並べます。Space_は文字間の追加距離です。

```pascal
Tool.LayoutV(100, 900, 200, 1000, '縦書き見出し', 'C', 'T',
             'ＭＳ 明朝', 14, '', 'N', '0', 10);
```

これは文字の積み重ねで、和文組版の禁則処理、括弧・句読点の向き補正、自動で次の列へ送る処理はありません。回転文字のTextとも異なります。

### 6.5 LineText：行番号で文字を書く／A命令

```pascal
LineText(L, X, W, Dat, LFSize_=6, Layout_='L',
         FontName_='ＭＳ 明朝', FontSize_=12, FontOption_='',
         Color_='N', BkClear_='0')
```

Lは行番号で0が最上段です。LFSize_は1インチ当たりの行数で、6または8を指定します。それ以外は6扱いです。6なら約4.23mm、8なら約3.175mmごとに行を進めます。X/Wは通常の0.1mm、Layout_はL/C/Rです。

```pascal
Tool.LineText(3, 100, 1800, '6行/インチの第3行', 6, 'L');
```

### 6.6 Line：線分／L命令

```pascal
Line(X, Y, X2, Y2, PenWidth_=0, PenStyle_=0, Color_='N')
Tool.Line(100, 200, 1900, 200, 2, 0, 'N');
```

始点と終点を指定します。例の線幅2は0.2mmです。

### 6.7 Box：長方形／B命令

```pascal
Box(X, Y, X2, Y2, PenWidth_=0, PenStyle_=0, Color_='N',
    BrushColor_='W+', BrushStyle_=0)
Tool.Box(100, 400, 1900, 800, 2, 0, 'N', 'W+', 1);
```

最後の1が塗りなしです。最後を0にすると白で内側を塗り、先に描いた下地を覆います。

### 6.8 RoundBox：角丸長方形／R命令

```pascal
RoundBox(X, Y, X2, Y2, RX, RY, PenWidth_=0, PenStyle_=0,
         Color_='N', BrushColor_='W+', BrushStyle_=0)
Tool.RoundBox(100, 900, 1000, 1300, 80, 80, 2, 0, 'N', 'W+', 1);
```

RX/RYは角の曲線を作る楕円の幅・高さです。**半径そのものではありません。** 例ではそれぞれ8mmです。旧版でRX/RYが欠落して生成されたR命令は再生成してください。

### 6.9 FillBox：長方形を塗る／F命令

```pascal
FillBox(X, Y, X2, Y2, Color_='N')
Tool.FillBox(100, 1400, 1000, 1500, 'W');
```

輪郭線を描かず、現在のブラシ形式で領域を塗ります。色は設定しますが、実装はBrush.StyleをbsSolidへ戻しません。直前にBrushStyle=1の図形を描くと塗られないことがあるため、必ず単色で塗る用途では次のBox指定が確実です。

```pascal
Tool.Box(100, 1400, 1000, 1500, 0, 5, 'N', 'W', 0);
```

### 6.10 Circle：円・楕円／C命令

```pascal
Circle(X, Y, X2, Y2, PenWidth_=0, PenStyle_=0, Color_='N',
       BrushColor_='W+', BrushStyle_=0)
Tool.Circle(1100, 900, 1500, 1300, 2, 0, 'B+', 'W+', 1);
```

2点で囲む領域に内接する楕円を描きます。領域を正方形にすると円になります。

### 6.11 Image：BMP／PNG画像／I命令

```pascal
Image(X, Y, X2, Y2, FileName_)
Tool.Image(100, 1600, 700, 2000, 'C:\Temp\PRNTOOL\logo.bmp');
```

BMPまたはPNGを指定します。命令書式と引数は従来どおりです。領域へ引き伸ばすため、縦横比は自動維持しません。

```pascal
Tool.Image(100, 1600, 700, 2000, 'logo.png');
```

```text
I100;1600;700;2000;logo.png;
```

Lazarus/LCL版はPNGの透明部分を背面へ合成し、プレビュー・PDF・印刷と共通の描画処理を使います。FOM内の相対パスはFOMのフォルダー基準です。エディターの画像選択もBMPとPNGに対応します。

Delphi 7版はWindows標準GDI+でPNGを読み込み、透明部分を白背景に変換してTBitmapの印刷経路へ渡します。ファイル名は実行時のカレントフォルダー基準のため、絶対パスを推奨します。追加ユニットはPT_PngImage.pasです。

確認範囲：LCL版はWindows 32/64bit・LinuxでPNG読み込み、透明合成、PDF出力を検証済みです。実プリンタでの紙出力は未確認です。Delphi 7版はPNG単体読み込みテストに成功しましたが、現在の既存印刷・FAX関連コードに別のコンパイルエラーがあり、パッケージ全体の再ビルドは未完了です。

### 6.12 BarCode：バーコード／Z命令

```pascal
BarCode(X, Y, Height, Width, Code_, Kind_='ITF', Rotate_=0)
Tool.BarCode(100, 2100, 150, 700, '12345678', 'ITF', 0);
```

引数の順番は**高さ→幅**です。Height=150なら15mm、Width=700なら70mmです。文字による数字の併記はありません。必要ならTextで別途描いてください。

| Kind_ | データ | この実装の処理 |
| --- | --- | --- |
| ITF | 数字のみ | 奇数桁なら末尾へ0を追加して偶数化。チェックデジットの計算はしません |
| CODE39 | 0～9、A～Z、`- . 空白 $ / + %` | 小文字を大文字化し、前後に*がなければ追加します。データ中の*は避けてください |
| NW7 | 0～9、`- $ : / . + A B C D` | 大文字化。開始・終了符号A～Dは自動追加されないため、例：A123456Aのように指定 |

**ITFの奇数桁は別の値へ変わるため、業務コードには偶数桁を明示してください。** 空データは描画されません。未対応文字は描画時に例外になります。未対応のKindは何も描画しないので、上表の3種類を使用します。

BarCodeのRotateは0/1/2/3、または0/900/1800/2700を受け付けます。Textの回転指定とは単位の扱いが異なります。ただし回転時の矩形の向きには実装上の制約があるため、通常は0を使い、回転を使う場合は実印字と読取り確認が必要です。

狭すぎる幅ではバーが0ピクセルになったり、整数丸めで全体幅が変わったりします。バーの周囲へ余白を確保し、実際の読み取り機器で確認してください。幅の換算に縦方向DPIを使用しているため、縦横DPIが異なるプリンタでも寸法確認が必要です。

### 6.13 Ejectpage・DirectWrite

```pascal
Tool.Ejectpage;                  // E命令を保存し、PageNoを1増やす
Tool.DirectWrite('M0;0;');       // 生の命令を1行保存
```

Ejectpageは「現在ページを終了して次へ進む」区切りです。次ページに描画がない場合、末尾Eだけで余分なページは増えません。

DirectWriteは命令文字列を変換せず保存します。APIが通常行う文字列項目の検証や色変換を通りません。通常の描画は各メソッドを使い、P/M/Dなど専用メソッドのない設定にDirectWriteを使用します。

<a id="sec-7"></a>
## 7. ファイル命令の完全な書式

### 7.1 記述ルール

- 1行に1命令を書きます。先頭は命令文字、その直後が第1項目です。**T;100;...ではなくT100;...です。**
- 項目の区切りはセミコロンです。通常は最後もセミコロンで終えます。Eだけは単独の1文字でも使えます。
- 空項目は連続したセミコロンで表します。途中の項目を省略して後ろの値を詰めないでください。
- 行頭へ空白を置かず、大文字の命令を使用します。コメントは先頭を*にします。
- 空行・未知の命令は描画上は無視されます。入力全体を厳密に検証するパーサーではありません。
- 色番号は生の数字、文字列項目に引用符は不要です。空の文字列項目に`''`とは書きません。
- X2/Y2は終点座標、W/Hは寸法です。AngleはTextでは0.1度単位です。

下表の角括弧や山括弧は説明用の記号です。実ファイルに記述しません。誤解を避けるため、例は末尾まで項目を記載しています。

### 7.2 描画命令

| 命令 | 項目の順番 |
| --- | --- |
| T | `TX;Y;文字;フォント;ポイント;書式;色;背景;角度;` |
| X | `XX;Y;幅;文字;横配置;フォント;ポイント;書式;色;背景;` |
| V | `VX;Y;幅;高さ;文字;横配置;縦配置;フォント;ポイント;書式;色;背景;文字間隔;` |
| VH | `VHX;Y;幅;高さ;文字;横配置;縦配置;フォント;ポイント;書式;色;背景;文字間隔;` |
| A | `A行番号;X;幅;文字;行密度;横配置;フォント;ポイント;書式;色;背景;` |
| L | `LX;Y;X2;Y2;線幅;線種;色;` |
| B | `BX;Y;X2;Y2;線幅;線種;線色;塗り色;塗り形式;` |
| R | `RX;Y;X2;Y2;角丸幅;角丸高さ;線幅;線種;線色;塗り色;塗り形式;` |
| F | `FX;Y;X2;Y2;色;` |
| C | `CX;Y;X2;Y2;線幅;線種;線色;塗り色;塗り形式;` |
| I | `IX;Y;X2;Y2;BMPまたはPNGファイル名;` |
| Z | `Z種類;X;Y;高さ;幅;データ;回転;` |
| E | `E` |

XやR等は命令名と項目名が隣接するため、例えば表のRXは「文字RのあとにX座標の数字」という意味です。Zは座標ではなく種類が先頭項目です。VHはVにHが続く2文字の命令です。

### 7.3 そのまま書ける例

```text
* Text / horizontal layout / two-axis layout / vertical text / line-based text
T100;100;帳票見出し;ＭＳ 明朝;16;B;0;0;0;
X100;250;1800;中央配置;C;ＭＳ 明朝;12;;0;0;
V100;400;1800;150;領域中央;C;C;ＭＳ 明朝;12;;0;0;0;
VH100;650;150;700;縦書き;C;T;ＭＳ 明朝;12;;0;0;10;
A3;300;1000;行位置指定;6;L;ＭＳ 明朝;12;;0;0;
* Line / outline / rounded outline / solid fill / ellipse
L100;1500;1900;1500;2;0;0;
B100;1550;900;1800;2;0;0;14;1;
R1000;1550;1900;1800;80;80;2;0;0;14;0;
F100;1850;900;1950;8;
C1000;1850;1400;2250;2;0;11;14;1;
* Image requires an existing BMP or PNG at the specified path
I100;2000;700;2400;C:\Temp\PRNTOOL\logo.bmp;
ZITF;1000;2350;150;800;12345678;0;
E
```

これは書式を説明する命令集です。画像パスや配置は利用環境に合わせて変更してください。FillBoxのブラシ状態の注意も適用されます。実行可能な生成サンプルは9章を参照してください。

### 7.4 省略時の扱い

座標等の数値が読めないと、多くの箇所では0として処理されます。文字のフォント空欄はＭＳ 明朝、ポイント0は12として処理されます。文字データが空なら描画を省略します。横配置を空にすると左、縦配置を空にすると上が基本ですが、LineTextを含めL/C/RやT/C/Bを明示する方法を推奨します。

生コマンドのBは塗り色省略時14ですが、R/Cは省略時0です。APIのRoundBox/Circleの既定の白と同じだとは限りません。全項目を記述してください。

<a id="sec-8"></a>
## 8. FOM・複数ページ・特殊設定

### 8.1 固定部分と可変部分を分ける

FOMへ固定の見出し・罫線を書き、WorkFileへ取引先・日付・明細などを書きます。

```text
* invoice.fom
M0;0;
X100;100;1800;納品書;C;ＭＳ 明朝;20;B;0;0;
B100;500;1900;2500;2;0;0;14;1;
L100;700;1900;700;2;0;0;
T150;550;品名;ＭＳ 明朝;12;B;0;0;0;
```

```pascal
Tool.FormatFile := 'C:\Temp\PRNTOOL\invoice.fom';
Tool.PrintFom := True;
Tool.BeginDoc;
try
  Tool.Text(150, 800, '商品A');
  Tool.Ejectpage;
  Tool.Text(150, 800, '商品B');
finally
  Tool.EndDoc;
end;
Tool.PrintImageView;
```

FOMにもEを置けば複数ページの固定帳票になります。FOMが1ページ、データが3ページなら同じFOMを3回使用します。FOMが2ページ、データが3ページなら固定帳票を一巡させるため4ページになり、最後はFOMのみのページになります。必要なページ数をFOM側も含めて確認してください。

PrintFom=Falseで実際に印刷する場合はデータのページ数を使用し、FOMの描画を省きます。ただしFOM内のP/M/D設定は読み込みます。一方、プレビューにはFOMを表示し、FOMを含めたページ構成で表示します。

### 8.2 P：ユーザー用紙サイズ

```text
P2100;2970;
```

幅210mm、高さ297mmです。順番は幅→高さ、単位は0.1mmです。FOMの先頭付近へ書き、コンポーネント側でPaperSize:=DMPAPER_USERを設定します。P命令だけでプリンタの用紙種別がユーザー用紙へ切り替わるわけではありません。寸法は1～32767の範囲とし、ドライバがそのサイズを受け付けるか確認してください。

P/M/DはFOMを事前走査して読む設定命令です。WorkFileへ書いてもページ設定としては適用されません。先頭から最初に見つかった各命令を使用します。ページごとに用紙寸法を切り替える仕組みではありません。

### 8.3 M：FOMの余白

```text
M100;150;
```

**順番は上余白→左余白**です。例は上10mm・左15mmです。多くの描画メソッドのX→Yの順序と逆なので注意してください。MがあるとコンポーネントのTopMargin/LeftMarginより優先されます。

### 8.4 D：旧形式の位置補正

```text
D10;20;
```

DはX/Yの減算補正です。ただし現在の実装では**0.1mm換算前の値ではなく、換算後の描画座標へそのまま減算**します。プレビューでは論理ピクセルとして扱われ、倍率・解像度の影響を受けます。

さらにプレビューでは補正されても、PrintFom=Trueのプリンタ描画では補正されない等、分岐によって動作が異なります。W/Hにも減算する箇所があります。物理寸法の余白設定には使用せず、既存FOMとの互換用途として、必要な場合だけ個別検証してください。通常はMまたはTopMargin/LeftMarginを使用します。

<a id="sec-9"></a>
## 9. サンプルの生成と使い方

同梱の `examples\GenerateSamples.dpr` は、各メソッドの使用例からFOM・2ページの作業ファイル・BMPを生成します。生成だけなので、プリンタへの出力もプレビュー表示も行いません。

Delphi 7のBinをPATHへ追加したコマンドプロンプトで、このソースフォルダーから実行します。

```bat
dcc32 -Q -B -U. -Nbuild -Ebuild examples\GenerateSamples.dpr
build\GenerateSamples.exe examples\generated
```

| 生成物 | 内容 |
| --- | --- |
| demo.fom | 固定の見出し、罫線、図形、縦書き、画像、3種類のバーコード |
| demo.tmp | 2ページ分の可変データ |
| demo.bmp | Image命令用の簡単なBMP |

画像パスは生成時の絶対パスです。フォルダーを移した場合は、その場所でGenerateSamplesを再実行してください。

生成後、フォームに配置したPrintTool1等で次を実行すると確認できます。この操作はプレビューを表示するため、使用時にはプリンタ設定が必要です。

```pascal
PrintTool1.FormatFile := 'C:\配置先\examples\generated\demo.fom';
PrintTool1.WorkFile := 'C:\配置先\examples\generated\demo.tmp';
PrintTool1.PaperSize := DMPAPER_A4;
PrintTool1.PrintFom := True;
PrintTool1.PrintImageView;
```

パスは実際の生成先に読み替えてください。サンプル中の文字列・寸法を変更し、再生成することで命令の出力も比較できます。

<a id="sec-10"></a>
## 10. エラー対応と実装上の注意

### 10.1 例外を表示する

```pascal
try
  if not PrintTool1.PrintStart then
    ShowMessage('印刷をキャンセルしました');
except
  on E: Exception do
    ShowMessage('印刷エラー: ' + E.Message);
end;
```

| 症状 | 確認すること |
| --- | --- |
| BeginDocを要求する例外 | 描画メソッドをBeginDoc～EndDocの間で呼んでいるか |
| 既に文書が開いている例外 | BeginDocの二重呼出、EndDocの呼び忘れがないか |
| 書込中の印刷を拒否する例外 | EndDocを済ませているか |
| ファイルを開けない | ディレクトリの存在、書込権限、相対パスの基準、ほかの処理による使用中を確認 |
| 文字が出ない／ずれる | 文字コード、フォント、配置指定の大文字、文字列幅、余白を確認 |
| 白い四角が下地を隠す | Box等のBrushStyle=0は塗りつぶし。線だけなら1を指定 |
| FillBoxが塗られない | 直前のブラシ形式を確認。単色塗りのBox指定も利用可能 |
| PDFが作成されない | PrintStart第3引数=1、PDFプリンタの有無、保存名、ドライバの保存動作を確認 |
| 不要なページがある | FOMのページ数とデータのページ数、途中のE、空ページ区切りを確認 |
| バーコードが出ない／読めない | Kind、許可文字、偶数桁、幅、高さ、余白、回転0、実機読取りを確認 |

### 10.2 実装上の制限

印刷・プレビューはメインスレッドで1件ずつ実行します。複数のTPrintToolによる命令ファイル作成はできますが、同じWorkFileへ同時に書き込まないでください。印刷は描画エンジンとVCLのグローバルPrinterを使用します。

自動折返し、自動縮小、表の明細行からの自動改ページ、ページ番号の自動印字、Unicode全文字対応、JPEG、直接PDF生成は提供していません。必要な行送り・改ページ・ページ番号文字列は呼出側で作成します。

命令解析では不足・不正な数値が0になったり、未知の命令が無視されたりします。外部から受け取ったFOMをそのまま安全に実行できることを保証するパーサーではありません。作成した命令を確認して使用してください。

文字背景、FillBoxのブラシ引継ぎ、D補正、回転バーコード、DPIが縦横で異なる場合の寸法は、本書で述べた実装上の注意が残っています。本書の作成に合わせてライブラリ本体の動作は変更していません。

<a id="sec-11"></a>
## 11. 確認済みの範囲とソースの対応

Delphi 7でRuntime/Designパッケージと回帰確認プログラムをビルドし、回帰確認とランタイムBPL読み込みは成功しています。今回はサンプル生成プログラムもDelphi 7でビルドし、命令ファイル・BMPの生成と命令種別の確認を行っています。

実プリンタ、PDF生成、画面表示したプレビュー、バーコードの読取りは未確認です。サンプルの生成成功は、すべてのプリンタでの印刷結果の保証を意味しません。

| ソース | 本書との対応 |
| --- | --- |
| PT_PRNTOOL.pas | 公開API、既定値、色別名、ファイル命令の生成 |
| PT_ImageOut.pas | 命令の解析、色番号、配置、バーコード、FOM設定の走査 |
| PT_PRINTOUT.PAS | 印刷、ページ範囲、PDF指定、キャンセル |
| PT_Imagedsp.pas | プレビュー、倍率、ページ移動、プレビューからの印刷 |
| PT_D7Compat.pas | Delphi 7のプリンタAPI、CP932の文字境界 |
| PT_PrintToolReg.pas | IDEのツールパレット登録 |

本書のMarkdown版は編集用、HTML版はブラウザーでの閲覧・印刷用です。HTML版は外部ライブラリやインターネット接続なしで開けます。


<a id="sec-12"></a>
## 12. Linux版の導入と使用方法

### 12.1 使用するソースと確認環境

Linuxでは、このフォルダーのDelphi 7用VCL版ではなく、リポジトリ内の`source-lcl`を使用します。クラス名は共通の`TPrintTool`です。

| フォルダー／パッケージ | 用途 |
| --- | --- |
| source-lcl/prntoolruntime.lpk | LCL版の実行用パッケージ。描画・プレビュー・印刷・PDF出力 |
| source-lcl/prntooldesign.lpk | Lazarus IDEのPRNToolsパレットへTPrintToolを登録 |
| fom-designer-lcl | FOMを画面とソースの両方で編集するLazarus版エディター |

Ubuntu 26.04 x86_64（WSL2/WSLg）、Lazarus 4.4、FPC 3.2.2、GTK2で確認しています。エディターのビルド・編集・保存・日本語描画に加え、IDEの再構築、パレット表示、フォームへの配置、Object Inspectorでのプロパティ表示、保存したアプリのビルド・起動まで成功しています。実プリンタでの紙出力は未確認です。ほかのディストリビューション、ARM64、Qt widgetsetでの同等動作を確認したものではありません。

### 12.2 Ubuntu / Debianへの導入

```sh
sudo apt update
sudo apt install lazarus fpc libgtk2.0-dev pkg-config fonts-noto-cjk xvfb xauth
git clone https://github.com/trip350z/PRNTOOLS.git
cd PRNTOOLS
```

GTK2の開発ファイルが不足すると、リンク時に`cannot find -lgtk-x11-2.0`等のエラーが出ます。日本語表示にはNoto CJK等の日本語フォントをインストールしてください。Xvfbとxauthは画面を表示せず自動検証を行う場合に使います。

### 12.3 LazarusのIDEに登録する

1. Lazarusの「Package → Open Package File」で`source-lcl/prntoolruntime.lpk`を開き、Compileします。
2. 同様に`source-lcl/prntooldesign.lpk`を開きます。
3. 「Use → Install」を選び、Lazarusの再構築と再起動を行います。
4. パレットの「PRNTools」タブからプリンターアイコンの`TPrintTool`を選び、フォームをクリックします。
5. 配置された`PrintTool1`を選ぶと、Object Inspectorで`FormatFile`、`WorkFile`、`InputEncoding`、`OutputEncoding`等を編集できます。

TPrintToolは非ビジュアルコンポーネントです。フォームの設計時にはアイコンが表示されますが、アプリ実行時には表示されません。Delphi用のBPL/DCPはLinuxへインストールしません。

普段のIDE設定から分離する場合は、次のように専用設定で登録できます。パッケージのパスは実際の配置先へ置き換えます。

```sh
lazbuild --pcp="$HOME/.lazarus-prntools" --ws=gtk2 --add-package-link /path/to/PRNTOOLS/source-lcl/prntoolruntime.lpk
lazbuild --pcp="$HOME/.lazarus-prntools" --ws=gtk2 --add-package /path/to/PRNTOOLS/source-lcl/prntooldesign.lpk
lazbuild --pcp="$HOME/.lazarus-prntools" --ws=gtk2 --build-ide=
"$HOME/.lazarus-prntools/bin/lazarus" --pcp="$HOME/.lazarus-prntools"
```

上記の再構築後のIDE出力先は今回のUbuntu環境で確認したものです。環境により配置が異なる場合はビルドログの出力先を確認してください。

### 12.4 最初の帳票を作る

フォームへPrintTool1を配置し、ボタンクリックイベント等へ以下を記述します。usesには`SysUtils`と`PT_PrnTool`を含めます。LazarusのソースとAPI文字列はUTF-8を使用します。

```pascal
procedure TForm1.Button1Click(Sender: TObject);
begin
  PrintTool1.BeginDoc;
  try
    PrintTool1.Text(100,100,'Linuxの帳票サンプル','default',18,'B');
    PrintTool1.Text(100,250,'位置と寸法は0.1mm単位です。');
    PrintTool1.Box(100,400,1900,1000,2,0,'B+','W+',1);
    PrintTool1.LayoutHV(100,400,1800,600,'日本語の帳票','C','C','default',16);
    PrintTool1.BarCode(100,1200,150,900,'12345678','ITF');
  finally
    PrintTool1.EndDoc;
  end;
  PrintTool1.PrintImageView;
end;
```

WorkFileを指定しない場合はコンポーネントが一時ファイルを管理します。自分で指定する場合は、書き込み可能なLinuxのパスを使います。既存の固定帳票を重ねる場合は`FormatFile`へFOMのパスを指定します。印刷・プレビューはメインスレッドで実行してください。

### 12.5 プレビュー・PDF・紙への印刷

`PrintImageView`でプレビューを開きます。PDFはLCL版の`ExportPDF`から直接出力できます。たとえば、帳票作成後に次を呼びます。

```pascal
PrintTool1.ExportPDF(IncludeTrailingPathDelimiter(GetUserDir) + 'sample.pdf');
```

LCL版のPDF出力はOSのPDFプリンタを必要としません。ページを画像化して格納する方式のため、PDF内の文字検索・テキスト選択はできません。Delphi 7版のWindows PDFプリンタ指定とは別の機能です。

紙へ印刷するにはLinux側でCUPSのプリンタを設定し、プレビューの印刷操作から選択します。プリンタがなければ紙への出力はできません。WSLからWindows側のプリンタが自動的に使えるとは限りません。用紙・給紙・余白はプリンタの対応範囲に依存します。実印刷は利用環境で確認してください。

### 12.6 Linux版FOMエディター

リポジトリのルートから次を実行します。

```sh
cd fom-designer-lcl
sh build.sh
./build/x86_64-linux/gtk2/FomDesignerLCL
```

ビルド先はCPU・OS・widgetset別です。ARM64ではフォルダー名が異なります。Ubuntu 26.04 x86_64用の配布tar.gzを使う場合は、展開後に`./FomDesignerLCL`で起動します。古いLinuxではglibc等の互換性に制約があるためソースからビルドしてください。

「ファイル → 新規」で帳票を作成し、上部の配置ボタンで文字・図形・画像・Barcodeを追加します。選択後、右側で値を編集し「属性を反映」で確定します。Fontは一覧から選べ、項目名・値にマウスを合わせると説明が表示されます。

図形・画像・文字枠・Barcodeはハンドルをドラッグして寸法を変更できます。L線は両端を動かして縦線・横線・斜め線に変更できます。グリッドは表示・非表示を選べ、線や文字の背面に描画します。グリッド自体はFOM・印刷・PDFには含めません。「コマンド編集」でFOMを直接編集し、「文書 → コードを反映」で画面へ反映します。

### 12.7 Windowsとのファイル交換

| 項目 | Linux / LCLでの扱い |
| --- | --- |
| FOM文字コード | UTF-8とCP932を自動判定して読み込み。標準保存はUTF-8 |
| Delphi 7へ渡すFOM | エディターの保存文字コードでCP932を選択。表現できない文字は保存エラー |
| 画像パス | FOMを基準とした相対パスを推奨。Windowsのドライブ付きパスを置き換える |
| 大文字・小文字 | ファイル名の大文字・小文字を一致させる |
| フォント | OSごとに利用可能なものを選択。代替フォントで字幅が変わる場合がある |
| FOM命令 | 座標・寸法の0.1mm単位と基本命令を継承。LCLの厳密な解釈はsource-lclのREADMEを参照 |

### 12.8 検証・トラブル対応

```sh
cd fom-designer-lcl
sh test-linux.sh
```

Xvfbがあれば仮想画面で検証します。モデル検証とGUI検証の結果、描画BMPはビルド出力先に保存します。紙の印刷は行いません。

| 症状 | 確認すること |
| --- | --- |
| GTKのリンクエラー | libgtk2.0-devが入っているか |
| cannot open display | GUIセッションで起動しているか。自動検証ではXvfbを使用 |
| 日本語が四角になる | 日本語フォントの導入とFont指定 |
| 画像が見つからない | パス、大文字・小文字、画像の同梱 |
| PRNToolsタブがない | RuntimeのコンパイルだけでなくDesignのInstallとIDE再構築を行ったか |
| 再起動してもタブがない | パッケージを組み込んだIDEと同じ設定フォルダーで起動しているか |
| プリンタが見つからない | Linux側のCUPS設定。プレビューやPDF出力とは別に確認 |

関連資料：[Linux版導入・IDE登録手順](../fom-designer-lcl/LINUX.ja.md)、[LCLライブラリの説明](../source-lcl/README.ja.md)、[FOMエディターの使用方法](../fom-designer-lcl/README.ja.md)。
