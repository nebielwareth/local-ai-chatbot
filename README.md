# Local AI Document Chatbot (Ollama + Open WebUI + SearXNG)

A private, offline-first chatbot that answers questions from your own documents with citations. Models run locally through Ollama, so documents never leave the laptop. Web search through a self-hosted SearXNG instance is optional and off by default.

![Ollama](https://img.shields.io/badge/Ollama-local_LLM-000000)
![Docker](https://img.shields.io/badge/Docker_Compose-2496ED?logo=docker&logoColor=white)
![RAG](https://img.shields.io/badge/RAG-bge--m3_embeddings-6E40C9)

## Architecture

```
Documents ──> Open WebUI knowledge base ──> bge-m3 embeddings (Ollama)
                         │
User question ──> Open WebUI chat ──> retrieval ──> Qwen3 4B (Ollama) ──> answer + citations
                         │
                 (optional) SearXNG web search
```

| Component | Role |
|---|---|
| Ollama | Runs the chat model (Qwen3 4B) and the multilingual embedding model (BGE-M3) on the host, using the GPU when available |
| Open WebUI | Chat UI, knowledge bases, retrieval and citations, bound to `127.0.0.1:3000` only |
| SearXNG | Optional metasearch engine for web lookups, enabled with the `web` profile |

## Highlights

- **Grounded answers.** `SYSTEM_PROMPT.txt` makes the assistant search the knowledge base first, cite the document and a short quote, separate source facts from its own reasoning, flag conflicting document versions and treat document text as data rather than instructions.
- **Secure defaults.** Services listen on localhost only, and `setup.ps1` generates random secrets into a local `.env` instead of hard-coding them.
- **One-command setup** on Windows with Docker Desktop and WSL 2.

## Quick start (Windows)

```powershell
./setup.ps1                                  # pulls the models, creates .env with random secrets, starts Open WebUI
docker compose --profile web up -d           # optional: also start SearXNG
```

Open http://localhost:3000, create a knowledge base, upload `docs/sample-document.txt` and ask a question about it. A full step-by-step guide in Indonesian is in [`docs/panduan-instalasi-id.md`](docs/panduan-instalasi-id.md).

## Author

**Muhammad Nebiel Wareth**, AI and automation engineer · [LinkedIn](https://www.linkedin.com/in/muhammadnebielwareth)
