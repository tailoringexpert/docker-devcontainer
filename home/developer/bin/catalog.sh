#!/bin/sh
set -e

CONF_DIR="${1:-$HOME/workspace/.vscode}"
echo "using configuration in $CONF_DIR"

if [ ! -f "$CONF_DIR/environment.json" ]; then
    echo "Error: The file environment.json was not found in the $CONF_DIR folder!"
    exit 1
fi

IDM_URL=http://localhost:3000/auth
IDM_REALM=tailoringexpert
IDM_CLIENTID=tailoringexpert
APP_URL=http://devcontainer:8090/api
CATALOG=$(jq -r '.catalog' $CONF_DIR/environment.json)
USERNAME=$(jq -r '.username' $CONF_DIR/environment.json)
PASSWORD=$(jq -r '.password' $CONF_DIR/environment.json)
TENANT=$(jq -r '.tenant' $CONF_DIR/environment.json)

echo "log in user $USERNAME"
TOKEN=$(curl -X POST \
    -k $IDM_URL/realms/$IDM_REALM/protocol/openid-connect/token \
    -H 'Content-Type: application/x-www-form-urlencoded' \
    -d username=$USERNAME \
    -d password=$PASSWORD \
    -d grant_type=password \
    -d client_id=$IDM_CLIENTID)

ACCESS_TOKEN=$(echo $TOKEN | jq -r .access_token)
REFRESH_TOKEN=$(echo $TOKEN | jq -r .refresh_token)

echo "POST $CATALOG"
curl -X POST \
        -k $APP_URL/catalog \
        -d @$CATALOG \
        --header "X-Tenant: $TENANT" \
        --header 'Content-Type: application/json' \
        --header "Authorization: Bearer $ACCESS_TOKEN" \

echo "Logout"
curl -X POST \
    -k $IDM_URL/realms/$IDM_REALM/protocol/openid-connect/logout \
    -H 'Content-Type: application/x-www-form-urlencoded' \
    -d refresh_token=$REFRESH_TOKEN \
    -d client_id=$IDM_CLIENTID
