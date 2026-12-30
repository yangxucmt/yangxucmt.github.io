"""Add aggregate counting to the Pages build only."""
import json
import os
from pathlib import Path
import re

endpoint = os.environ.get("VIEW_ENDPOINT", "")
if not endpoint:
    print("Page counts disabled")
    raise SystemExit
if not re.fullmatch(r"https://script\.google\.com/macros/s/[\w-]+/exec", endpoint):
    raise ValueError("Expected a Google Apps Script web app URL")

site = Path("_site")
for page in site.rglob("*.html"):
    path = page.relative_to(site).as_posix()
    if path.startswith("notes/") and not path.endswith("/index.html"):
        key = path
    elif path.startswith("blog/posts/"):
        key = path
    else:
        key = "other"
    if not re.fullmatch(r"[\w./ -]+", key):
        raise ValueError(f"Use simple slugs for notes and posts: {path}")
    script = f"""<script>
if (location.protocol === "https:" && !["localhost","127.0.0.1","[::1]"].includes(location.hostname)) {{
  fetch("{endpoint}", {{
    method: "POST", body: {json.dumps(key)}, mode: "no-cors",
    credentials: "omit", referrerPolicy: "no-referrer", keepalive: true
  }}).catch(() => {{}});
}}
</script>"""
    html = page.read_text()
    page.write_text(html.replace("</body>", script + "</body>"))
