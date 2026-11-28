#!/usr/bin/env sh
set -e

DATA_DIR="${DISMESH_DATA_DIR:-/app/data}"
CONFIG_FILE="$DATA_DIR/config.json"

mkdir -p "$DATA_DIR"

# Bootstrap a reverse-proxy-ready config.json on first boot (Dokploy / Traefik)
if [ ! -f "$CONFIG_FILE" ]; then
  node -e '
    const fs = require("node:fs");
    const path = process.argv[1];
    const host = (process.env.PUBLIC_HOST || "localhost").trim();
    const useHttps = process.env.USE_HTTPS === "true";
    const port = Number(process.env.PORT || 8080);
    const origins = process.env.PASSPORT_ORIGINS
      ? process.env.PASSPORT_ORIGINS.split(",").map((s) => s.trim()).filter(Boolean)
      : (host && host !== "localhost" ? [`https://${host}`] : []);

    const cfg = {
      port,
      useHttps,
      trustProxy: process.env.TRUST_PROXY !== "false",
      publicHost: host,
      passportOrigins: origins,
      registrationMode: process.env.REGISTRATION_MODE || "open",
      iceServers: [{ urls: "stun:stun.l.google.com:19302" }]
    };

    fs.writeFileSync(path, JSON.stringify(cfg, null, 2) + "\n");
    console.log("[entrypoint] created", path, "for host:", host);
  ' "$CONFIG_FILE"
fi

exec "$@"
