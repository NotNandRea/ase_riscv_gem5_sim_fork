# mostly inspired by desktop/base

events {
  worker_connections 256;
}

daemon off;

http {
  server {
    include /etc/nginx/mime.types;

    listen ${CROWNLABS_LISTEN_PORT};

    # ASE-Studio
    location / {
      proxy_pass http://127.0.0.1:8000/;
      proxy_read_timeout 3600s;
      # Submissions send the attachments
      client_max_body_size 200M;


      # Adds overlay-fixes.js after studio.js in the page sent to the browser (so the original frontend stays untouched)
      sub_filter '</body>' '<script src="./overlay-fixes.js"></script></body>';

      # sub_filter acts only on HTML by default, now also on JavaScript
      sub_filter_types text/javascript application/javascript;
      # make the ase calls relative and not absolute
      sub_filter 'await fetch(url, options)' 'await fetch("." + url, options)';
    }

    # ASE Studio does not have overlay-fixes.js, so nginx serves it
    location /overlay-fixes.js {
      root /index;
    }

    # File Browser, it knows its base URL (--baseurl), so the full path is passed on
    # The base full path is embedded because crownlabs does a rewrite of the url
    location /files {
      proxy_pass http://127.0.0.1:8081${CROWNLABS_BASE_PATH}/files;
      client_max_body_size 200M;
    }

  }
}