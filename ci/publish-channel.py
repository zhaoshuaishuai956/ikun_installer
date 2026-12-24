"""Stage and verify all assets before changing the public update channel."""
import hashlib
import json
import os
from pathlib import Path
import sys
from urllib.error import HTTPError
from urllib.parse import quote
from urllib.request import Request, urlopen

tag, title, exe, directory = sys.argv[1:]
host = os.environ["HOST_VERSION"]
if tag != {"1847": "latest", "2612": "latest-dc2612"}[host]:
    raise SystemExit("Wrong release channel")
api = "https://api.github.com/repos/" + os.environ["GITHUB_REPOSITORY"]
sha = os.environ["GITHUB_SHA"]
headers = {"Authorization": "Bearer " + os.environ["PAT"], "Accept": "application/vnd.github+json"}


def request(path, method="GET", data=None, optional=False):
    binary = isinstance(data, bytes)
    if data is not None and not binary:
        data = json.dumps(data).encode()
    url = path if binary else api + path
    kind = "application/octet-stream" if binary else "application/json"
    req = Request(url, data=data, method=method, headers={**headers, "Content-Type": kind})
    try:
        with urlopen(req, timeout=180) as response:
            return json.load(response)
    except HTTPError as e:
        if optional and e.code == 404:
            return None
        print(e.code, e.read().decode()[:500])
        raise


manifest = json.loads((Path(directory) / "ikun_resources.json").read_text())
if manifest["host_version"] != int(host) or len(manifest["resources"]) != 34:
    raise SystemExit("Invalid resource set")
previous = request("/releases/tags/" + tag, optional=True)
staging = f"staging-{tag}-{os.environ['GITHUB_RUN_ID']}-{os.environ['GITHUB_RUN_ATTEMPT']}"
draft = request("/releases", "POST", dict(tag_name=staging, target_commitish=sha,
                name=title, body=os.environ["IKUN_BODY"], draft=True, prerelease=False))
upload = draft["upload_url"].split("{")[0]
if not upload.startswith("https://uploads.github.com/"):
    raise SystemExit("Unexpected upload endpoint")
for path in [Path(exe), *sorted(Path(directory).iterdir())]:
    data = path.read_bytes()
    result = request(upload + "?name=" + quote(path.name), "POST", data)
    if (result["state"] != "uploaded" or result["size"] != len(data)
            or result["digest"] != "sha256:" + hashlib.sha256(data).hexdigest()):
        raise SystemExit("Invalid upload: " + path.name)
    print(tag, path.name, result["size"], flush=True)

# Preserve the prior release and its files under a version-specific tag.
ref = request("/git/ref/tags/" + tag, optional=True)
if previous:
    archive = f"{tag}-archive-{previous['id']}"
    old_sha = ref["object"]["sha"]
    if not request("/git/ref/tags/" + archive, optional=True):
        request("/git/refs", "POST", dict(ref="refs/tags/" + archive, sha=old_sha))
    request("/releases/" + str(previous["id"]), "PATCH", dict(tag_name=archive, make_latest="false"))
if request("/git/ref/tags/" + tag, optional=True):
    request("/git/refs/tags/" + tag, "PATCH", dict(sha=sha, force=False))
else:
    request("/git/refs", "POST", dict(ref="refs/tags/" + tag, sha=sha))
release = request("/releases/" + str(draft["id"]), "PATCH",
                  dict(tag_name=tag, target_commitish=sha, draft=False,
                       make_latest="true" if host == "1847" else "false"))
print(release["html_url"])
