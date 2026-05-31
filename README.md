# Sonic for Railway

Self-hosted [Sonic](https://github.com/valeriansaliou/sonic) search backend on [Railway](https://railway.com). Lightweight full-text search over TCP (Sonic Channel, port **1491**).

---

## What is Sonic?

Sonic indexes **search text** linked to **object IDs**. When a user searches, Sonic returns IDs; your app loads full records from Postgres, an API, or files.

- **Ingest:** `PUSH collection bucket object_id "text to index"`
- **Search:** `QUERY collection bucket "terms" LIMIT(10)`
- **Suggest:** autocomplete for partial words

No HTTP endpoint — use [Sonic Channel libraries](https://github.com/valeriansaliou/sonic#-sonic-channel-libraries) (Node, Python, Go, etc.).

---

## Deploy on Railway

### 1. Create service

Deploy this repo from GitHub (root directory = repository root).

### 2. Variables

| Variable | Value |
|----------|-------|
| `SONIC_AUTH_PASSWORD` | `${{secret(32)}}` |

### 3. Volume

Attach a volume mounted at:

```
/var/lib/sonic/store
```

Sonic writes KV and FST stores under `kv/` and `fst/` inside this path.

### 4. Networking

- **Private:** other Railway services connect to `sonic.railway.internal:1491` (rename service to `sonic` for predictable DNS).
- **Public:** enable **TCP Proxy** on port **1491** in the service settings.

This is **not** an HTTP service — do not use Generate Domain for HTTP; use TCP Proxy if external access is needed.

### 5. Verify

Connect with telnet or a Sonic client:

```bash
telnet <host> 1491
```

```
START search YourPassword
STARTED search protocol(1) buffer(20000)
PING
PONG
QUIT
```

---

## Integrate from your app

**Node.js** ([node-sonic-channel](https://www.npmjs.com/package/sonic-channel)):

```javascript
const sonic = require('sonic-channel');

// after saving a record in your DB:
await sonic.ingest.push('articles', 'default', 'article:42', 'How to configure GDPR');

// on user search:
const ids = await sonic.search.query('articles', 'default', 'gdpr', { limit: 10 });
// ids → fetch full articles from your database
```

Configure the client with host, port `1491`, and `SONIC_AUTH_PASSWORD`.

---

## Files

| File | Purpose |
|------|---------|
| `Dockerfile` | Extends official `valeriansaliou/sonic` with Railway `config.cfg` |
| `config.cfg` | Bind `0.0.0.0:1491`, volume paths, auth from env |
| `railway.json` | Dockerfile builder, restart on failure |
| `.env.example` | Required variables |
| `readme-railway.md` | Marketplace description |

---

## Build args

| Arg | Default | Description |
|-----|---------|-------------|
| `SONIC_VERSION` | `v1.5.1` | Docker tag for `valeriansaliou/sonic` |

---

## References

- [Sonic GitHub](https://github.com/valeriansaliou/sonic)
- [Configuration](https://github.com/valeriansaliou/sonic/blob/master/CONFIGURATION.md)
- [Protocol (PUSH / QUERY)](https://github.com/valeriansaliou/sonic/blob/master/PROTOCOL.md)
- [Railway TCP Proxy](https://docs.railway.com/networking/tcp-proxy)
