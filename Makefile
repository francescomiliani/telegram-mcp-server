# Local development and production-on-HF-Spaces orchestration.
#
# - "make help"            — list targets
# - "make venv"            — create .venv, install huggingface_hub[cli] (HF deploy tooling)
# - "make session"         — run chigwell/telegram-mcp's QR session-string generator
# - "make compose-up"      — build & run the container locally on :7860
# - "make compose-down"    — stop the local container
# - "make compose-logs"    — tail logs
# - "make hf-login"        — huggingface-cli login
# - "make hf-create"       — create the Space huggingface.co/spaces/francescomiliani/telegram-mcp
# - "make hf-push"         — push this dir to the Space
# - "make hf-status"       — show Space build/runtime status

PROJECT_DIR := $(shell pwd)
VENV := $(PROJECT_DIR)/.venv
HF := $(VENV)/bin/hf
HF_TOKEN ?=

.PHONY: help venv session compose-up compose-down compose-logs \
        hf-login hf-create hf-push hf-status

help:
	@echo "Targets:"
	@echo "  venv           Create .venv with huggingface_hub[cli]"
	@echo "  session        Generate TELEGRAM_SESSION_STRING (interactive)"
	@echo "  compose-up     Build & run Docker container locally on :7860"
	@echo "  compose-down   Stop local container"
	@echo "  compose-logs   Tail local container logs"
	@echo "  hf-login       Authenticate to Hugging Face"
	@echo "  hf-create      Create the Space (one-time)"
	@echo "  hf-push        Push current dir to the Space"
	@echo "  hf-status      Show Space build/runtime status"

venv:
	test -d $(VENV) || python3 -m venv $(VENV)
	$(VENV)/bin/pip install --quiet --upgrade "huggingface_hub[cli]"

session:
	@command -v uv >/dev/null 2>&1 || { echo "uv not found. Install: https://docs.astral.sh/uv/"; exit 1; }
	uv venv /tmp/tg-session-venv --quiet
	uv pip install --python /tmp/tg-session-venv/bin/python --quiet "telethon>=1.44.0" "qrcode>=8.2" "python-dotenv>=1.1.0" "httpx>=0.28.1"
	@echo "==> Running QR session-string generator. Have your Telegram app open to scan."
	@echo "==> After it prints the string, copy it to your HF Space secret TELEGRAM_SESSION_STRING."
	@/tmp/tg-session-venv/bin/python $(PROJECT_DIR)/session_string_generator.py --qr

compose-up:
	docker compose up --build -d

compose-down:
	docker compose down

compose-logs:
	docker compose logs -f

hf-login: venv
	$(HF) auth login

hf-create: venv
	$(HF) repo create telegram-mcp --type space --sdk docker

hf-push: venv
	@if [ -z "$(HF_TOKEN)" ]; then \
		echo "HF_TOKEN env var is required. Run: export HF_TOKEN=hf_xxx..."; \
		echo "Or use 'make hf-login' first to store credentials."; \
		exit 1; \
	fi
	@if [ ! -d .git ]; then git init -b main && git config user.email "deploy@local" && git config user.name "deploy"; fi
	@if ! git remote get-url hf >/dev/null 2>&1; then \
		git remote add hf https://huggingface.co/spaces/francescomiliani/telegram-mcp; \
	fi
	git add -A
	git commit -m "deploy: chigwell/telegram-mcp on HF Spaces (read-only, bearer auth)" || echo "Nothing to commit"
	GIT_LFS_SKIP_SMUDGE=1 git push https://oauth2:$(HF_TOKEN)@huggingface.co/spaces/francescomiliani/telegram-mcp HEAD:main --force

hf-status: venv
	$(HF) repo info spaces/francescomiliani/telegram-mcp
