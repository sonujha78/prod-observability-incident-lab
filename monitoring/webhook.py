import json
from http.server import BaseHTTPRequestHandler, HTTPServer


class Handler(BaseHTTPRequestHandler):
    def do_POST(self):
        body = json.loads(self.rfile.read(int(self.headers["Content-Length"])))
        for a in body["alerts"]:
            labels = a["labels"]
            print(f'[{a["status"].upper()}] {labels["alertname"]} severity={labels.get("severity")} '
                  f'target={labels.get("name") or labels.get("instance", "-")}', flush=True)
        self.send_response(200)
        self.end_headers()

    def log_message(self, *args):
        pass


HTTPServer(("0.0.0.0", 5000), Handler).serve_forever()
