"""Temporary loopback-only preview of just the self-contained project reader, for CLI testing."""
from pathlib import Path
from http.server import BaseHTTPRequestHandler, HTTPServer
import time,secrets
root=Path(__file__).resolve().parents[1]
url='/'+secrets.token_hex(16)
class Preview(BaseHTTPRequestHandler):
    def do_GET(self):
        if self.path=='/favicon.ico':
            self.send_response(204)
            self.end_headers()
            return
        if self.path!=url:
            self.send_error(404)
            return
        page=(root/'canon'/'八卷关系与证据.html').read_bytes()
        self.send_response(200)
        self.send_header('Content-Type','text/html; charset=utf-8')
        self.send_header('Cache-Control','no-store')
        self.send_header('Referrer-Policy','no-referrer')
        self.send_header('Content-Length',str(len(page)))
        self.end_headers()
        self.wfile.write(page)
        self.server.served+=1
    def log_message(self,fmt,*args):pass
with HTTPServer(('127.0.0.1',0),Preview) as httpd:
    httpd.served=0
    httpd.timeout=.5
    print('http://127.0.0.1:'+str(httpd.server_address[1])+url,flush=True)
    limit=time.monotonic()+100
    while httpd.served<1 and time.monotonic()<limit:httpd.handle_request()
    print('closed',httpd.served)

