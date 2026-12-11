from pathlib import Path
import re
root = Path(__file__).parent
source = root.parent/'source-delphi7'/'PT_ImageOut.pas'
text = source.read_bytes().decode('cp932')
text = re.sub(r'unit PT_IMAGEOUT;', 'unit FomCanvasRenderer;', text, count=1, flags=re.I)
text = text.replace('interface', '{ Generated from Delphi 7 PT_ImageOut.pas. Screen-only adapter; no printer lookup. }\r\ninterface',1)
text,n = re.subn(r'\(OutPutCanvas = Printer\.Canvas\)', '(False)', text)
assert n >= 10, n
assert 'Printer.Canvas' not in text
(root/'FomCanvasRenderer.pas').write_bytes(text.encode('cp932'))
print(f'Screen adapter generated; {n} printer-canvas comparisons disabled.')
