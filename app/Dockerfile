# Stage 1: Build dependencies (-dev variant has a shell)
FROM dhi.io/python:3.12-dev AS build

COPY --from=ghcr.io/astral-sh/uv:latest /uv /uvx /bin/
WORKDIR /app

# Use the image's Python (never download one); copy files instead of linking
ENV UV_PYTHON_DOWNLOADS=never \
    UV_LINK_MODE=copy

COPY pyproject.toml uv.lock ./

# Creates /app/.venv
RUN uv sync --locked --no-dev --no-install-project


# Stage 2: Runtime (minimal, nonroot, no shell, so no RUN here)
FROM dhi.io/python:3.12

WORKDIR /app

# Copy application source (keep .venv out through .dockerignore)
COPY . .

# Copy the virtual environment from the build stage
COPY --from=build /app/.venv /app/.venv

ENV PATH="/app/.venv/bin:$PATH" \
    PYTHONPATH=/app \
    PYTHONUNBUFFERED=1

# Launcher runs database.py, then main.py
# nosemgrep dockerfile.security.missing-user-entrypoint.missing-user-entrypoint
ENTRYPOINT ["python", "start.py"]