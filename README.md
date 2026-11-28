# 🚀 FastAPI Docker Hardened Images template

This repository demonstrates how to package a FastAPI application in Docker using Docker Hardened Images (DHI) and `uv`.

The app is available at:

- 🌐 Application: <http://localhost:8000>
- 📖 Interactive API docs: <http://localhost:8000/docs>
- 🧩 OpenAPI schema: <http://localhost:8000/openapi.json>

## 🐳 How the container works

The `Containerfile` uses a two-stage build:

1. 🔨 **Builder stage** — starts from `dhi.io/python:3.14-debian-dev`, copies the `uv` binary from `dhi.io/uv:0.13-debian`, and creates a virtual environment containing the production dependencies.
2. 📦 **Runtime stage** — starts from the smaller `dhi.io/python:3.14-debian` image, copies in the environment and application source, and starts Uvicorn on port `8000`.

The development-only dependencies are omitted from the runtime environment.

## 🛡️ Benefits of Docker Hardened Images

Docker Hardened Images reduce the risk and maintenance burden associated with container base images:

- 🔍 **Smaller attack surface:** Minimal runtime images contain fewer libraries and executables, reducing opportunities for vulnerabilities and unnecessary exposure.
- 👤 **Non-root by default:** Hardened runtime images are designed to run as non-root users, supporting least-privilege container deployments.
- 🧩 **Known, minimal dependencies:** Packages are curated and the images use a security-focused, minimal design.
- 🚑 **Rapid security remediation:** Docker provides hardened image maintenance and security updates for supported versions, helping teams reduce the time exposed to newly discovered vulnerabilities.
- 🔗 **Verifiable supply chain:** Signed images, SBOMs, and provenance metadata help verify image origin and understand what is included.
- 🤝 **Compatibility:** DHI Python images retain familiar Debian and Alpine variants, making it easier to replace common community base images while retaining expected runtime behaviour.
- 📋 **Improved compliance evidence:** Vulnerability reports, SBOMs, and provenance can support security reviews and software-supply-chain compliance processes.

For this project, the `-dev` variant is used only during dependency installation. The final stage switches to a minimal runtime image, keeping build tools and development dependencies out of the deployed container.

## ✅ Prerequisites

Install:

- Docker Engine or Docker Desktop
- [`uv`](https://docs.astral.sh/uv/getting-started/installation/)
- A Docker account with access to Docker Hardened Images

## 🔐 Authenticate to `dhi.io`

Docker Hardened Images are hosted at `dhi.io`. Sign in with Docker before pulling or building from those images:

```bash
docker login dhi.io
```

When prompted, enter:

- **Username:** your Docker Hub username
- **Password:** a Docker Hub Personal Access Token (PAT)

It is recommended to use a PAT rather than your Docker account password. Create or manage PATs in Docker Hub under **Account settings → Personal access tokens**.

Verify that Docker can access the required images:

```bash
docker pull dhi.io/python:3.14-debian-dev
docker pull dhi.io/uv:0.13-debian
docker pull dhi.io/python:3.14-debian
```

## 📦 Install the project with `uv`

From the repository root, create the local virtual environment and install dependencies from `uv.lock`:

```bash
uv sync
```

To install only the production dependencies, use:

```bash
uv sync --no-dev
```

To add or update a package, use `uv add` or `uv remove` instead of editing `pyproject.toml` manually:

```bash
uv add requests
uv remove requests
```

The lockfile is updated automatically by `uv`.

## ⚡ Run locally with Uvicorn

Start the application directly with Uvicorn:

```bash
uv run uvicorn src.api.app:app --host 0.0.0.0 --port 8000 --reload
```

The `--reload` option restarts the server when source files change, and is intended for local development only.

Open <http://localhost:8000> in your browser, or test the endpoint with:

```bash
curl http://localhost:8000
```

The response should be:

```json
{"message":"Hello World"}
```

Stop the server with `Ctrl+C`.

## 🔨 Build the container image

Authenticate to `dhi.io` first, then build from the repository root:

```bash
docker build -f Containerfile -t fastapi-container-template:latest .
```

Docker reads the dependency manifests and application source, copies `uv` from a DHI image, installs the locked production dependencies in the builder stage, and copies the resulting environment into the runtime image.

Inspect the built image with:

```bash
docker image ls fastapi-container-template
```

## ▶️ Run the container

Run the image and publish port `8000`:

```bash
docker run --rm -p 8000:8000 fastapi-container-template:latest
```

Then visit <http://localhost:8000> or <http://localhost:8000/docs>.

To run in the background, use:

```bash
docker run --detach --name fastapi-example --publish 8000:8000 fastapi-container-template:latest
```

View its logs:

```bash
docker logs -f fastapi-example
```

Stop and remove it:

```bash
docker stop fastapi-example
docker rm fastapi-example
```

## 🗂️ Project layout

```text
.
├── Containerfile           # Multi-stage Docker/DHI build
├── pyproject.toml          # Project and runtime dependencies
├── uv.lock                 # Reproducible dependency lockfile
└── src
    └── api
        ├── __init__.py
        └── app.py          # FastAPI application
```

