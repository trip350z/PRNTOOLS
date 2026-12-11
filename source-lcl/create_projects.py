from pathlib import Path
from xml.sax.saxutils import escape
import shutil
root=Path(__file__).parent
icon=root.parent/'source-delphi7/icons/TPRINTTOOL.png'
(root/'icons').mkdir(exist_ok=True)
shutil.copyfile(icon,root/'icons/TPRINTTOOL.png')
data=icon.read_bytes()
chunks=[data[i:i+32] for i in range(0,len(data),32)]
lrs="LazarusResources.Add('TPrintTool','PNG',[\n"
lrs+=' +\n'.join(''.join('#'+str(b) for b in chunk) for chunk in chunks)+']);\n'
(root/'prntool.lrs').write_text(lrs,encoding='ascii')

def package(name,units,kind,requires):
    files=''.join(f'<Item{i}><Filename Value="{filename}"/><UnitName Value="{unit}"/>'+
        ('<HasRegisterProc Value="True"/>' if filename=='pt_prntoolreg.pas' else '')+f'</Item{i}>'
        for i,(filename,unit) in enumerate(units,1))
    deps=''.join(f'<Item{i}><PackageName Value="{dep}"/></Item{i}>' for i,dep in enumerate(requires,1))
    xml=f'''<?xml version="1.0" encoding="UTF-8"?>
<CONFIG><Package Version="5"><Name Value="{name}"/><Type Value="{kind}"/>
<Author Value="PRNTOOL"/><Description Value="Portable PRNTOOL for Lazarus LCL"/>
<CompilerOptions><Version Value="11"/><SearchPaths><UnitOutputDirectory Value="lib/$(TargetCPU)-$(TargetOS)/$(LCLWidgetType)"/></SearchPaths></CompilerOptions>
<Files Count="{len(units)}">{files}</Files><RequiredPkgs Count="{len(requires)}">{deps}</RequiredPkgs>
<UsageOptions><UnitPath Value="$(PkgOutDir)"/></UsageOptions></Package></CONFIG>'''
    (root/(name.lower()+'.lpk')).write_text(xml,encoding='utf-8')
package('PRNToolRuntime',[(p.stem+'.pas',p.stem) for p in sorted(root.glob('pt_*.pas')) if p.stem!='pt_prntoolreg'],
        'RunTime',['Printer4Lazarus','LCL','LazUtils'])
package('PRNToolDesign',[('pt_prntoolreg.pas','PT_PrnToolReg')],'DesignTime',['PRNToolRuntime','LCL'])

def project(folder,name,unit,dependencies,gui=False):
    deps=''.join(f'<Item{i}><PackageName Value="{dep}"/></Item{i}>' for i,dep in enumerate(dependencies,1))
    text=f'''<?xml version="1.0" encoding="UTF-8"?>
<CONFIG><ProjectOptions><Version Value="12"/><General><MainUnit Value="0"/>
<Title Value="{name}"/><UseAppBundle Value="{str(gui)}"/></General>
<RequiredPackages Count="{len(dependencies)}">{deps}</RequiredPackages>
<Units Count="1"><Unit0><Filename Value="{unit}"/><IsPartOfProject Value="True"/></Unit0></Units>
</ProjectOptions><CompilerOptions><Version Value="11"/>
<Target><Filename Value="../build/$(TargetCPU)-$(TargetOS)/$(LCLWidgetType)/{name}"/></Target>
<SearchPaths><OtherUnitFiles Value=".."/><UnitOutputDirectory Value="../build/units/$(TargetCPU)-$(TargetOS)/$(LCLWidgetType)/{name}"/></SearchPaths>
<Linking><Options><Win32><GraphicApplication Value="{str(gui)}"/></Win32></Options></Linking>
</CompilerOptions></CONFIG>'''
    (root/folder/(name+'.lpi')).write_text(text,encoding='utf-8')
project('tests','core_checks','core_checks.lpr',['LazUtils'])
project('tests','render_checks','render_checks.lpr',['PRNToolRuntime'])
project('examples','prntool_demo','prntool_demo.lpr',['PRNToolRuntime'],True)
