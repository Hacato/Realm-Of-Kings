"""Publish only the exact gameplay tree of current main to the existing orphan beta feed."""
import subprocess,json,hashlib,os
DEST='refs/heads/rok-player-runtime-beta'
def git(*args,input=None):return subprocess.check_output(['git',*args],input=input)
def records(ref):return [r for r in git('ls-tree','-z',ref).split(b'\0') if r]
def selected(ref):
 out=[]
 for r in records(ref):
  meta,n=r.split(b'\t',1)
  if n.endswith(b'.cdb') or n in [b'strings.conf',b'lflist.conf',b'script',b'lflists',b'banlists',b'allowed_cards',b'expansions']:out.append(r)
 return sorted(out)
source=git('rev-parse','refs/remotes/origin/main').decode().strip();old=git('rev-parse','refs/remotes/origin/rok-player-runtime-beta').decode().strip();assert git('ls-remote','--heads','origin',DEST).decode().split()[0]==old
wanted=selected(source);assert len(wanted)>=60 and any(r.endswith(b'\tscript') for r in wanted)
assert all(b'\tpics' not in r and b'\tannouncements' not in r for r in wanted)
fingerprint=hashlib.sha256(b'\0'.join(wanted)).hexdigest();existing=selected(old)
if existing==wanted:
 print('EXACT RUNTIME PARITY',source,old,len(wanted),fingerprint)
 # Runtime may be identical across art-only source commits; no extra commit needed.
else:
 meta=(json.dumps({'source_commit':source,'runtime_fingerprint':fingerprint,'purpose':'Exact Realm of Kings player runtime; artwork remains in main.'},indent=2)+'\n').encode();sha=git('hash-object','-w','--stdin',input=meta).strip();tree=git('mktree','-z','--missing',input=b'\0'.join(wanted+[b'100644 blob '+sha+b'\tROK-SOURCE.json'])+b'\0').strip().decode();commit=git('commit-tree',tree,'-p',old,'-m',f'Synchronize exact player runtime from {source}').strip().decode();assert selected(commit)==wanted;assert git('rev-parse',commit+'^').decode().strip()==old
 # No force; a concurrent update rejects rather than rolling the feed backward.
 subprocess.run(['git','push','origin',f'{commit}:{DEST}'],check=True)
 assert git('ls-remote','--heads','origin',DEST).decode().split()[0]==commit
 print('RUNTIME SYNC PUBLISHED',source,commit,len(wanted),fingerprint)
