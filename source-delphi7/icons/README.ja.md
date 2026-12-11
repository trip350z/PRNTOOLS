# Delphi 7 コンポーネントアイコン

TPrintTool用の24×24ピクセル・16色（4bpp）のBMPです。プリンタと用紙にPの文字を描いています。マゼンタ背景はIDEの透明色用です。

## 組込み済みのファイル

- PT_PrintToolReg.rc：`TPRINTTOOL BITMAP "icons\TPRINTTOOL.bmp"`
- PT_PrintToolReg.dcr：コンパイル済みのリソース
- PT_PrintToolReg.pas：`{$R PT_PrintToolReg.dcr}` の読込み指定
- build/PRNToolsDesignD7.bpl・.dcp：アイコンを含む再ビルド済みDesignパッケージ

これらは元のDelphi 7版と同じフォルダー構成で使用します。アイコンだけの更新ZIPには、変更していないRuntimeパッケージは含めていません。新規導入には一式版PRNTOOL-Delphi7.zipを使用してください。

IDEに旧Designパッケージをインストール済みの場合は、アンインストールしてIDEを終了し、生成BPL/DCPを置き換えてから再登録してください。

## 再生成

Delphi 7のBinをPATHへ追加し、source-delphi7フォルダーで実行します。

```bat
brcc32 -foPT_PrintToolReg.dcr PT_PrintToolReg.rc
dcc32 -Q -B -Nbuild -LEbuild -LNbuild -Ubuild PRNToolsDesignD7.dpk
```

同梱のbuild-d7.cmdでも生成できます。BMP自体を元の図柄から再生成する場合は `python icons\make_icon.py` を使用します。Pythonはアイコン再生成用で、コンポーネントの実行・インストールには不要です。

透過PNGはプレビュー等への転用用で、Delphi 7への登録にはBMPを含むDCRを使用します。拡大PNGは表示確認用で、パレットには24×24のBMPが登録されます。

Delphi 7でのDesignパッケージビルドと、完成BPL内のリソース名・サイズ・色深度・BMPとの一致を確認済みです。IDEのパレット上での実表示は未確認です。
