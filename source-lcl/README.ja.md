# PRNTOOL Lazarus / LCL版

Delphi 7版のTPrintToolを、LazarusのLCLへ移植した別ソースです。作成日：2026年11月2日。Delphi 7版・VCL版・FOMデザイナーのソースは変更していません。

Windows専用のGDI・DEVMODE・Winspool呼出を新しいライブラリから除去し、LCLのTCanvas／TPrinterへ置き換えました。プレビューのフォームもLCLで生成します。DFMのバイナリフォームは使用しません。

## 対応と検証状況

| 対象 | 使用する仕組み | 今回の確認 |
| --- | --- | --- |
| Windows / Win32 | LCL win32、Printer4Lazarus | Lazarus 4.0 + FPC 3.2.2でRuntime/Designパッケージ・デモ・テストのビルド成功。描画・PDF・文字コード・設定保存・デモフォーム生成を実行確認 |
| Windows / Win64 | LCL win32 | 共通ソース。64bitでのビルドは未確認 |
| Linux | LCL GTK2とCUPSを基本に想定 | Ubuntu 26.04 x86_64（WSL2）、Lazarus 4.4 / FPC 3.2.2 / GTK2でエディターとともにビルド・描画を確認。実印刷は未確認 |
| macOS | LCL Cocoaを基本に想定 | 共通ソースとビルドスクリプトを用意。Intel/Apple Siliconの実機でのコンパイル・実行は未確認 |

Linuxエディターの導入方法は[Linux版の手順](../fom-designer-lcl/LINUX.ja.md)を参照してください。macOSは未検証です。実印刷は各OSで確認してください。 Windowsでも実プリンタの印刷、ネイティブ印刷ダイアログの操作、IDEパレットへの実際のインストールは未確認です。

## 同梱物

- `prntoolruntime.lpk`：実行用パッケージ。
- `prntooldesign.lpk`：TPrintToolをPRNToolsページへ登録するデザイン用パッケージ。
- `pt_prntool.pas`：公開コンポーネント。従来と同じunit名・クラス名です。
- `pt_fomcore.pas`：FOM解析、UTF-8／CP932変換、入力検証、ページ構成。
- `pt_fomrender.pas`：LCL共通描画、UTF-8縦書き、3種類のバーコード。
- `pt_fomjob.pas`：FOMと可変データの重ね合わせ。
- `pt_fompreview.pas`：プリンタ不要のLCLプレビュー。
- `pt_fomprint.pas`：LCLネイティブ印刷。
- `pt_fompdf.pas`：OSのPDFプリンタを使わないPDF出力。
- `prntool.lrs`・`icons/TPRINTTOOL.png`：Lazarus用のコンポーネントアイコン。
- `examples/prntool_demo.lpi`：プレビュー・PDF保存のデモ。
- `examples/sample.fom`・`sample.bmp`：旧CP932形式の固定帳票と相対パスの画像。
- `tests`：コア処理と描画・PDF・コンポーネントの確認プログラム。

## 必要な環境

LazarusとFree Pascalを対象OS用に導入してください。この配布物にコンパイラやLazarus本体は含めていません。今回の実ビルドはLazarus 4.0 / FPC 3.2.2です。

LCL、LazUtils、Printer4Lazarusパッケージが必要です。Printer4LazarusはLazarusに付属する印刷実装で、OSごとのバックエンドを選びます。パッケージを読み込んだだけではプリンタ選択・用紙変更・印刷を行いません。

日本語を表示するには各OSで利用可能な日本語フォントが必要です。元の「ＭＳ 明朝」が存在しない環境では、FallbackFontとフォントの代替検索を使用します。フォント差により行幅・配置は変わります。

## Lazarus IDEへの登録

1. Lazarusで `prntoolruntime.lpk` を開いてコンパイルします。
2. 続いて `prntooldesign.lpk` を開いてコンパイルし、インストールします。IDEの再構築・再起動はLazarusの案内に従ってください。
3. PRNToolsページからTPrintToolをフォームへ配置します。
4. アプリの必要パッケージにPRNToolRuntimeを追加します。

