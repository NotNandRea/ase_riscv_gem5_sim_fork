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
    location ${CROWNLABS_BASE_PATH}/ase/ {
      proxy_pass http://127.0.0.1:8000/;
      proxy_read_timeout 3600s;
      # Submissions send the attachments
      client_max_body_size 200M;
    }

    # Choice page
    location ${CROWNLABS_BASE_PATH}/ {
      alias /index/;
    }

    # Relative redirects
    absolute_redirect off;
    # The base path without the trailing slash (readiness probe) goes to the choice page
    rewrite ^${CROWNLABS_BASE_PATH}$ ${CROWNLABS_BASE_PATH}/ permanent;
  }
}