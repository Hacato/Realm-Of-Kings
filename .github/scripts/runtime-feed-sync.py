"""Publish the exact gameplay tree with an explicit Windows filename compatibility exception."""
import subprocess,json,hashlib,re
DEST='refs/heads/rok-player-runtime-beta'
# Linux engine requests c<ID>.lua. Preserve that canonical script byte-for-byte.
# The differently-cased obsolete alias is retained in main; never emit both onto Windows.
ALIAS=b'C800000062.lua'
CANONICAL=b'c800000062.lua'
def git(*args,input=None):return subprocess.check_output(['git',*args],input=input)
def records(ref):return [r for r in git('ls-tree','-z',ref).split(b'\0') if r]
def selected(ref,normalize=False):
 out=[]
 for r in records(ref):
  meta,n=r.split(b'\t',1)
  if n.endswith(b'.cdb') or n in [b'strings.conf',b'lflist.conf',b'script',b'lflists',b'banlists',b'allowed_cards',b'expansions']:
   if normalize and n==b'script':
    entries=records(ref+':script')
    names={entry.split(b'\t',1)[1] for entry in entries}
    if ALIAS in names and CANONICAL in names:
     entries=[entry for entry in entries if entry.split(b'\t',1)[1]!=ALIAS]
     tree=git('mktree','-z','--missing',input=b'\0'.join(entries)+b'\0').strip()
     r=b'040000 tree '+tree+b'\tscript'
   out.append(r)
 return sorted(out)
def check_paths(tree):
 seen={}
 for p in git('ls-tree','-r','--name-only','-z',tree).split(b'\0'):
  if not p:continue
  key=p.decode('utf-8').casefold()
  if key in seen:raise RuntimeError(f'Unexpected cross-platform filename collision: {seen[key]!r} / {p!r}')
  seen[key]=p
def art_index(ref):
 # Metadata only; preserve every original image in the archive. Stable priority
 # matches the client (.png then .jpg) with case/extension fallbacks.
 ranked={}
 for r in git('ls-tree','-r','-z',ref,'--','pics').split(b'\0'):
  if not r:continue
  meta,path=r.split(b'\t',1)
  m=re.fullmatch(rb'pics/([0-9]+)\.(png|jpg|PNG|JPG|jpeg|JPEG)',path)
  if not m:continue
  if not 0<int(m[1])<=4294967295:continue
  mode,kind,sha=meta.split(b' ')
  if kind!=b'blob':continue
  ident=m[1].decode('ascii')
  rank=[b'png',b'jpg',b'PNG',b'JPG',b'jpeg',b'JPEG'].index(m[2])
  ranked.setdefault(ident,[]).append((rank,path.decode('ascii'),sha.decode('ascii')))
 cards={}
 for ident,entries in ranked.items():
  entries.sort()
  primary=entries[0]
  cards[ident]={'path':primary[1],'blob':primary[2]}
  if len(entries)>1:cards[ident]['alternates']=[{'path':e[1],'blob':e[2]} for e in entries[1:]]
 return dict(sorted(cards.items(),key=lambda e:int(e[0])))
source=git('rev-parse','refs/remotes/origin/main').decode().strip();old=git('rev-parse','refs/remotes/origin/rok-player-runtime-beta').decode().strip();assert git('ls-remote','--heads','origin',DEST).decode().split()[0]==old
wanted=selected(source,normalize=True);assert len(wanted)>=60 and any(r.endswith(b'\tscript') for r in wanted)
assert all(b'\tpics' not in r and b'\tannouncements' not in r for r in wanted)
fingerprint=hashlib.sha256(b'\0'.join(wanted)).hexdigest();existing=selected(old)
cards=art_index(source)
try: old_cards=json.loads(git('show',old+':ROK-ART.json'))['cards']
except (subprocess.CalledProcessError,KeyError,ValueError): old_cards=None
if not cards: print('No numeric JPEG/PNG cards in source tree')
art=(json.dumps({'source_commit':source,'cards':cards},separators=(',',':'))+'\n').encode()
assert len(art)<2*1024*1024, 'Unexpectedly large artwork metadata'
art_sha=git('hash-object','-w','--stdin',input=art).strip()
meta=(json.dumps({'source_commit':source,'runtime_fingerprint':fingerprint,'purpose':'Realm of Kings player runtime; artwork remains in main.','filename_compatibility':'When both variants exist, retain script/c800000062.lua byte-for-byte and omit the obsolete uppercase alias only.'},indent=2)+'\n').encode();sha=git('hash-object','-w','--stdin',input=meta).strip();tree=git('mktree','-z','--missing',input=b'\0'.join(wanted+[b'100644 blob '+sha+b'\tROK-SOURCE.json',b'100644 blob '+art_sha+b'\tROK-ART.json'])+b'\0').strip().decode()
check_paths(tree)
if existing==wanted and old_cards==cards:
 print('EXACT RUNTIME PARITY (canonical filenames)',source,old,len(wanted),fingerprint)
else:
 commit=git('commit-tree',tree,'-p',old,'-m',f'Synchronize canonical player runtime from {source}').strip().decode();assert selected(commit)==wanted;assert git('rev-parse',commit+'^').decode().strip()==old
 subprocess.run(['git','push','origin',f'{commit}:{DEST}'],check=True)
 assert git('ls-remote','--heads','origin',DEST).decode().split()[0]==commit
 print('RUNTIME SYNC PUBLISHED',source,commit,len(wanted),fingerprint,'art index cards',len(cards),'bytes',len(art))
