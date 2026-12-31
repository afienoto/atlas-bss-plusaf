"""Check offline source syntax, local references and content security policy without starting the app."""
import argparse
from base64 import b64encode
from hashlib import sha256
from html.parser import HTMLParser
from pathlib import Path
import re
import subprocess


ROOT = Path(__file__).resolve().parents[2]
HTML = ROOT / "offline/frame-review.html"


class Document(HTMLParser):
    def __init__(self):
        super().__init__()
        self.ids = set()
        self.refs = set()
        self.scripts = []
        self.policies = []
        self.in_script = False

    def handle_starttag(self, tag, attrs):
        fields = dict(attrs)
        if len(fields) != len(attrs):
            raise ValueError(f"Duplicate attributes on {tag}")
        if tag in {"base", "iframe", "embed", "link", "form", "object"}:
            raise ValueError(f"Unexpected {tag}")
        if "id" in fields:
            if fields["id"] in self.ids:
                raise ValueError("Duplicate element ID")
            self.ids.add(fields["id"])
        if tag == "script":
            self.in_script = True
            self.scripts.append("")
        if tag == "meta" and "http-equiv" in fields:
            if fields["http-equiv"].lower() != "content-security-policy":
                raise ValueError("Unexpected HTTP directive")
            self.policies.append(fields["content"])
        for attr, value in attrs:
            if attr.startswith("on") or attr in {"src", "srcset", "action", "poster"}:
                raise ValueError(f"Unexpected inline handler or source on {tag}")
            if attr == "href":
                if not value.startswith("#"):
                    raise ValueError("External link")
                self.refs.add(value[1:])
            if attr in {"for", "aria-labelledby", "aria-describedby"}:
                self.refs.update(value.split())

    def handle_endtag(self, tag):
        if tag == "script":
            self.in_script = False

    def handle_data(self, data):
        if self.in_script:
            self.scripts[-1] += data

    def hashes(self):
        return " ".join("'sha256-" + b64encode(sha256(s.encode()).digest()).decode() + "'" for s in self.scripts)

    def verify(self):
        if len(self.scripts) != 2 or len(self.policies) != 1:
            raise ValueError("Expected one policy, one worker source and one controller")
        desired = {
            "default-src": "'none'", "connect-src": "'none'", "base-uri": "'none'", "form-action": "'none'",
            "media-src": "blob:", "worker-src": "blob:", "style-src": "'unsafe-inline'",
            "script-src": self.hashes(), "img-src": "data:",
        }
        directives = [s.strip().split(" ", 1) for s in self.policies[0].split(";")]
        if len(directives) != len(desired) or dict(directives) != desired:
            raise ValueError("Review script changes and run check_sources.py --hashes to compare the policy")
        for source in self.scripts:
            self.refs.update(re.findall(r"\$\('([^']+)'\)", source))
            if re.search(r"\b(fetch|WebSocket|XMLHttpRequest|sendBeacon|localStorage|indexedDB|innerHTML|eval)\b", source):
                raise ValueError("Review new network, storage or scripting APIs")
            subprocess.run(["node", "--check", "--input-type=commonjs"], input=source.encode(), check=True, timeout=15)
        if self.refs - self.ids:
            raise ValueError("Missing IDs " + ", ".join(sorted(self.refs - self.ids)))


def check_private_paths():
    if not (ROOT / ".git").exists():
        return  # A downloaded source archive has no Git index.
    names = {
        "priv/session.json", "recording.MP4", "camera.Mov", "offline/copy.mp4",
        "notes.LOG", "sessions.TsV", "plusaf-timing (1).json", "my.local.JSON",
        "copy.report.backup.json", "offline/.plusaf-partial",
    }
    published = {"docs/red-hive-21.report.json", "offline/frame-review.html"}
    result = subprocess.run(
        ["git", "check-ignore", "--no-index", "--stdin"], cwd=ROOT,
        input="\n".join(sorted(names | published)) + "\n",
        text=True, capture_output=True, timeout=10, check=True,
    )
    if set(result.stdout.splitlines()) != names:
        raise ValueError("Private files and public assets must have different Git ignore rules")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--hashes", action="store_true", help="Print reviewed inline source hashes only")
    args = parser.parse_args()
    document = Document()
    document.feed(HTML.read_text(encoding="utf-8"))
    document.close()
    if args.hashes:
        print(document.hashes())
        return
    document.verify()
    check_private_paths()
    scripts = sorted((ROOT / "offline").rglob("*.py")) + sorted(Path(__file__).parent.glob("*.py"))
    for path in scripts:
        compile(path.read_bytes(), path.name, "exec")
    print(f"Checked {len(scripts)} Python files, two inline scripts, page references and security policy")


if __name__ == "__main__":
    main()
