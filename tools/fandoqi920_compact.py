#!/usr/bin/env python3
"""Asset-only optimization of the two owner-tested 9.2.0+43 APKs.
Preserves all executable content, manifests, asset keys, and original files.
Unsigned outputs MUST be signed and verified with the owner's known key before use.
No APKs uploaded, no credentials read, no original files changed.
"""
import argparse, concurrent.futures, hashlib, json, os, re, shutil, struct, subprocess, sys, tempfile, zipfile
from pathlib import Path

INPUT_SHA = {
    'BAZAAR': 'f67ddf2d63947661308882be15a2e4df25803614f5d666a41fa7c08d6ef01790',
    'MYKET': '0a4d089fe03503d0638d51d5d510ec7525079b673e1a528ed6da1b8d670dacb4',
}
PREFIX = 'assets/flutter_assets/assets/'
VIDEOS = [PREFIX + f'cinematic_stories/{i:02}.mp4' for i in range(1, 25)]
PNG_NAMES = ['gateway/fandoqi_island_world.png','gateway/fandoqi_main_island_bg.png','gateway/island_hero_bg.png','mascot/bunny_artist_clean.png','mascot/dino_math_clean.png','mascot/fandoghi_welcome_hero.png','mascot/gift_box_3d_clean.png','mascot/owl_professor_clean.png','mascot/penguin_letters_clean.png','mascot/pirate_treasure_clean.png','mascot/squirrel_science_clean.png','mascot/treasure_map_3d_clean.png','theme_map/island_cartoon.png','theme_map/island_games.png','theme_map/island_lullaby.png','theme_map/island_profile.png','theme_map/island_story.png']
PNGS = [PREFIX + n for n in PNG_NAMES]
SIG = re.compile(r'^META-INF/(?:MANIFEST\.MF|[^/]+\.(?:SF|RSA|DSA|EC)|SIG-[^/]+)$', re.I)
LIMIT = 147_000_000  # decimal bytes, leaves margin below Bazaar's 150MB limit

def sha(path):
    h=hashlib.sha256()
    with open(path,'rb') as f:
        for b in iter(lambda:f.read(1024*1024),b''): h.update(b)
    return h.hexdigest()

def check(cond, msg):
    if not cond: raise RuntimeError(msg)

def tool(name):
    for p in (shutil.which(name),str(Path.home()/'.parsa-ai-team/bin'/name)):
        if p and os.path.isfile(p) and os.access(p,os.X_OK): return p
    raise RuntimeError(f'{name} not available')

def run(cmd):
    subprocess.run([str(x) for x in cmd],check=True)

def probe(ffprobe, f):
    return json.loads(subprocess.check_output([ffprobe,'-v','error','-show_streams','-show_format','-of','json',str(f)]))

def video_valid(ff,fp,source,dest):
    a,b=probe(fp,source),probe(fp,dest)
    av=[x for x in a['streams'] if x['codec_type']=='video']; bv=[x for x in b['streams'] if x['codec_type']=='video']
    aa=[x for x in a['streams'] if x['codec_type']=='audio']; ba=[x for x in b['streams'] if x['codec_type']=='audio']
    check(len(av)==len(bv)==len(aa)==len(ba)==1,'Incorrect stream count')
    check(bv[0]['codec_name']=='h264' and ba[0]['codec_name']=='aac' and ba[0]['channels']==1,'Video/audio codec mismatch')
    check((av[0]['width'],av[0]['height'])==(bv[0]['width'],bv[0]['height']),'Video resolution changed')
    check(abs(float(a['format']['duration'])-float(b['format']['duration']))<=0.15,'Video duration changed')
    run([ff,'-v','error','-xerror','-nostdin','-threads','2','-i',dest,'-map','0:v:0','-map','0:a:0','-f','null','-'])
    return {'size':dest.stat().st_size,'sha256':sha(dest),'duration':float(b['format']['duration']),'width':bv[0]['width'],'height':bv[0]['height']}

