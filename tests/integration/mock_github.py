#!/usr/bin/env python3
"""Minimal fake of the GitHub REST endpoints the labeler uses.

Serves PR 42 (30 additions, 5 deletions, stale label size/xs) and records every
request as "METHOD PATH [BODY]" lines in the file given as argv[2].
"""
import json
import sys
from http.server import BaseHTTPRequestHandler, HTTPServer

PORT = int(sys.argv[1])
LOG = sys.argv[2]
PREFIX = "/repos/acme/widgets"

PULL = {"additions": 30, "deletions": 5, "labels": [{"name": "size/xs"}, {"name": "bug"}]}


class Handler(BaseHTTPRequestHandler):
    def _reply(self, status, payload):
        data = json.dumps(payload).encode()
        self.send_response(status)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(data)))
        self.end_headers()
        self.wfile.write(data)

    def _handle(self):
        length = int(self.headers.get("Content-Length") or 0)
        body = self.rfile.read(length).decode() if length else ""
        with open(LOG, "a") as log:
            log.write(f"{self.command} {self.path} {body}".rstrip() + "\n")

        path = self.path.split("?")[0]
        if self.command == "GET" and path == f"{PREFIX}/pulls/42":
            return self._reply(200, PULL)
        if self.command == "GET" and path == f"{PREFIX}/issues/42/labels":
            return self._reply(200, PULL["labels"])
        if self.command == "POST" and path == f"{PREFIX}/issues/42/labels":
            return self._reply(200, [])
        if self.command == "DELETE" and path.startswith(f"{PREFIX}/issues/42/labels/"):
            return self._reply(200, [])
        self._reply(404, {"message": "Not Found"})

    do_GET = do_POST = do_DELETE = _handle

    def log_message(self, *args):
        pass


HTTPServer(("0.0.0.0", PORT), Handler).serve_forever()
