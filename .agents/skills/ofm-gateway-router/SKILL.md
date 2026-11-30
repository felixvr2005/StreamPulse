---
name: ofm-gateway-router
description: Route low-risk, high-volume tasks (boilerplate, formatting, doc queries, test skeletons) to the local OFM (Our Free Model) gateway with zero token cost and automatic fallback combos. Enforces strict privacy rules against sending secrets or proprietary code to free tiers.
metadata:
  origin: ECC-OFM
---

# OFM Gateway Router (Local LLM Integration for ECC)

This skill enables agents and workflows to leverage the local **Our Free Model (OFM)** standalone gateway running on `127.0.0.1:18900`. It provides OpenAI-compatible `/v1/chat/completions` and `/v1/models` endpoints aggregated across free tiers with resilient fallback chains (`combo:`).

---

## 1. Gateway Architecture & Configuration

- **Service Status:** Standalone Local Service (Node.js 22 runtime, isolated from Cordis/DSH).
- **Base URL:** `http://127.0.0.1:18900/v1`
- **Healthcheck:** `GET http://127.0.0.1:18900/health` (no auth required)
- **Web Admin UI:** `http://127.0.0.1:18900`
- **Credentials File:** `services/our-free-model/.env.local` (permissions `0600`)
- **State & Data Directory:** `~/.our-free-model`

### Key Configuration Variables (`services/our-free-model/.env.local`)
```bash
OFM_BASE_URL=http://127.0.0.1:18900/v1
OFM_API_KEY=ofm-Hb4DUntN7jXf6f1BKC4XMZ3b-kCC_Sep # local key generated per machine
OFM_DATA_DIR=$HOME/.our-free-model
OFM_MANAGEMENT_URL=http://127.0.0.1:18900
```

---

## 2. Model Routing Strategy

### Recommended Model Chains
| Model ID | Type | Recommended Use Case |
|---|---|---|
| `combo:ecc-free-tier` | Fallback Chain | **Default for all routed tasks.** Automatically fails over: `kilo-auto/free` → `openrouter/free` → `inclusionai/ling-3.2-flash:free` → `nvidia/nemotron-3.5-lightning:free` → `liquid/lfm-3-1.7b:free` → `baidu/ernie-5.5-flash-preview:free`. |
| `kilo-auto/free` | Direct Provider | Fast, high throughput for code generation and refactoring skeletons. |
| `openrouter/free` | Direct Provider | Broad multi-model pool for generic tasks and translation. |
| `baidu/ernie-5.5-flash-preview:free` | Direct Provider | Large context window (1M tokens) for long public document queries. |

---

## 3. Mandatory Security & Privacy Rules

> [!CAUTION]
> **STRICT PROHIBITION — NEVER SEND SENSITIVE DATA TO PUBLIC FREE CHANNELS**

Before routing any prompt to `combo:ecc-free-tier` or any OFM model, verify that the payload satisfies the following constraints:

1. **PROHIBITED PAYLOADS (Must execute on primary ECC agent / local Sonnet):**
   - Content of `.env`, `.env.local`, or any configuration files containing secrets.
   - Private keys, API tokens, JWTs, certificates, or passwords.
   - Proprietary business logic, auth algorithms, or sensitive database schema dumps.
   - Personal Identifiable Information (PII) or user records.

2. **PERMITTED PAYLOADS (Safe for OFM delegation):**
   - Boilerplate code generation (DTOs, interface skeletons, model wrappers).
   - Code formatting, lint cleanup, and syntax refactoring.
   - Public library documentation queries and API usage questions.
   - Unit test skeleton generation (AAA pattern) using mocked fixtures.
   - Translation and markdown documentation formatting.

---

## 4. Gateway CLI Management

Manage the OFM standalone service using the project control script:

```bash
# Check service health and active PID
./services/our-free-model/manage.sh status

# Healthcheck probe (returns HTTP 200 + capability JSON)
./services/our-free-model/manage.sh healthcheck

# View recent service logs
./services/our-free-model/manage.sh logs 50

# Stop the service (graceful SIGTERM + clean lock removal)
./services/our-free-model/manage.sh stop

# Start the service
./services/our-free-model/manage.sh start

# Restart the service
./services/our-free-model/manage.sh restart
```

---

## 5. Client Integration Examples

### Node.js / JavaScript (Fetch)
```javascript
import fs from 'node:fs';

const envContent = fs.readFileSync('services/our-free-model/.env.local', 'utf8');
const apiKey = envContent.match(/OFM_API_KEY=(.*)/)[1].trim();

const response = await fetch('http://127.0.0.1:18900/v1/chat/completions', {
  method: 'POST',
  headers: {
    'Content-Type': 'application/json',
    'Authorization': `Bearer ${apiKey}`,
  },
  body: JSON.stringify({
    model: 'combo:ecc-free-tier',
    messages: [
      { role: 'system', content: 'You are a code assistant. Write clean TypeScript.' },
      { role: 'user', content: 'Write a helper function to format timestamps.' },
    ],
    temperature: 0.2,
  }),
});

const data = await response.json();
console.log(data.choices[0].message.content);
```

### Python (OpenAI SDK Compatible)
```python
import os
from openai import OpenAI

client = OpenAI(
    base_url="http://127.0.0.1:18900/v1",
    api_key=os.environ.get("OFM_API_KEY", "ofm-Hb4DUntN7jXf6f1BKC4XMZ3b-kCC_Sep"),
)

response = client.chat.completions.create(
    model="combo:ecc-free-tier",
    messages=[
        {"role": "user", "content": "Generate a markdown table of HTTP status codes."}
    ],
)
print(response.choices[0].message.content)
```

### Curl CLI
```bash
curl -s -X POST http://127.0.0.1:18900/v1/chat/completions \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $(grep OFM_API_KEY services/our-free-model/.env.local | cut -d= -f2)" \
  -d '{
    "model": "combo:ecc-free-tier",
    "messages": [{"role": "user", "content": "PING"}]
  }'
```
