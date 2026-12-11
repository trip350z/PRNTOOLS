# PRNTOOLS

FOM形式の帳票を作成・描画・印刷するPascalライブラリと、ビジュアルFOMエディターです。

## 構成

| フォルダ | 内容 |
| --- | --- |
| [source-lcl](source-lcl/README.ja.md) | Lazarus/LCL版の印刷コンポーネント・IDE登録パッケージ |
| [fom-designer-lcl](fom-designer-lcl/README.ja.md) | Lazarus版FOMエディター（Windows 32bit/64bit） |
| [source-delphi7](source-delphi7/README.ja.md) | Delphi 7 VCL版コンポーネント |
| [fom-designer](fom-designer/README.ja.md) | Delphi 7版FOMエディター |

## Lazarus版の機能

- 画面配置とFOMソース編集、プロパティ編集、Undo/Redo
- 図形・画像・文字枠・バーコードの配置とサイズ変更
- 線の両端ドラッグによる縦線・横線・斜め線の編集
- グリッド表示切り替え、フォント一覧、項目説明ポップアップ
- コマンド説明ヘッダーの自動挿入、UTF-8/CP932の読み書き
- 印刷プレビュー、PDF出力

## ビルド

Lazarus 4.0 / Free Pascal 3.2.2でWindows 32bit・64bitのビルドと自動テストを確認しています。
`source-lcl/prntoolruntime.lpk`をコンパイル後、`fom-designer-lcl/FomDesignerLCL.lpi`を開いてビルドしてください。
コンポーネントパレットへの登録は`source-lcl/prntooldesign.lpk`を使用します。

コマンドラインではエディターフォルダの`build.cmd`、`build-win64.cmd`、`build.sh`を利用できます。
各フォルダのREADMEに環境設定と操作方法を記載しています。
このリポジトリはソース配布です。READMEに記載されたbin以下の実行ファイルはビルド済み配布物向けであり、ソースには含めません。

## 検証範囲

Windows 32bit・64bitで編集・保存・描画・日本語文字コード・サイズ変更・Undoの自動テストを実施しています。
LinuxはUbuntu 26.04 x86_64（WSL2）、Lazarus 4.4 / GTK2でビルド・自動テスト・日本語描画を確認しました。[Linux導入手順](fom-designer-lcl/LINUX.ja.md)を参照してください。macOSは未確認です。
実プリンタでの紙出力は利用環境で確認してください。

## ライセンス

[MIT License](LICENSE)。外部依存のLazarus/LCLおよびFree Pascalには、それぞれのライセンスが適用されます。コンパイラ本体は含みません。