def img_valid(fp, source,dest):
    a,b=probe(fp,source)['streams'][0],probe(fp,dest)['streams'][0]
    check(b['codec_name']=='webp' and (a['width'],a['height'])==(b['width'],b['height']),'Image codec or dimensions mismatch')
    check(('a' not in a.get('pix_fmt','') or a.get('pix_fmt') in ('gray','pal8') or 'a' in b.get('pix_fmt','')),'Image alpha missing')
    return {'size':dest.stat().st_size,'sha256':sha(dest),'width':b['width'],'height':b['height']}

def encode_video(ff,fp,src,dst,cache=None,rate=190):
    if cache is not None:
        shutil.copyfile(cache,dst)
    else:
        logs=dst.with_suffix('.pass')
        base=[ff,'-hide_banner','-loglevel','error','-nostdin','-y','-i',src,'-vf','fps=18','-c:v','libx264','-preset','medium','-b:v',f'{rate}k','-maxrate',f'{2*rate}k','-bufsize',f'{4*rate}k','-pix_fmt','yuv420p','-threads','2','-passlogfile',logs]
        run(base+['-pass','1','-an','-f','null','/dev/null'])
        run(base+['-pass','2','-c:a','aac','-ac','1','-b:a','40k','-movflags','+faststart',dst])
        for p in dst.parent.glob(logs.name+'*'): p.unlink()
    stats=video_valid(ff,fp,src,dst)
    print(f'{src.name}: {src.stat().st_size} -> {stats["size"]} bytes | verified',flush=True)
    return stats

def encode_image(ff,fp,src,dst):
    # Flutter's byte-based image codec detects WebP from the file header.
    # Keep the asset key (including .png suffix) unchanged to preserve AOT and AssetManifest.
    run([ff,'-hide_banner','-loglevel','error','-nostdin','-y','-i',src,'-frames:v','1','-c:v','libwebp','-quality','91','-compression_level','5','-threads','2',dst])
    stats=img_valid(fp,src,dst)
    check(stats['size']<src.stat().st_size,'Image did not shrink')
    return stats

def zipinfo(src, fout):
    z=zipfile.ZipInfo(src.filename,src.date_time)
    for f in ('compress_type','comment','create_system','create_version','extract_version','internal_attr','external_attr'):
        setattr(z,f,getattr(src,f))
    # Fresh valid alignment extra field for stored Android assets.
    if z.compress_type==zipfile.ZIP_STORED and not z.is_dir():
        align=4096 if z.filename.startswith('lib/') and z.filename.endswith('.so') else 4
        n=( -(fout.fp.tell()+30+len(z.filename.encode('utf-8'))+4) ) % align
        z.extra=struct.pack('<HH',0xd935,n) + bytes(n)
    return z

def pack(src,dst,replacement):
    with zipfile.ZipFile(src) as zin, zipfile.ZipFile(dst,'x',allowZip64=False) as zout:
        zout.comment=zin.comment
        for x in zin.infolist():
            if SIG.fullmatch(x.filename): continue
            z=zipinfo(x,zout)
            body=replacement[x.filename].read_bytes() if x.filename in replacement else zin.read(x)
            zout.writestr(z,body,compresslevel=9 if z.compress_type==zipfile.ZIP_DEFLATED else None)
    check(dst.stat().st_size<LIMIT,f'APK {dst.stat().st_size} exceeds target {LIMIT}')
    with zipfile.ZipFile(src) as zin,zipfile.ZipFile(dst) as zout,open(dst,'rb') as raw:
        check(zout.testzip() is None,'ZIP CRC failure')
        expected={x.filename for x in zin.infolist() if not SIG.fullmatch(x.filename)}
        check(set(zout.namelist())==expected and len(expected)==len(zout.namelist()),'APK entries changed unexpectedly')
        for x in zout.infolist():
            body=zout.read(x)
            if x.filename in replacement: check(body==replacement[x.filename].read_bytes(),'Optimized asset mismatch')
            else: check(body==zin.read(x.filename),'Unchanged entry modified: '+x.filename)
            if x.compress_type==zipfile.ZIP_STORED and not x.is_dir():
                raw.seek(x.header_offset+26); nl,el=struct.unpack('<HH',raw.read(4)); off=x.header_offset+30+nl+el
                alignment=4096 if x.filename.startswith('lib/') and x.filename.endswith('.so') else 4
                check(off%alignment==0, 'Unaligned ZIP entry: '+x.filename)
        check(all(x in zout.namelist() for x in VIDEOS),'Missing stories')
    print(f'{dst.name}: {dst.stat().st_size} bytes, unchanged code & APK entries verified',flush=True)

