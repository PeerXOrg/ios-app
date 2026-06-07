#!/usr/bin/env python3
"""Print the marketing version to build: reuse the latest while its train is open, else create the next."""
import base64
import json
import os
import sys
import time
import urllib.error
import urllib.request

import jwt

API = "https://api.appstoreconnect.apple.com"

# States in which the version is released, so its train rejects new builds.
CLOSED_STATES = {
    "READY_FOR_SALE",
    "PENDING_DEVELOPER_RELEASE",
    "PENDING_APPLE_RELEASE",
    "PROCESSING_FOR_APP_STORE",
    "REPLACED_WITH_NEW_VERSION",
    "REMOVED_FROM_SALE",
    "DEVELOPER_REMOVED_FROM_SALE",
}


def log(msg):
    print(msg, file=sys.stderr)


def die(msg):
    log(msg)
    sys.exit(1)


def make_token():
    key = base64.b64decode(os.environ["ASC_API_KEY_P8"]).decode()
    now = int(time.time())
    return jwt.encode(
        {
            "iss": os.environ["ASC_ISSUER_ID"],
            "iat": now,
            "exp": now + 600,
            "aud": "appstoreconnect-v1",
        },
        key,
        algorithm="ES256",
        headers={"kid": os.environ["ASC_KEY_ID"], "typ": "JWT"},
    )


BEARER = "Bearer " + make_token()


def api(method, path, body=None):
    data = json.dumps(body).encode() if body is not None else None
    req = urllib.request.Request(API + path, data=data, method=method)
    req.add_header("Authorization", BEARER)
    if data is not None:
        req.add_header("Content-Type", "application/json")
    try:
        with urllib.request.urlopen(req) as resp:
            return json.loads(resp.read() or b"{}")
    except urllib.error.HTTPError as err:
        die(f"ASC {method} {path} -> {err.code}: {err.read().decode()}")


def parts(version):
    return [int(x) for x in version.split(".")]


def bump(version):
    p = (parts(version) + [0, 0, 0])[:3]
    p[2] += 1
    return ".".join(str(x) for x in p)


def state_of(version):
    a = version["attributes"]
    return a.get("appStoreState") or a.get("appVersionState") or a.get("state") or ""


def main():
    bundle_id = os.environ["BUNDLE_ID"]
    apps = api("GET", f"/v1/apps?filter[bundleId]={bundle_id}&limit=1").get("data", [])
    if not apps:
        die(f"no app for bundleId {bundle_id}")
    app_id = apps[0]["id"]

    versions = api(
        "GET", f"/v1/apps/{app_id}/appStoreVersions?filter[platform]=IOS&limit=200"
    ).get("data", [])
    if not versions:
        die("no appStoreVersions found")

    latest = max(versions, key=lambda v: parts(v["attributes"]["versionString"]))
    current = latest["attributes"]["versionString"]
    state = state_of(latest)
    log(f"latest {current} ({state})")

    if state not in CLOSED_STATES:
        log(f"train {current} open, reusing")
        print(current)
        return

    existing = {v["attributes"]["versionString"] for v in versions}
    target = bump(current)
    while target in existing:
        target = bump(target)

    log(f"train {current} closed, creating {target}")
    api(
        "POST",
        "/v1/appStoreVersions",
        {
            "data": {
                "type": "appStoreVersions",
                "attributes": {"platform": "IOS", "versionString": target},
                "relationships": {"app": {"data": {"type": "apps", "id": app_id}}},
            }
        },
    )
    print(target)


if __name__ == "__main__":
    main()
