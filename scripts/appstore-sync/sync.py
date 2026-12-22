#!/usr/bin/env python3
"""Bổ sung mã mở app (bundle ID) và app thật cần ẩn cho Custom App mà banklive đã đẩy sang trang quản trị.

banklive -> quản trị đã tự đồng bộ tên, logo, link TF. Máy này chỉ điền 2 trường còn thiếu: urlScheme, trackId.
Chạy trên Mac giữ khóa App Store Connect (khóa không rời máy), mỗi 10 phút bằng launchd.
  sync.py           ghi thay đổi
  sync.py --thu     chỉ in ra sẽ đổi gì
"""
import base64, json, os, subprocess, sys, time, urllib.request

HOME = os.path.expanduser('~/.alodev/appstore-sync')
# Ngân hàng chưa có Custom App nào mang sẵn trackId: tên app -> app thật bị thay. Ngân hàng mới thì thêm 1 dòng.
REAL_APPS = [(r'\bMSB\b', 6740115468), (r'nam\s?a\s?bank', 1456997296), (r'\bSHB\b', 1661457183)]

# Chạy trên máy chủ. db.json được trang quản trị giữ trong bộ nhớ nên đổi xong phải khởi động lại.
REMOTE = r'''
import json, os, re, subprocess, sys
schemes, real, dry = json.loads(sys.argv[1])
path = '/root/appstore-admin/data/db.json'
data = json.load(open(path))
rows = [a for a in data['apps'] if a['status'] == 'published']
used = {a['trackId'] for a in rows if a.get('trackId')}
changes = []
for a in sorted(rows, key=lambda a: a['order']):
    scheme = schemes.get(a['testflightJoin'])
    if scheme and a.get('urlScheme') != scheme:
        a['urlScheme'] = scheme; changes.append(a['name'] + ': urlScheme=' + scheme)
    tid = next((t for p, t in real if re.search(p, a['name'], re.I)), None)
    if tid and not a.get('trackId') and tid not in used:
        a['trackId'] = tid; used.add(tid); changes.append(a['name'] + ': trackId=' + str(tid))
if changes and not dry:
    tmp = path + '.sync.tmp'
    json.dump(data, open(tmp, 'w'), ensure_ascii=False, indent=2)
    os.replace(tmp, path)
    subprocess.run(['pm2', 'restart', 'appstore-admin'], check=True, stdout=subprocess.DEVNULL)
print('\n'.join(changes))
'''


def b64(x):
    return base64.urlsafe_b64encode(x).rstrip(b'=')


def token():
    env = dict(l.strip().split('=', 1) for l in open(f'{HOME}/asc.env') if '=' in l)
    kid = env['ASC_KEY_ID']
    msg = b64(json.dumps({'alg': 'ES256', 'kid': kid, 'typ': 'JWT'}).encode()) + b'.' + b64(json.dumps(
        {'iss': env['ASC_ISSUER_ID'], 'exp': int(time.time()) + 900, 'aud': 'appstoreconnect-v1'}).encode())
    der = subprocess.run(['openssl', 'dgst', '-sha256', '-sign', os.path.expanduser(
        f'~/.appstoreconnect/private_keys/AuthKey_{kid}.p8')], input=msg, capture_output=True, check=True).stdout
    i = 2 + (der[1] & 0x7f) if der[1] & 0x80 else 2
    n = der[i + 1]
    r, s = der[i + 2:i + 2 + n], der[i + 4 + n:]
    return (msg + b'.' + b64(r.lstrip(b'\0').rjust(32, b'\0') + s.lstrip(b'\0').rjust(32, b'\0'))).decode()


def tf_schemes():
    auth = {'Authorization': 'Bearer ' + token()}
    def get(path):
        req = urllib.request.Request('https://api.appstoreconnect.apple.com' + path, headers=auth)
        return json.load(urllib.request.urlopen(req, timeout=30))['data']
    found = {}
    for app in get('/v1/apps?limit=200'):
        for group in get(f"/v1/apps/{app['id']}/betaGroups?limit=50"):
            link = group['attributes'].get('publicLink')
            if link:
                found[link.rstrip('/').split('/')[-1]] = app['attributes']['bundleId']
    return found


def main():
    dry = '--thu' in sys.argv
    arg = json.dumps([tf_schemes(), REAL_APPS, dry])
    quoted = "'" + arg.replace("'", "'\\''") + "'"
    out = subprocess.run(['ssh', '-o', 'BatchMode=yes', '-o', 'ConnectTimeout=15', 'sing1', 'python3 - ' + quoted],
                         input=REMOTE, capture_output=True, text=True, check=True, timeout=120).stdout.strip()
    if out:
        print(time.strftime('%F %T'), 'THU' if dry else 'DA GHI')
        print(out)


if __name__ == '__main__':
    main()
