"""Exercise pam_faillock against private fixtures, never system authentication."""
from pathlib import Path
import subprocess, tempfile, time, shlex, os
if os.geteuid() == 0:
    raise SystemExit("Run this isolated fixture test as your normal user, never with sudo.")
repo = Path(__file__).resolve().parents[2]
source = repo/'dotfiles/sddm/pam'
work = Path(tempfile.mkdtemp(prefix='sddm-pam-check-'))
probe = work/'pam-probe'
subprocess.run(['cc', '-Wall', '-Wextra', '-Werror', '-o', str(probe),
                str(Path(__file__).with_name('pam_probe.c')), '-lpam'], check=True)
confdir=work/'pam.d'; confdir.mkdir()
tally=work/'tally'; tally.mkdir()
other_tally=work/'other-tally';other_tally.mkdir()
policy=work/'policy.conf'
original=(source/'faillock-sddm.conf').read_text()
policy.write_text(original.replace('/var/lib/sddm-faillock',str(tally)))
other_policy=work/'other-policy.conf'
other_policy.write_text(original.replace('/var/lib/sddm-faillock',str(other_tally)))
checks=0
def check(ok,label):
    global checks
    assert ok,label
    checks+=1
    print('PASS '+label,flush=True)
def auth_lines(path):
    result=[]
    for line in Path(path).read_text().splitlines():
        if line.startswith(('auth ', 'auth\t', '-auth ', '-auth\t')):
            result.append(shlex.split(line))
    return result
expected=auth_lines('/etc/pam.d/system-login')
expanded=[]
for row in expected:
    if row==['auth','include','system-auth']: expanded.extend(auth_lines('/etc/pam.d/system-auth'))
    else: expanded.append(row)
actual=[[x for x in row if not x.startswith('conf=')] for row in auth_lines(source/'sddm-auth-local')]
check(actual==expanded,'isolated auth stack preserves installed Arch auth controls and jumps')
copy=work/'sddm';copy.write_text(Path('/etc/pam.d/sddm').read_text())
r=subprocess.run(['patch',str(copy),str(source/'sddm-auth.patch')],capture_output=True,text=True)
check(r.returncode==0,'patch applies to a disposable copy of installed sddm')
check(copy.read_text().replace('auth        include     sddm-auth-local','auth        include     system-login')==Path('/etc/pam.d/sddm').read_text(),'only sddm auth include changes; account/password/session and keyrings preserved')
check('deny = 5' in original and 'fail_interval = 900' in original and 'unlock_time = 900' in original,'proposed policy has 5 failures, 900-second window and lock')
for service,outcome,config in [('fail','pam_deny.so',policy),('success','pam_permit.so',policy),('other','pam_permit.so',other_policy)]:
    (confdir/service).write_text(f'''auth required /usr/lib/security/pam_faillock.so preauth conf={config}
auth [success=1 default=bad] /usr/lib/security/{outcome}
auth [default=die] /usr/lib/security/pam_faillock.so authfail conf={config}
auth required /usr/lib/security/pam_faillock.so authsucc conf={config}
''')
(confdir/'precheck').write_text(f'''auth required /usr/lib/security/pam_faillock.so preauth conf={policy}
auth required /usr/lib/security/pam_permit.so
''')
def run(service):
    r=subprocess.run([str(probe),str(confdir),service],capture_output=True,text=True)
    if r.returncode not in (0,1): raise RuntimeError(r.stdout+r.stderr)
    result = int(r.stdout.strip().rsplit(': ', 1)[-1])
    if result not in (0, 7):
        raise RuntimeError(f"Unexpected PAM result {result}; use an unrestricted normal-user terminal, not sudo: {r.stdout}")
    return result == 0
for attempt in range(1,5):
    check(not run('fail'),f'failure {attempt} rejected by isolated PAM fixture')
    check(run('precheck'),f'account remains eligible after {attempt} failures')
check(run('success'),'successful authentication clears fewer-than-five failures')
for attempt in range(1,5):
    check(not run('fail'),f'new failure {attempt} recorded after successful reset')
check(run('precheck'),'four new failures do not lock account')
check(not run('fail'),'fifth consecutive failure rejected')
check(not run('precheck'),'fifth failure locks account')
check(not run('success'),'correct-credential fixture is denied while locked')
check(run('other'),'independent tally remains usable while SDDM tally is locked')
policy.write_text(policy.read_text().replace('unlock_time = 900','unlock_time = 1'))
time.sleep(2.1)
check(run('success'),'lock expires using shortened one-second fixture policy')
print(f'COMPLETE {checks} assertions; isolated files: {work}; no system policy or live tally changed',flush=True)
