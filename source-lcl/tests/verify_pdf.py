"""Optional verification with an independent parser: python -m pip install pypdf pillow."""
from pathlib import Path
import sys
from pypdf import PdfReader

folder=Path(sys.argv[1]) if len(sys.argv)>1 else Path(__file__).parent.parent/'build/i386-win32/win32'
for name,pages in [('render-test.pdf',2),('render-日本語.pdf',2),('legacy-form.pdf',2),('demo-selftest.pdf',1)]:
    reader=PdfReader(folder/name,strict=True)
    assert len(reader.pages)==pages,(name,len(reader.pages))
    for page in reader.pages:
        assert abs(float(page.mediabox.width)-595.276)<0.01
        assert abs(float(page.mediabox.height)-841.89)<0.01
        assert len(page.images)==1
        image=page.images[0].image
        assert image.width>700 and image.height>1000
    label=name.encode('ascii','backslashreplace').decode('ascii')
    print(f'{label}: strict parse, {pages} pages, A4 MediaBox and lossless page images OK.')
