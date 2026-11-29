#!/bin/sh
# Substitui o rótulo da instância no index.html pelo valor de $INSTANCE_LABEL
set -e
LABEL="${INSTANCE_LABEL:-web-srv-01}"
sed -i "s|const INSTANCE_LABEL = \"[^\"]*\";|const INSTANCE_LABEL = \"${LABEL}\";|" /usr/share/nginx/html/index.html
sed -i "s|id=\"host\">[^<]*<|id=\"host\">${LABEL}<|" /usr/share/nginx/html/index.html
echo "INSTANCE_LABEL definido como: ${LABEL}"
