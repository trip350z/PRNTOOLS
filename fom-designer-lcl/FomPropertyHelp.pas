unit FomPropertyHelp;
{$mode delphi}{$H+}{$codepage utf8}
interface
function PropertyHelp(const Name: string): string;
implementation
function PropertyHelp(const Name: string): string;
begin
  Result:='';
  if Name='X' then Result:='横方向の位置。単位は0.1mm（100 = 10mm）。左余白を基準に指定します。L線では始点のX座標です。';
  if Name='Y' then Result:='縦方向の位置。単位は0.1mm（100 = 10mm）。上余白を基準に指定します。L線では始点のY座標です。';
  if Name='X2' then Result:='終点のX座標。幅ではなく位置を0.1mm単位で指定します。L線でXと同じ値にすると縦線になります。';
  if Name='Y2' then Result:='終点のY座標。高さではなく位置を0.1mm単位で指定します。L線でYと同じ値にすると横線になります。';
  if Name='Width' then Result:='印字領域の幅。0.1mm単位（600 = 60mm）。X/V/VHでは文字配置の基準となる枠幅、Barcodeではバーコード全体の幅です。';
  if Name='Height' then Result:='印字領域の高さ。0.1mm単位（200 = 20mm）。文字枠またはバーコードの高さです。';
  if Name='Text' then Result:='印刷する文字列。セミコロン（;）と改行は使用できません。日本語を入力できます。';
  if Name='Font' then Result:='フォント名。一覧から選択するか直接入力します。defaultは既定フォントです。未インストールのフォントは代替フォントで描画されます。';
  if Name='Points' then Result:='文字サイズ。単位はポイント（1pt = 1/72インチ）。例: 12。0は12ptとして描画します。';
  if Name='Style' then Result:='文字の装飾。空欄=標準、B=太字、I=斜体、U=下線、S=取消線。BIやBUなどの組み合わせも指定できます。';
  if Name='Color' then Result:='文字または線・塗りつぶしの色番号。0=黒、1=暗赤、2=暗緑、3=オリーブ、4=紺、5=紫、6=青緑、7=灰、8=銀、9=赤、10=黄緑、11=青、12=赤紫、13=水色、14=白、15=黄。16～35はシステム色です。';
  if Name='Background' then Result:='文字の背景。0=白で塗る、0以外=透明（下に描画した内容を残す）。';
  if Name='Angle' then Result:='文字の回転角度。0.1度単位。0=回転なし、900=90度、1800=180度です。';
  if Name='Align' then Result:='横方向の文字揃え。L=左、C=中央、R=右。Widthで指定した幅内に配置します。';
  if Name='Align H' then Result:='横方向の文字揃え。L=左、C=中央、R=右。';
  if Name='Align V' then Result:='縦方向の文字揃え。T=上、C=中央、B=下。';
  if Name='Spacing' then Result:='縦書きVHの文字間に追加する間隔。0.1mm単位。0=追加なし。横書きVでは使用しません。';
  if Name='Row' then Result:='A命令の行位置。行番号×254÷Lines per inchで縦位置（0.1mm）を求めます。0は上余白位置です。';
  if Name='Lines per inch' then Result:='A命令の行間隔。6または8を指定します。6=1インチに6行、8=1インチに8行。';
  if Name='Pen width' then Result:='線の太さ。0.1mm単位（10 = 1mm）。0は最小幅の線です。';
  if Name='Pen style' then Result:='線種。0=実線、1=破線、2=点線、3=一点鎖線、4=二点鎖線、5=線なし、6=内側枠。見え方はOSと線幅によって異なります。';
  if Name='Fill color' then Result:='塗りつぶしの色番号。0=黒、8=銀、9=赤、11=青、14=白。Fill styleが1（透明）の場合は塗りません。';
  if Name='Fill style' then Result:='塗り方。0=単色、1=透明、2=横線、3=縦線、4=斜線、5=逆斜線、6=格子、7=斜め格子。';
  if Name='Corner width' then Result:='角丸を描く楕円の幅。0.1mm単位。大きくすると角の横方向の丸みが増します。';
  if Name='Corner height' then Result:='角丸を描く楕円の高さ。0.1mm単位。大きくすると角の縦方向の丸みが増します。';
  if Name='Image file' then Result:='BMP／PNG画像ファイルのパス。相対パスはFOMの保存フォルダを基準に解決します。指定した矩形に画像を拡大・縮小します。';
  if Name='Barcode type' then Result:='バーコードの種類。ITF、CODE39、NW7を指定します。';
  if Name='Data' then Result:='バーコードの内容。ITFは偶数桁の数字。NW7は先頭と末尾にA～Dを付けます。CODE39は数字・英大文字などの対応文字を指定します。';
  if Name='Rotation' then Result:='バーコードの回転指定。このエディターでは0（回転なし）を指定してください。';
  if Name='Paper width' then Result:='用紙の幅。0.1mm単位。A4縦は2100（210mm）です。文書全体に適用します。';
  if Name='Paper height' then Result:='用紙の高さ。0.1mm単位。A4縦は2970（297mm）です。文書全体に適用します。';
  if Name='Top margin' then Result:='上余白。0.1mm単位。各オブジェクトのY座標に加算します。';
  if Name='Left margin' then Result:='左余白。0.1mm単位。各オブジェクトのX座標に加算します。';
  if Name='X correction' then Result:='旧描画互換用の横方向補正。通常のLCL編集・プレビューでは適用しません。';
  if Name='Y correction' then Result:='旧描画互換用の縦方向補正。通常のLCL編集・プレビューでは適用しません。';
  if Name='Raw line' then Result:='未定義命令などの元の1行です。そのまま保存されますが、未知の命令はプレビューに描画されません。';
end;
end.
