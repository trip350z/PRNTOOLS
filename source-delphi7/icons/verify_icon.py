from pathlib import Path
import ctypes, struct

root=Path(__file__).parent.parent
path=root/'build/PRNToolsDesignD7.bpl'
kernel=ctypes.WinDLL('kernel32',use_last_error=True)
kernel.LoadLibraryExW.argtypes=[ctypes.c_wchar_p,ctypes.c_void_p,ctypes.c_uint32]
kernel.LoadLibraryExW.restype=ctypes.c_void_p
kernel.FindResourceW.argtypes=[ctypes.c_void_p,ctypes.c_wchar_p,ctypes.c_void_p]
kernel.FindResourceW.restype=ctypes.c_void_p
kernel.LoadResource.argtypes=[ctypes.c_void_p,ctypes.c_void_p]
kernel.LoadResource.restype=ctypes.c_void_p
kernel.LockResource.argtypes=[ctypes.c_void_p]
kernel.LockResource.restype=ctypes.c_void_p
kernel.FreeLibrary.argtypes=[ctypes.c_void_p]
module=kernel.LoadLibraryExW(str(path),None,2) # Data only; no IDE package code runs.
assert module,ctypes.get_last_error()
try:
    resource=kernel.FindResourceW(module,'TPRINTTOOL',ctypes.c_void_p(2))
    assert resource,'TPRINTTOOL / RT_BITMAP is missing from the design package.'
    pointer=kernel.LockResource(kernel.LoadResource(module,resource))
    header=ctypes.string_at(pointer,40)
    size,width,height,planes,bits=struct.unpack_from('<IiiHH',header)
    assert (size,width,height,planes,bits)==(40,24,24,1,4)
    palette=ctypes.string_at(pointer+40,64)
    assert palette[:4]==bytes((255,0,255,0))
    expected=(root/'icons/TPRINTTOOL.bmp').read_bytes()[14:]
    assert ctypes.string_at(pointer,len(expected))==expected,'Linked glyph differs from the BMP.'
    print('Design BPL resource verified: TPRINTTOOL, 24x24, 4bpp, magenta transparency key.')
finally:
    kernel.FreeLibrary(module)
