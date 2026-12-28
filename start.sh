#!/usr/bin/env bash
set -euo pipefail

SCRIPT_PATH="$(/usr/bin/time -p readlink -f -- "${BASH_SOURCE[0]}")"
PROJECT_DIR="$(/usr/bin/time -p dirname -- "$SCRIPT_PATH")"
cd "$PROJECT_DIR"
PORT="${PORT:-3000}"
export PORT

# This project is dependency-free static HTML. The build step stages its app
# sources into dist so both source and deployment output remain in the project.
/usr/bin/time -p mkdir -p "$PROJECT_DIR/dist"
/usr/bin/time -p cp -a "$PROJECT_DIR/app/." "$PROJECT_DIR/dist/"

metadata_dir="${OPENCODE_WEB_DIR:-/home/runner/work/_temp/omgithub-web}"
/usr/bin/time -p mkdir -p "$metadata_dir"
/usr/bin/time -p node -e 'const fs=require("node:fs"); const path=require("node:path"); const project=process.argv[1]; const dir=path.join(project,"dist"); fs.writeFileSync(process.argv[2], JSON.stringify({project,directory:dir}));' "$PROJECT_DIR" "$metadata_dir/deployment-output.json"

# Keep the static preview alive in the foreground for the controller.
/usr/bin/time -p node -e '
const http = require("node:http");
const fs = require("node:fs");
const path = require("node:path");
const root = path.resolve(process.argv[1]);
const port = Number(process.env.PORT || 3000);
const mime = {".html":"text/html; charset=utf-8", ".css":"text/css", ".js":"application/javascript", ".json":"application/json", ".png":"image/png", ".jpg":"image/jpeg", ".svg":"image/svg+xml"};
http.createServer((req,res) => {
  let requested;
  try { requested = decodeURIComponent(new URL(req.url, "http://localhost").pathname); }
  catch { res.writeHead(400); return res.end("Bad request"); }
  let file = path.resolve(root, "." + requested);
  if (file !== root && !file.startsWith(root + path.sep)) { res.writeHead(403); return res.end("Forbidden"); }
  try {
    if (fs.statSync(file).isDirectory()) file = path.join(file, "index.html");
    const data = fs.readFileSync(file);
    res.writeHead(200, {"Content-Type":mime[path.extname(file)] || "application/octet-stream", "Cache-Control":"no-cache"});
    res.end(data);
  } catch { res.writeHead(404); res.end("Not found"); }
}).listen(port, "0.0.0.0", () => console.log(`Static preview serving ${root} on port ${port}`));
' "$PROJECT_DIR/dist"
