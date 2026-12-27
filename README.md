# Search

Fast, Kagi-inspired metasearch engine written in pure Blood 0.0.22 as a drop-in replacement for SearXNG on `home-ops`.

## Highlights

- Pure native Blood binary with embedded HTTP/1.1 + TLS 1.3 keep-alive reactor, `bsqlite` SQLite storage, and zero external runtime dependencies (~22 MiB RSS)
- Parallel upstream fan-out with per-engine deadlines and automatic circuit breakers across Bing Web (RSS + HTML), Wikipedia (EN + PL + REST summary infobox), DuckDuckGo Instant Answer, GitHub, StackOverflow, Arch Linux Wiki, Hacker News, MDN Web Docs, Crates.io, Bing Images, Bing Videos, OpenStreetMap Nominatim, Bing News, Google News, and optional Brave Search API
- Reciprocal Rank Fusion (RRF), canonical URL deduplication, automatic tracker stripping, exact multi-term title boosting, Kagi Shield domain controls (Pin, Raise, Normal, Lower, Block), Search Lenses, and optional GPU neural reranking via `bge-reranker-v2-m3`
- Streaming SSE AI Overview grounded on search results with inline clickable `[1]` citations, follow-up questions, live model switcher, and pluggable OpenAI-compatible or Anthropic LLM endpoints
- Built-in local microsecond instant answers: calculator, unit converter, SHA-256 / BLAKE2 / Base64 / URL / UUID tools, Open Access DOI resolver, color preview, IPv4 CIDR subnet calculator, HTTP status codes, and self-info (IP / User-Agent)
- 40+ built-in prefix/suffix bangs (`!gh`, `!k8s`, `!w`, `!wpl`, `!so`, `!aw`, `!gm`, `!am`, `!dir`, `!ai`, `!dev`, `!homelab`, etc.) plus custom bangs persisted in SQLite
- Catppuccin Latte (light) and Mocha (dark) UI with Vim/Kagi keyboard navigation (`/`, `j`, `k`, `Enter`, `a`, `1`-`5`, `s`, `Esc`)
- Full SearXNG API compatibility for cluster consumers like Veranda: `GET /search?q=...&format=json`, `GET /autocompleter?q=...`, `GET /stats`, `GET /healthz`, `GET /metrics`, and `GET /opensearch.xml`

## Local Development

```sh
blood pkg fetch
blood check
blood test
blood build search.main --release --opt 3 -o ./search
./search --host 127.0.0.1 --port 8080 --data-dir ./data
```

## Configuration

| Environment Variable | Default | Description |
|---|---|---|
| `SEARCH_HOST` | `0.0.0.0` | Listen address |
| `SEARCH_PORT` | `8080` | Listen port |
| `SEARCH_PUBLIC_URL` | `https://search.janpuc.com` | Public base URL for OpenSearch XML |
| `SEARCH_DATA_DIR` | *(empty, in-memory)* | Directory for `search.db` SQLite persistence |
| `SEARCH_SECRET` | `change-me-in-production` | HMAC key for signed `/proxy/image` URLs |
| `SEARCH_LLM_BASE_URL` | `http://agentgateway.ai.svc.cluster.local:8080/v1` | Default OpenAI-compatible or Anthropic LLM base URL |
| `SEARCH_LLM_API_KEY` | *(empty)* | API key for the default LLM |
| `SEARCH_LLM_MODEL` | `alibaba/deepseek-v4.1-flash` | Default LLM model ID |
| `SEARCH_LLM_PROVIDER` | `openai` | `openai` or `anthropic` |
| `SEARCH_LLM_MODE` | `auto` | `auto`, `question`, `manual`, or `off` |
| `SEARCH_RERANKER_URL` | *(empty)* | Optional `bge-reranker-v2-m3` endpoint |
| `SEARCH_RERANKER_ENABLED` | `false` | Enable neural cross-encoder reranking |
| `SEARCH_BRAVE_API_KEY` | *(empty)* | Optional Brave Search API key |

Additional custom LLM profiles, domain rules, lenses, and bangs can be added or switched live from the Settings modal (`s`).

## Deploying to home-ops

Ready-to-use Flux manifests are in `deploy/home-ops/`:

1. Add an `agentgateway-client-search` client under `kubernetes/apps/ai/agentgateway/config/clients/search/` (same pattern as `veranda`).
2. Copy `deploy/home-ops/` to `kubernetes/apps/selfhosted/search/` and swap `searxng` in `kubernetes/apps/selfhosted/kustomization.yaml`.
3. Update Veranda's `suggestUrl` and `ai.searchUrl` to point to `http://search.selfhosted.svc.cluster.local:8080/...` (or add a Service alias).
