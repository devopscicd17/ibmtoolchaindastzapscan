# AGENTS.md

This file provides guidance to agents when working with code in this repository.

## Build & Test Commands

**Run single test file:**
```bash
python3 -m unittest tests/app_tests.py
```

**Custom manage.py commands (non-standard):**
- `python manage.py livereload` - Uses livereload package (not Flask's native reloader)
- `python manage.py debug` - Exposes debug port for IDE attachment (no auto-reload)
- `python manage.py build` - Compiles .py to .pyc (unusual for Flask apps)

**Test discovery pattern:** Tests must match `*.py` pattern (not `test_*.py` or `*_test.py`)

## Critical Architecture Patterns

**Route auto-discovery:** `server/routes/__init__.py` uses glob to auto-import all .py files in routes/ directory. Adding new route files requires no manual imports.

**Security headers required:** All responses MUST include these headers (see server/routes/index.py):
- `X-Frame-Options: sameorigin`
- `X-Content-Type-Options: nosniff`
- `Content-Security-Policy: default-src 'self'; frame-ancestors 'self'; form-action 'self';`

**Service manager pattern:** Use `server/services/service_manager.py` for service registration (get/set/getNames/getAll), not direct imports.

**Static files location:** Flask configured with `template_folder="../public"` and `static_folder="../public"` - templates and static files both in public/ directory (non-standard).

**Livereload special handling:** When `FLASK_LIVE_RELOAD=true`, manage.py kills rogue Python processes on port 3000 using `lsof` and `pgrep` (Unix-specific, won't work on Windows).

## DevSecOps Pipeline Specifics

**Environment-specific values files:** Helm deployments use `chart/{env}-values.yaml` files (dev-values.yaml, pre-prod-values.yaml, prod-values.yaml) - not values-{env}.yaml pattern.

**Pipeline config artifacts:** `.pipeline-config.yaml` saves deployment artifacts with specific naming: `{repo_name}_helm/config/{env}` with artifact-type `{env}-config`.

**Test evidence collection:** Unit tests use `python3 -W ignore::ResourceWarning` flag to suppress warnings in CI logs.

**Python version requirement:** CI enforces Python 3.11 specifically (not just 3.x).

## Code Style (from pre-commit hooks)

- Detect-secrets baseline: `.secrets.baseline` must be updated when adding legitimate secrets
- Commitlint: Uses Angular convention (@commitlint/config-angular)
- YAML validation: Excludes `chart/` directory from checks
- Shellcheck: Required for all shell scripts

## Windows Compatibility Note

Gunicorn is not supported on Windows. Use `python manage.py run` for local development on Windows, or use Docker.