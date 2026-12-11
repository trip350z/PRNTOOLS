# PRNTOOL — Delphi 7版

使用方法と全印刷コマンドの解説は [使用ガイド（HTML）](USER_GUIDE.ja.html) ／ [編集用Markdown](USER_GUIDE.ja.md) を参照してください。コンパイル・生成確認済みのサンプルは `examples/GenerateSamples.dpr` にあります。

TPrintToolのTComponent化、IDE登録用パッケージ、前回のバグ修正を維持したDelphi 7 / Win32専用版です。既存の現行Delphi向けフォルダー `source-fixed` は変更していません。

## コンポーネントアイコン

TPrintTool用の24×24ピクセル・16色のプリンタアイコンを追加しました。アイコンはDesignパッケージだけに組み込みます。

- `icons/TPRINTTOOL.bmp`：Delphi 7のパレット用BMP。背景キーはマゼンタです。
- `PT_PrintToolReg.rc`：クラス名に対応する `TPRINTTOOL BITMAP` のリソース定義。
- `PT_PrintToolReg.dcr`：Delphi 7付属brcc32でコンパイル済み。
- `PT_PrintToolReg.pas`：`{$R PT_PrintToolReg.dcr}` で読み込みます。
- `icons/TPRINTTOOL.png`：透過PNG、`TPRINTTOOL-preview.png`：拡大確認用です。

既にDesignパッケージを登録している場合は、Delphi 7でパッケージをいったんアンインストールし、IDEを終了してから新しいBPL/DCPへ置き換え、再登録してください。読込み中のBPLを直接上書きしないでください。新規導入は下記の通常手順で構いません。

build-d7.cmdはbrcc32があればDCRも再生成します。既存のDCRがあれば、brcc32がない場合も使用できます。BMPを変更した場合はDCRを再生成し、Designパッケージを再ビルドしてください。

Designパッケージのビルドと、完成したBPL内の `TPRINTTOOL` ビットマップ（24×24・4bpp）の存在は確認済みです。IDEパレット上での実表示は未確認です。

## 実施済みの確認

2026-10-23、ローカルのBorland Delphi 7コンパイラ（Version 15.0）で次を実行し、すべて成功しました。

- 全ソースを含む `RegressionChecks.dpr` のフルビルドと実行。
- `PRNToolsRuntimeD7.dpk` のフルビルド。
- `PRNToolsDesignD7.dpk` のフルビルド。
- ランタイムパッケージをリンクした `PackageChecks.dpr` のビルドと実行。実際にPRNToolsRuntimeD7.bplが読み込まれたこと、TPrintToolの生成・所有者・プロパティを検証。
- 5個のフォーム資源をDelphi 7で実際に生成して確認。プレビューの画像リストも読み込めています。プリンタへアクセスするリサイズイベントはテスト中だけ抑止しています。
- PDF名getter、設定のインスタンス分離、Ownerへの登録・解除、DFMストリーミング、自動／明示WorkFileの保存方針、RoundBox出力、ページ数・移動・循環、CP932の2バイト文字判定を確認。

実行ログは `build/validation.log` にあります。印刷ジョブは発行していません。実プリンタ出力、PDFファイル生成、画面を表示したプレビュー、日本語の描画結果、Delphi 7 IDEへの実際のインストールは未確認です。

FileCtrlがWindowsプラットフォーム固有であるというコンパイラ警告が1種類残ります。Windows VCL向けの本ライブラリでは想定どおりです。パッケージへのunitの暗黙取込み警告は解消しています。

## 導入

1. ZIPを任意の書込み可能なフォルダーへ展開します。
2. コマンドプロンプトから次を実行すると、ソースから両パッケージと確認プログラムをビルドし、確認プログラムも実行します。

   ```bat
   build-d7.cmd "E:\Program Files\Borland\Delphi7\Bin"
   ```

   インストール先が異なる場合は引数を変更してください。`D7_HOME`にDelphi 7のルートを設定した場合は引数を省略できます。