Runtime側はIDEIntfやdesignideを必要としません。Design側だけがコンポーネントの登録処理とアイコンを持ちます。Lazarus用アイコンはLRSに含めているため、DelphiのDCRを使用しません。

## Windowsでのビルド

通常のLazarusインストールを使う場合：

```bat
build.cmd "C:\lazarus"
```

コンパイラを明示する場合は第2引数へfpc.exeのフルパスを渡します。

```bat
build.cmd "C:\lazarus" "C:\lazarus\fpc\3.2.2\bin\x86_64-win64\fpc.exe"
```

コンパイル結果は `build/<CPU>-<OS>/win32` に生成します。64bit LazarusでもLCLのウィジェットセット名はwin32です。CPU/OSは使用するコンパイラに従います。

通常のIDE設定を変更しないよう、スクリプトはこのフォルダー内の `.lazarus-config` を使用します。IDEへ実際にインストールする操作とは別です。初回にコンパイラの場所が見つからない場合は、Lazarusでパッケージを開くか、lazbuildへ `--compiler=<fpcのパス>` を明示してください。

## Linuxでのビルド

対象ディストリビューションの方法でLazarus・FPC・GTK2用LCL・CUPS関連ライブラリを導入し、lazbuildとfpcをPATHへ追加します。

```sh
LCL_WIDGETSET=gtk2 sh ./build.sh
```

表示サーバーのないCI環境では、GTK2の描画テストに仮想Xサーバーが必要です。Xvfbを導入した環境なら、次のようにスクリプト全体を実行します。

```sh
xvfb-run -a sh ./build.sh
```

Qt等を利用する場合は対応するLCL・印刷バックエンドを導入してLCL_WIDGETSETを変更できますが、今回Qtでの確認はしていません。

## macOSでのビルド

CPUに合うLazarus／FPCと、Cocoa用LCL・Appleの開発用ツール／SDKを導入してください。Intel用とApple Silicon用の実行ファイルは同一ではありません。必要なCPU向けコンパイラで各々ビルドします。

```sh
LCL_WIDGETSET=cocoa sh ./build.sh
```

LAZBUILDとFPC環境変数で各コマンドのフルパスも指定できます。デモはmacOS用アプリバンドルを作る設定です。macOSで配布する際のコード署名・公証・Universal Binary化は含めていません。

非標準の場所へLazarusを展開している場合は、LAZARUS_DIRへlclフォルダーを含むLazarus本体のディレクトリを指定してください。

Windows側でスイッチだけを変更してLinux/macOS用バイナリを生成できるわけではありません。クロスコンパイラ・対象OSのライブラリ・SDKを別途用意するか、各OS上でネイティブビルドしてください。

## 使用例

```pascal
uses PT_PrnTool, PT_FomCore;

var Tool: TPrintTool;
begin
  Tool := TPrintTool.Create(nil);
  try
    Tool.PaperSize := DMPAPER_A4;
    Tool.OutputEncoding := feUTF8;
    Tool.BeginDoc;
    try
      Tool.Text(100, 100, '日本語の帳票', 'default', 18, 'B');
      Tool.Box(100, 300, 1900, 900, 2, 0, 'N', 'W+', 1);
      Tool.LayoutHV(100, 300, 1800, 600, '中央配置', 'C', 'C');
    finally
      Tool.EndDoc;
    end;
    Tool.PrintImageView; // プリンタ不要のプレビュー
    Tool.ExportPDF('/利用環境に合う保存先/report.pdf');
  finally
    Tool.Free;
  end;
end;
```

保存先は実際のOS・書込み可能なディレクトリへ変更してください。WorkFileを省略するとOSの一時フォルダーにGUID付きの名前を使います。自動削除は従来どおり行いません。

従来のText、LineText、Layout、LayoutHV、LayoutV、Line、Box、RoundBox、FillBox、Circle、Image、BarCode、DirectWrite、BeginDoc、EndDoc、Ejectpage、PrintStart、PrintImageViewを維持しています。引数なしCreateとCreate(AOwner)も使えます。

## 文字コードと既存FOM

APIへ渡す文字列と新規ファイルの既定はUTF-8です。既存のCP932/Shift-JISファイルはInputEncoding=feAutoで自動判定して読み込みます。ASCIIだけのファイルはUTF-8として扱っても同じ内容です。CP932とUTF-8の両方として成立する特殊なバイト列は、InputEncoding=feCP932またはfeUTF8で明示してください。

