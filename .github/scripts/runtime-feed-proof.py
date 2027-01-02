import subprocess,json,os,hashlib
SOURCE='8798dae0598eb1a6b78bc54005f2d81aec934ebf'
DEST='refs/heads/rok-player-runtime-beta'
def git(*args,input=None):return subprocess.check_output(['git',*args],input=input)
assert git('rev-parse','FETCH_HEAD').decode().strip()==SOURCE
src=git('ls-tree','-z',SOURCE).split(b'\0');selected=[];exclude=[]
for record in src:
 if not record:continue
 meta,name=record.split(b'\t',1)
 if name.endswith(b'.cdb') or name in [b'strings.conf',b'lflist.conf',b'script',b'lflists',b'banlists',b'allowed_cards',b'expansions']:
  selected.append(record)
 else:exclude.append(name.decode())
assert any(x.endswith(b'\tscript') for x in selected)
assert b'pics' not in [x.split(b'\t')[1] for x in selected]
assert b'announcements' not in [x.split(b'\t')[1] for x in selected]
source_meta=(json.dumps({'source_commit':SOURCE,'purpose':'Isolated proof of exact runtime data; existing main is unchanged.'},indent=2)+'\n').encode()
sha=git('hash-object','-w','--stdin',input=source_meta).strip();selected.append(b'100644 blob '+sha+b'\tROK-SOURCE.json')
tree=git('mktree','-z','--missing',input=b'\0'.join(selected)+b'\0').strip().decode()
# Orphan commit: no main history, so the test clone receives only runtime files.
commit=git('commit-tree',tree,'-m','Exact lightweight Realm of Kings runtime proof').strip().decode()
original={x.split(b'\t')[1]:x.split(b'\t')[0] for x in src if x};new={x.split(b'\t')[1]:x.split(b'\t')[0] for x in git('ls-tree','-z',commit).split(b'\0') if x}
assert all(new[p]==original[p] for p in new if p!=b'ROK-SOURCE.json')
assert len(new)==len(selected);assert git('rev-list','--count',commit).strip()==b'1'
print('SOURCE',SOURCE,'SELECTED TOP LEVEL',len(selected),'EXCLUDED',exclude,'RUNTIME',commit,'TREE',tree,flush=True)
# Ref is new and non-force; never overwrite a pre-existing beta.
assert not git('ls-remote','--heads','origin',DEST).strip(), 'beta ref already exists; verify before any further changes'
subprocess.run(['git','push','origin',f'{commit}:{DEST}'],check=True)
assert git('ls-remote','--heads','origin',DEST).decode().split()[0]==commit
print('RUNTIME BETA PROOF PUBLISHED',commit,flush=True)
