"""Check the published installer and load its native payload in isolated processes."""
from pathlib import Path
import ctypes, os, sys, subprocess, hashlib
import xml.etree.ElementTree as ET

here = Path(__file__).resolve().parents[1]
roots = {v:Path(os.getenv("IKUN_SDK_"+v, str(Path(os.environ["ProgramFiles"])/"Siemens"/label)))
         for v,label in [("2612","DC 2612"),("1847","NX 1847")]}
def check(version):
    root=roots[version]
    os.environ.update(UGII_BASE_DIR=str(root),UGII_ROOT_DIR=str(root/"UGII"))
    label=root.name
    exe=here.parent/"release"/("DC2612" if version=="2612" else "NX1847")/"ikun_installer.exe"
    report=subprocess.check_output([exe,"--verify",*roots.values(),here]).decode().splitlines()
    assert report[:4]==[version]+["match" if v==version else "reject" for v in roots]+["reject"],report[:4]
    payload=max((here/"out"/version).glob("payload-*"),key=lambda p:p.stat().st_mtime_ns)
    assert len(list(payload.glob("*.dll")))==9
    assert len(list(payload.glob("*.dlx")))==8
    for file in [*payload.iterdir(),*(here/"DeployResources/startup").iterdir()]:
        assert hashlib.sha256(file.read_bytes()).hexdigest().upper()+" "+file.name in report,file
        if file.suffix==".dlx": ET.parse(file)
    with os.add_dll_directory(str(root/"NXBIN")):
        for path in sorted(payload.glob("*.dll")):
            dll=ctypes.WinDLL(str(path))
            assert dll.ufusr and dll.ufusr_ask_unload
            print(label,path.name,"loaded",flush=True)
    print(version,len(report)-4,"resources verified")
if __name__=="__main__":
    if len(sys.argv)>1: check(sys.argv[1])
    else:
        for version in roots: subprocess.run([sys.executable,__file__,version],check=True)