```pascal
Tool.InputEncoding := feCP932;  // 旧FOMの形式を明示
Tool.OutputEncoding := feCP932; // Delphi 7側でも使うファイルを作る場合
```

CP932で表現できない文字を出力すると例外にします。絵文字等を「?」へ黙って置換しません。UTF-16は未対応です。文字列のセミコロン・改行の禁止は維持しています。

InputEncodingの明示指定はFormatFileとWorkFileの両方に適用します。旧CP932のFOMと新UTF-8の可変データを混在させる場合は、feAutoでファイルごとに判定してください。

相対画像パスは、FOMまたはWorkFileのあるフォルダーを基準に解決します。Windowsの絶対画像パスはLinux/macOS上で使用できないため、相対パスに直すか、ImageDirectoryへ画像をまとめたディレクトリを指定してください。ImageDirectory指定時は命令内のファイル名部分をそのディレクトリから探します。

## 追加したプロパティとメソッド

| 項目 | 内容 |
| --- | --- |
| InputEncoding | feAuto/feUTF8/feCP932。既定feAuto |
| OutputEncoding | feUTF8/feCP932。既定feUTF8。書込み中には変更不可 |
| PaperName | ネイティブプリンタが列挙する用紙名。印刷時はPaperSizeの標準名より優先 |
| BinName | ネイティブプリンタが列挙する給紙トレイ名 |
| FallbackFont | 指定フォントがない場合の代替。既定default |
| ImageDirectory | 画像ファイルをまとめた場所を指定する移行用設定 |
| PDFResolution | 直接PDF出力の解像度。既定150dpi、36～600dpi |
| ApplyLegacyDrop | D命令の旧ピクセル補正を適用する場合True。既定False |
| GetPageCount | FOMを含む出力ページ数 |
| RenderPage | 呼出側のLCL Canvasへ指定ページを描画 |
| ExportPDF | プリンタを使わずPDFファイルへ保存 |
| CreateJob | 読込済みの帳票スナップショットを取得。呼出側でFree |

## プレビューと印刷

PrintImageViewはLCL上で描画するので、プリンタ未設定の環境でも使用できます。ページ・倍率の切替、印刷、PDF保存のボタンがあります。PrintFom=Falseの場合はプレビューでもFOMを描かず、印刷と同じ内容にします。

PrintStartの引数は従来と同じです。ShowPDは印刷設定ダイアログ、PDlg=0は進行画面を制御します。キャンセルはFalse、エラーは例外です。印刷はメインスレッドで1件ずつ実行します。

PaperSizeはLetter/Legal/A3/A4/A5/B4/B5とDMPAPER_USERを扱います。DMPAPER_USERではFormatFileのP命令が必要です。対応する標準名がプリンタにない場合は、そのプリンタのPaperNameを使用してください。カスタム用紙をネイティブバックエンドが受理しない場合は中止します。Cocoaを含め、すべてのバックエンドでカスタム用紙を設定できるとは限りません。

PaperNameはネイティブ印刷向け設定です。プレビュー・PDFの寸法はPaperSizeとP命令・Orientationから決まるため、同じ寸法になるよう設定してください。PaperSize=0のプレビュー・PDFはプリンタを参照せずA4を使用します。

DefaultSourceのWindows固有の番号は移植できません。既定の7（自動／ネイティブ既定）または0以外を使う場合は、BinNameで対象のトレイを指定してください。指定できない設定を別トレイへ黙って切り替えることはしません。

## PDFの違い

ExportPDF、またはPDFPrinterNameへ保存先を指定してPrintStart(-1,0,1)を呼びます。名前は旧APIと同じですが、Microsoft Print to PDFやmacOSのPDFプリンタは使用しません。

**この版のPDFは、各ページを指定DPIで描画した画像を、可逆圧縮で格納する方式です。** 日本語を表示した形で保存できますが、文字検索・文字選択・ベクトル文字やフォント埋込みは提供しません。解像度を上げるとメモリーとサイズが増えます。バーコードの画素はJPEGのような非可逆圧縮を使いませんが、実機での読取りは別途確認が必要です。

