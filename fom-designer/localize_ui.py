from pathlib import Path
p=Path(__file__).with_name('MainEditor.pas')
try:
    text=p.read_bytes().decode('utf-8')
except UnicodeDecodeError:
    text=p.read_bytes().decode('cp932')
replacements={
"'New'":"'新規'", "'Open...'":"'開く...'", "'Save'":"'保存'",
"'Save as...'":"'名前で保存'", "'Undo'":"'元に戻す'", "'Redo'":"'やり直し'",
"'Apply source'":"'コードを反映'", "'Validate'":"'入力確認'",
"'Print preview'":"'印刷プレビュー'", "'Add page'":"'ページ追加'",
"'Designer'":"'画面で編集'", "'FOM source (CP932)'":"'コマンド編集（CP932）'",
"'Snap: 1 mm'":"'1mm単位に吸着'", "'Property'":"'項目'", "'Value'":"'値'",
"'Apply properties (units: 0.1 mm)'":"'属性を反映（寸法は0.1mm）'",
"'Duplicate selected'":"'選択行を複製'", "'Delete selected'":"'選択行を削除'",
"'Page '":"'ページ '", "' - PRNTOOL FOM Designer'":"' - FOMデザイナー'",
"'Save changes before continuing?'":"'変更内容を保存してから続けますか？'",
"'Click the paper to place '":"'用紙をクリックして配置：'",
"'Select or drag objects. Geometry: 0.1 mm. Screen proof; use Print preview for printer output.'":
"'選択してドラッグで移動。寸法は0.1mm単位です。プリンタでの結果は印刷プレビューで確認してください。'",
"'Source modified. Apply source before editing the canvas or saving.'":
"'コマンド編集中です。「コードを反映」で画面へ反映してから保存してください。'",
"'Fix validation errors to update the canvas. Source is preserved.'":
"'入力エラーを修正すると用紙を再描画します。コマンド内容は保持しています。'",
"'Saved: '":"'保存しました：'",
}
for old,new in replacements.items(): text=text.replace(old,new)
text=text.replace("Action(Tools,'Add '+Kinds[I],", "Action(Tools,ToolLabel(Kinds[I]),")
marker='constructor TFomDesignerForm.Create(AOwner: TComponent);'
labels={'T':'T 文字','X':'X 横揃え','V':'V 枠内文字','VH':'VH 縦書き','A':'A 行番号',
        'L':'L 線','B':'B 四角','R':'R 角丸','F':'F 塗り','C':'C 楕円','I':'I 画像','Z':'Z バー'}
if 'function ToolLabel' not in text:
    function="function ToolLabel(const Kind: string): string;\nbegin\n  Result:=Kind;\n"
    for kind,label in labels.items(): function+=f"  if Kind='{kind}' then Result:='{label}';\n"
    function+='end;\n\n'
    text=text.replace(marker,function+marker,1)
p.write_bytes(text.replace('\r\n','\n').replace('\n','\r\n').encode('cp932'))