def owner_sign(staging, manifest):
    # The signing key never leaves Ferdowsi. Use the same hash-pinned tools
    # previously used successfully to sign the owner-tested 9.2.0 APKs.
    repo='repos/Parsa-apps/Jazire-Fandoqi'
    release='https://github.com/Parsa-apps/Jazire-Fandoqi/releases/tag/untagged-9ffeee42970f23deb3f3'
    cert='f34f0f6ba20fc3ad188d953c0f4ba85db82cfff1ec2d5c24e3f21281f9eb067b'
    key=Path.home()/'.parsa-signing/jazire/key.properties'
    check(key.is_file(),'Original owner signing configuration missing')
    gh=tool('gh'); java=tool('java')
    q='.[] | select(.draft == true and .html_url == '+json.dumps(release)+') | .id'
    ids=subprocess.check_output([gh,'api','--paginate',repo+'/releases?per_page=100','--jq',q],text=True).split()
    check(len(ids)==1,'Exact private signing draft not found')
    assets=json.loads(subprocess.check_output([gh,'api',repo+'/releases/'+ids[0]+'/assets?per_page=100']))
    with tempfile.TemporaryDirectory(prefix='.sign-tools-',dir=staging.parent) as temp:
        td=Path(temp)
        for name,expected in {'OwnerSign.java':'035816ab1a36a52e0df4b243049c70797be178fefd3797194dffab0aba1719bb','fandoqi-apksigner-35.jar':'00ef9948f843fe395d2440ae3ef41405b8040a6d5d46493bd1902ac0ee6deae7'}.items():
            hits=[a for a in assets if a.get('name')==name and a.get('state')=='uploaded']; check(len(hits)==1,'Exact signing helper absent')
            path=td/name
            with path.open('wb') as f: subprocess.run([gh,'api','-H','Accept: application/octet-stream',repo+'/releases/assets/'+str(hits[0]['id'])],stdout=f,check=True)
            check(sha(path)==expected,'Signing helper checksum mismatch')
        jar=td/'fandoqi-apksigner-35.jar'
        for flavor in INPUT_SHA:
            base='Jazire-Fandoqi-9.2.0-'+flavor
            unsigned=staging/(base+'-COMPACT-UNSIGNED.apk'); signed=staging/(base+'.apk')
            # Run without logging signing credentials or environment variables.
            subprocess.run([java,str(td/'OwnerSign.java'),str(key),str(jar),str(unsigned.resolve()),str(signed.resolve())],check=True,cwd=td)
            report=subprocess.check_output([java,'-jar',str(jar),'verify','--verbose','--print-certs',str(signed.resolve())],text=True,stderr=subprocess.STDOUT)
            (staging/(base+'-signature.txt')).write_text(report)
            digests=re.findall(r'Signer #\d+ certificate SHA-256 digest:\s*([0-9a-fA-F]+)',report)
            check([x.lower() for x in digests]==[cert],'Original signing certificate mismatch')
            check(re.search(r'Verified using v[23] scheme.*:\s*true',report,re.I),'APK modern signing verification failed')
            check(signed.stat().st_size<149_000_000,'Signed package exceeds safe 149MB ceiling')
            with zipfile.ZipFile(unsigned) as a,zipfile.ZipFile(signed) as b:
                ax={i.filename for i in a.infolist() if not SIG.fullmatch(i.filename)}
                bx={i.filename for i in b.infolist() if not SIG.fullmatch(i.filename)}
                check(ax==bx and b.testzip() is None,'Signing unexpectedly changed package entries')
                for name in ax: check(a.read(name)==b.read(name),'Signing changed entry: '+name)
            manifest['packages'][flavor]['signed_size']=signed.stat().st_size
            manifest['packages'][flavor]['signed_sha256']=sha(signed)
            manifest['packages'][flavor]['signer_sha256']=cert
            unsigned.unlink()
            print(f'{flavor}: SIGNED VERIFIED | {signed.stat().st_size} bytes | {sha(signed)}',flush=True)

