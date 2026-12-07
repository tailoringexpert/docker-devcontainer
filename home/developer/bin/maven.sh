#!/usr/bin/env bash
set -euo pipefail

CONF_DIR="${1:-$HOME/workspace/.vscode}"
echo "using configuration in $CONF_DIR"
ENVIRONMENT_FILE="$CONF_DIR/environment.json"

if [ ! -f "$ENVIRONMENT_FILE" ]; then
    echo "Error: The file environment.json was not found in the $CONF_DIR folder!"
    exit 1
fi

TARGET_FILE="$HOME/.m2/settings.xml.tmp"

# 1. Servers auslesen und in XML formatieren (inkl. XML-Escaping via @html)
SERVERS_XML=$(jq -r '
  .maven.servers[]? | 
  "        <server>\n" +
  "            <id>\(.id | @html)</id>\n" +
  "            <username>\(.username | @html)</username>\n" +
  "            <password>\(.password | @html)</password>\n" +
  "        </server>"
' "$ENVIRONMENT_FILE")

# 2. Profiles inkl. dynamischer Properties auslesen und in XML formatieren
PROFILES_XML=$(jq -r '
  .maven.profiles[]? |
  "        <profile>\n" +
  "            <id>\(.id | @html)</id>\n" +
  (if .activeByDefault != null then
  "            <activation>\n" +
  "                <activeByDefault>\(.activeByDefault)</activeByDefault>\n" +
  "            </activation>\n"
  else "" end) +
  "            <properties>\n" +
  ([.properties // {} | to_entries[] | "                <\(.key)>\(.value | tostring | @html)</\(.key)>"] | join("\n")) + "\n" +
  "            </properties>\n" +
  "        </profile>"
' "$ENVIRONMENT_FILE")

# 3. Vollständige settings.xml schreiben
mkdir -p "$(dirname "$TARGET_FILE")"

cat <<EOF > "$TARGET_FILE"
<settings xmlns="http://apache.org"
          xmlns:xsi="http://w3.org"
          xsi:schemaLocation="http://apache.org https://apache.org">
    <servers>
${SERVERS_XML}
    </servers>

    <profiles>
${PROFILES_XML}
    </profiles>
</settings>
EOF

chmod 600 "$TARGET_FILE"
