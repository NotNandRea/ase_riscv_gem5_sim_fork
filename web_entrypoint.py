from http.server import ThreadingHTTPServer

from ase_studio.backend import Handler, require_startup_repositories

# Internal port to talk with nginx
PORT = 8000


class CrownLabsHandler(Handler):
    def parse_request(self):
        # if the request is not valid return false
        if not super().parse_request():
            return False
        # Updates come only with a new image so I hide the Update button overriding the update-status endpoint
        if self.path.startswith("/api/update-status"):
            self.send_error(404)
            return False
        return True


require_startup_repositories()

# Listen only inside the container so requests arrive from nginx
server = ThreadingHTTPServer(("127.0.0.1", PORT), CrownLabsHandler)

print(f"ASE Studio Web listening on port {PORT}")
server.serve_forever()