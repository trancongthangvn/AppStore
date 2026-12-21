#!/usr/bin/env python3
"""Sau khi upload: chờ build VALID, thêm vào nhóm External Testing (link công khai) và gửi duyệt beta.
Usage: ASC_KEY_ID=.. ASC_ISSUER_ID=.. python3 -I scripts/tf-external.py <build> [--no-wait]
"""
import os, sys, time, json, base64, subprocess, urllib.request, urllib.error

BUNDLE = "appstore.people.vn"
build_no = sys.argv[1]
wait = "--no-wait" not in sys.argv

def token():
    kid, iss = os.environ["ASC_KEY_ID"], os.environ["ASC_ISSUER_ID"]
    key = os.path.expanduser(f"~/.appstoreconnect/private_keys/AuthKey_{kid}.p8")
    b = lambda x: base64.urlsafe_b64encode(x).rstrip(b"=")
    h = b(json.dumps({"alg": "ES256", "kid": kid, "typ": "JWT"}).encode())
    p = b(json.dumps({"iss": iss, "exp": int(time.time()) + 1100, "aud": "appstoreconnect-v1"}).encode())
    sig = subprocess.run(["openssl", "dgst", "-sha256", "-sign", key], input=h + b"." + p, capture_output=True, check=True).stdout
    i = 2 if sig[1] < 0x80 else 3
    rl = sig[i + 1]; r = sig[i + 2:i + 2 + rl]; j = i + 2 + rl; sl = sig[j + 1]; s = sig[j + 2:j + 2 + sl]
    raw = r.lstrip(b"\0").rjust(32, b"\0") + s.lstrip(b"\0").rjust(32, b"\0")
    return (h + b"." + p + b"." + b(raw)).decode()

TOKEN = token()

def api(method, path, body=None):
    req = urllib.request.Request("https://api.appstoreconnect.apple.com" + path, method=method,
        headers={"Authorization": "Bearer " + TOKEN, "Content-Type": "application/json"},
        data=json.dumps(body).encode() if body else None)
    try:
        raw = urllib.request.urlopen(req).read()
        return json.loads(raw) if raw else {}
    except urllib.error.HTTPError as e:
        return {"HTTP": e.code, "err": (json.loads(e.read() or b"{}").get("errors") or [{}])[0].get("detail", "")}

app = api("GET", f"/v1/apps?filter[bundleId]={BUNDLE}")["data"][0]["id"]

build = None
deadline = time.time() + (1500 if wait else 0)
while True:
    d = api("GET", f"/v1/builds?filter[app]={app}&filter[version]={build_no}&limit=1").get("data", [])
    if d and d[0]["attributes"]["processingState"] == "VALID":
        build = d[0]["id"]; break
    if time.time() > deadline:
        sys.exit(f"Build {build_no} chưa VALID (đang xử lý). Chạy lại: python3 -I scripts/tf-external.py {build_no}")
    time.sleep(20)

groups = api("GET", f"/v1/apps/{app}/betaGroups")["data"]
ext = next((g for g in groups if not g["attributes"]["isInternalGroup"] and g["attributes"].get("publicLinkEnabled")), None)
if not ext:
    sys.exit("Không có nhóm External có link công khai. Tạo nhóm trong TestFlight trước.")

r = api("POST", f"/v1/betaGroups/{ext['id']}/relationships/builds", {"data": [{"type": "builds", "id": build}]})
print("add build:", r.get("err") or "ok")

state = api("GET", f"/v1/builds/{build}/buildBetaDetail")["data"]["attributes"]["externalBuildState"]
if state == "READY_FOR_BETA_SUBMISSION":
    r = api("POST", "/v1/betaAppReviewSubmissions", {"data": {"type": "betaAppReviewSubmissions",
        "relationships": {"build": {"data": {"type": "builds", "id": build}}}}})
    print("submit beta review:", r.get("err") or "ok")
    state = api("GET", f"/v1/builds/{build}/buildBetaDetail")["data"]["attributes"]["externalBuildState"]
print(f"Build {build_no} external state: {state}")
print("Link công khai:", ext["attributes"].get("publicLink"))