PDF生成前に全ページをメモリー上で組み立て、完了した内容を指定先へ保存します。既存の指定ファイルは上書きします。32メガピクセルを超えるページ、512MiBを超えるPDFには制限を設けています。

## Delphi 7版からの主な変更点

- 既定フォントをdefaultへ変更。元のフォント名はFOM内でも指定でき、存在しない場合に代替します。
- CP932バイト単位ではなく、UTF-8コードポイント単位で縦書きします。高度な和文組版・結合文字の書記素クラスタ処理ではありません。
- 文字回転はLCL Font.Orientationを使用します。描画バックエンドやフォントごとの結果は各OSで確認してください。
- FillBoxはブラシを確実に単色へ戻し、文字背景は0=白、0以外=透明へ統一しました。前の図形の状態を引き継ぐ旧不具合に依存しません。
- 回転バーコードの矩形を正規化。ITFは奇数桁の0追加を廃止して例外にします。元データを勝手に変更しません。
- 色は0～35のパレットまたは従来のAPI別名を使用します。不明な別名・独自数値形式は例外です。
- P/M/Dと16種類の描画・設定命令を扱います。未対応命令・不正な項目は行番号付きの例外にします。
- Dの旧ピクセル補正は解像度依存のため既定で無効です。通常はMまたは余白プロパティを使用してください。
- コメントだけが末尾Eのあとに続いても不要なページを増やしません。
- Windows固有のTVDBPrint、GDI関数、旧フォームのグローバル変数を外部APIとして移植していません。

1ファイル16MiB、25万行、1行65536バイト、1万ページの読込上限があります。旧FOMの角丸R命令が古い不具合で壊れている場合は再生成してください。

## 確認プログラム

`build.sh`はビルド後にcore_checksとrender_checksを実行します。Windowsではビルド後、生成先で次のように実行できます。

```bat
core_checks.exe
render_checks.exe 出力先フォルダー sample.fomの絶対パス
prntool_demo.exe --selftest
```

通常のデモ起動は `prntool_demo.exe`、Linux/macOSでは拡張子やアプリバンドルに従って起動します。これらの自己テストは実プリンタへジョブを発行しません。

テストは文字コード変換、損失検出、既存FOM、相対BMP、ページ構成、公開API、インスタンス分離、所有者、設定ストリーミング、バーコードの4方向、描画、直接PDFを対象としています。生成PDFは別のPDFリーダーライブラリでもページ構成・画像・用紙寸法を検証しています。確認ログと画像・PDF例はvalidationフォルダーを参照してください。

このZIPの対象はライブラリのLCL化とデモです。先に作成したFOMデザイナー本体のLinux/macOS移植は含めていません。

## 参考にした公式仕様

- [LCL TPrinter](https://lazarus-ccr.sourceforge.io/docs/lcl/printers/tprinter.html)
- [LCL TPaperRect](https://lazarus-ccr.sourceforge.io/docs/lcl/printers/tpaperrect.html)
- [Lazarusの印刷について](https://www.freepascal.org/~michael/articles/lazprint/lazprint.pdf)
- [Lazarusソースの公式ミラー](https://github.com/fpc/Lazarus)

Free Pascal・Lazarus・検証用展開ツールの配布物は作業用フォルダーにだけ置いており、このライブラリのZIPへは含めません。

LinuxのIDE登録は2026-12-11にUbuntu 26.04 / Lazarus 4.4で確認済みです。PRNToolsパレットへの表示、TPrintToolの配置、プロパティ表示、保存、アプリのビルド・起動に成功しました。[登録手順](../fom-designer-lcl/LINUX.ja.md#linux版lazarusへのコンポーネント登録確認済み)を参照してください。

Linux版の導入から帳票作成までの説明は[使用ガイド 第12章](../source-delphi7/USER_GUIDE.ja.md#sec-12)を参照してください。

Image／I命令はBMPとPNGに対応します。PNGの透明部分は背面と合成します。Windows 32/64bitとLinuxでPNG描画・PDF出力を確認済みです。`tests/png_checks.lpi`で透明合成とPDF出力を検証できます。実プリンタ出力は未確認です。