3. Delphi 7 IDEが依存BPLを解決できるよう、`build`フォルダーをIDE起動時のPATHへ追加してIDEを再起動するか、生成した両BPLを既存のBPL共通配置先へ置きます。
4. Delphi 7の「コンポーネント」→「パッケージのインストール」で、`build\PRNToolsDesignD7.bpl` を追加します。
5. VCLフォームのツールパレットの **PRNTools** ページからTPrintToolを配置します。
6. 利用するアプリの検索パスに、このソースフォルダーを追加します。ほかのDelphi版で作ったDCUを混在させないでください。

IDEからビルドする場合はRuntimeD7のDPKを開いて先にビルドし、その後DesignD7のDPKをビルド・インストールします。Runtime側のDCP出力先をDesign側の検索パスへ加えてください。DPROJは使いません。

ZIPには、この環境で生成したBPLとDCPもbuildフォルダーに同梱しています。環境差がある場合は付属スクリプトで再ビルドしてください。Borland標準のBPL自体は同梱していません。

## パッケージ構成

| ファイル | 用途 |
| --- | --- |
| PRNToolsRuntimeD7.dpk | 実行用。rtl / vcl / vclx / vclsmpに依存 |
| PRNToolsDesignD7.dpk | IDE登録用。designideとRuntimeD7等に依存 |
| PT_PrintToolReg.pas | PRNToolsページへのTPrintTool登録 |
| PT_D7Compat.pas | Delphi 7のプリンタAPI、CP932の文字境界を扱う補助処理 |
| RegressionChecks.dpr | ソース・フォーム資源・ストリーミング等の確認 |
| PackageChecks.dpr | 実行時BPLの読み込み確認 |

TSpinEditはDelphi 7のvclsmpパッケージを使用します。Spinを独自パッケージへ暗黙的に含めるとIDE内の既存unitと重複するため、requiresにvclsmpを明示しています。

## Delphi 7向けの変更

- System./Winapi./Vcl.の名前空間を外し、UITypes/ImageList/IOUtils参照を除去。
- CODEPAGE指令、Exit(値)、CharInSet、StrictDelimiterなど、Delphi 7にない構文・機能を置換。
- constructorのoverload/override宣言順をDelphi 7が受理する形へ修正。
- string版TPrinter.GetPrinterを、Delphi 7のPChar版を使う補助処理へ置換。SetPrinterもPCharで呼び出し。
- 旧EnumFontsのコールバックデータ引数をDelphi 7の宣言へ合わせて修正。
- 回帰確認の一時フォルダー生成をWindows APIとGUIDへ変更。
- バイナリDFMをDelphi 7付属convert.exeでテキストへ変換。もともとテキストのDFMは維持。
- 縦書きの文字送りと配置計算をCP932の文字境界に対応。日本語の1文字を1バイトずつ描画する問題と、最後の文字の幅を計測しない問題を修正。文字間隔も縦方向の配置計算へ反映。

## APIと文字コード

```pascal
Tool := TPrintTool.Create(Self); // Ownerが解放します。
Tool.WorkFile := 'C:\Temp\print-work.tmp';
Tool.BeginDoc;
try
  Tool.Text(100, 100, 'Hello');
finally
  Tool.EndDoc;
end;
Tool.PrintImageView;
```

引数なしCreateも使えます。その場合は呼出側でFreeしてください。Object Inspector用のPDF名プロパティはPDFPrinterName、既存コード用のPDFPrinteNameも維持しています。PageNoは実行時専用です。PrinterIndexの代入は設定値を保存するだけで、プリンタ選択は印刷・プレビュー時に実行します。

PASはCP932/Shift-JIS、DFMは主にASCIIの数値文字参照です。Delphi 7のstringはANSI文字列なので、任意のUnicode文字を扱う版ではありません。日本語の編集・パス・画面表示は日本語ANSI環境を前提に確認してください。縦書きの文字境界判定はCP932を明示しています。

Microsoft Print to PDFを使う出力は、OS側にそのプリンタがある場合に限ります。Delphi 7対応のためにPDF生成エンジンを追加したものではありません。

複数インスタンスで帳票を書き込めますが、印刷・プレビューはメインスレッドで1件ずつ実行してください。既存版と同じく、生成した作業ファイルの自動削除は行いません。

Linux版の導入から帳票作成までの説明は[使用ガイド 第12章](USER_GUIDE.ja.md#sec-12)を参照してください。