def main():
    p=argparse.ArgumentParser(); p.add_argument('--input',required=True,type=Path); p.add_argument('--output',required=True,type=Path); p.add_argument('--workers',type=int,default=2); p.add_argument('--video-cache',type=Path); p.add_argument('--rate',type=int,default=190); p.add_argument('--owner-sign',action='store_true'); args=p.parse_args()
    check(1<=args.workers<=4 and 140<=args.rate<=220,'Invalid worker/rate')
    args.input=args.input.resolve(); args.output=args.output.resolve()
    if args.video_cache: args.video_cache=args.video_cache.resolve()
    ff,fp=tool('ffmpeg'),tool('ffprobe')
    inputs={k:args.input/f'Jazire-Fandoqi-9.2.0-{k}.apk' for k in INPUT_SHA}
    for k,path in inputs.items(): check(sha(path)==INPUT_SHA[k],f'{k}: original APK checksum mismatch')
    check(not args.output.exists(), 'Output already exists; choose a fresh directory')
    args.output.parent.mkdir(parents=True,exist_ok=True)
    check(shutil.disk_usage(args.output.parent).free>=900_000_000,'Need at least 900 MB of free space')
    with tempfile.TemporaryDirectory(prefix='.fandoqi-compact-',dir=args.output.parent) as temp:
        work=Path(temp); originals=work/'original'; encoded=work/'encoded'; staging=work/'ready'; originals.mkdir();encoded.mkdir();staging.mkdir()
        replacements={};stats={}
        with zipfile.ZipFile(inputs['BAZAAR']) as a,zipfile.ZipFile(inputs['MYKET']) as b:
            for key in VIDEOS+PNGS:
                x,y=a.read(key),b.read(key); check(x==y,'Store assets differ: '+key)
                path=originals/Path(key).name; path.write_bytes(x)
                dest=encoded/(Path(key).stem+('.mp4' if key in VIDEOS else '.webp')); replacements[key]=dest
        def convert(key):
            src=originals/Path(key).name; dst=replacements[key]
            if key in VIDEOS:
                rec=encode_video(ff,fp,src,dst,args.video_cache/src.name if args.video_cache else None,args.rate)
            else: rec=encode_image(ff,fp,src,dst)
            return key,rec
        with concurrent.futures.ThreadPoolExecutor(max_workers=args.workers) as pool:
            for key,rec in pool.map(convert,PNGS+VIDEOS): stats[key]=rec
        manifest={'source_sha256':INPUT_SHA,'video_rate_kbps':args.rate,'assets':stats,'packages':{}}
        for k,src in inputs.items():
            dst=staging/f'Jazire-Fandoqi-9.2.0-{k}-COMPACT-UNSIGNED.apk';pack(src,dst,replacements)
            manifest['packages'][k]={'size':dst.stat().st_size,'sha256':sha(dst)}
        if args.owner_sign: owner_sign(staging,manifest)
        (staging/'compact-manifest.json').write_text(json.dumps(manifest,indent=2,sort_keys=True)+'\n')
        staging.rename(args.output)
    print(('COMPACT OFFICIALLY SIGNED APKs READY' if args.owner_sign else 'COMPACT UNSIGNED APKs READY')+' | 24 OFFLINE VIDEOS | NO PUBLICATION',flush=True)

if __name__=='__main__':
    try: main()
    except Exception as e: print(f'COMPACT STOPPED: {e}',file=sys.stderr); sys.exit(1)
