import os
from http.server import ThreadingHTTPServer

from ase_studio.backend import Handler, require_startup_repositories

PORT = int(os.environ.get("CROWNLABS_LISTEN_PORT", "80"))
BASE_PATH = os.environ.get("CROWNLABS_BASE_PATH", "")


class CrownLabsHandler(Handler):
    def parse_request(self):
        # if the request is not valid return false
        if not super().parse_request():
            return False
        # Remove the base path so ASE Studio sees its usual paths
        self.path = self.path.removeprefix(BASE_PATH)
        # Updates come only with a new image so I hide the Update button overriding the update-status endpoint
        if self.path.startswith("/api/update-status"):
            self.send_error(404)
            return False
        return True


require_startup_repositories()

server = ThreadingHTTPServer(("0.0.0.0", PORT), CrownLabsHandler)

print(f"ASE Studio Web listening on port {PORT}")
server.serve_forever()