# Linux版の導入

Lazarus版はLinuxのGTK2で動作します。WindowsのEXEではなく、Linux用の実行ファイルを使用してください。

## Ubuntu / Debianでソースからビルド

```sh
sudo apt update
sudo apt install lazarus fpc libgtk2.0-dev pkg-config fonts-noto-cjk xvfb xauth
git clone https://github.com/trip350z/PRNTOOLS.git
cd PRNTOOLS/fom-designer-lcl
sh build.sh
./build/x86_64-linux/gtk2/FomDesignerLCL
```

`build.sh`はCPU・OS別の出力フォルダを使用します。ARM64では`x86_64-linux`の部分が`aarch64-linux`等になります。ARM64での実行は未検証です。
ビルド設定はローカルの`.lazarus-config-<CPU>-<OS>-<widgetset>`に保存します。

## ビルド済みtar.gz

Ubuntu 26.04 x86_64用です。同じ環境では次の手順で起動できます。

```sh
tar -xzf FOM-Designer-LCL-Linux-x86_64.tar.gz
cd FOM-Designer-LCL-Linux-x86_64
./FomDesignerLCL
```

GTK2などの共有ライブラリが必要です。`ldd ./FomDesignerLCL`で`not found`が出る場合は不足するパッケージを導入してください。古いディストリビューションではglibc等の互換性のため、ソースからビルドしてください。すべてのLinux向けの単一バイナリではありません。

## 操作とファイル

操作はWindows版と同じです。詳細は[使用手順](README.ja.md)を参照してください。
日本語表示にはNoto CJK等の日本語フォントが必要です。Windows固有のフォント名は利用可能なフォントへ置き換えられます。
Linuxのファイル名は大文字・小文字を区別します。FOM内の画像名と実ファイル名を一致させ、Windowsのドライブ付き絶対パスは相対パスへ変更してください。
保存の標準はUTF-8です。Delphi 7へ渡すFOMはCP932を選択します。

印刷はLinux側でCUPSのプリンタを設定してください。WSLのWindowsプリンタが自動的に利用できるとは限りません。PDF出力はプリンタがなくても利用できます。

## 自動検証

```sh
sh test-linux.sh
```

Xvfbがある場合は仮想画面で検証し、紙の印刷は行いません。保存・再読み込み、日本語UTF-8/CP932、移動・サイズ変更・Undo、グリッドと線の重なりを検証します。テスト結果と描画BMPはビルド出力先へ保存されます。

## Linux版Lazarusへのコンポーネント登録（確認済み）

Ubuntu 26.04 x86_64（WSL2/WSLg）、Lazarus 4.4、FPC 3.2.2、GTK2で、IDEの再構築・パレット表示・フォーム配置・保存・アプリのビルドと起動まで確認しました（2026-12-11）。

1. Lazarusで「Package → Open Package File」を開き、`source-lcl/prntoolruntime.lpk`を選び、Compileします。
2. 同様に`source-lcl/prntooldesign.lpk`を開きます。
3. 「Use → Install」を選び、Lazarusの再構築・再起動を行います。
4. コンポーネントパレットの「PRNTools」タブからプリンターのアイコン（TPrintTool）を選び、フォームへ配置します。
5. Object Inspectorに`FormatFile`、`WorkFile`、`InputEncoding`、`OutputEncoding`、`PaperSize`等が表示されます。

非ビジュアルコンポーネントなので、実行時のフォームにはアイコンを表示しません。今回の検証ではPrintTool1を配置したフォームを保存し、IDEからアプリを起動できることを確認しました。紙への実印刷は別途プリンタ環境で確認してください。

検証では専用設定を用い、通常のIDE設定を変更せず、以下でパッケージ登録とIDE再構築を行いました。`/path/to/PRNTOOLS`は実際の配置先へ置き換えます。

```sh
lazbuild --pcp="$HOME/.lazarus-prntools" --ws=gtk2 --add-package-link /path/to/PRNTOOLS/source-lcl/prntoolruntime.lpk
lazbuild --pcp="$HOME/.lazarus-prntools" --ws=gtk2 --add-package /path/to/PRNTOOLS/source-lcl/prntooldesign.lpk
lazbuild --pcp="$HOME/.lazarus-prntools" --ws=gtk2 --build-ide=
"$HOME/.lazarus-prntools/bin/lazarus" --pcp="$HOME/.lazarus-prntools"
```

ディストリビューションによりIDE再構築に必要な開発パッケージや実行ファイルの出力先が異なる場合があります。上記の出力先は今回の環境で確認した配置です。

