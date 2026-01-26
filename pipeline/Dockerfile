# Start with slim Python 3.13 image
FROM python:3.13.11-slim

# Copy uv binary from official uv image (multi-stage build pattern)
COPY --from=ghcr.io/astral-sh/uv:latest /uv /bin/

# Set working directory
WORKDIR /code
# Instead of ENTRYPOINT ["uv", "run", "python", "pipeline.py"], uv will create venv in the directory
ENV PATH="/code/.venv/bin:$PATH"

COPY pyproject.toml .python-version uv.lock ./
# RUN uv sync --locked

# Install dependencies from lock file (ensures reproducible builds)
# RUN pip install pandas pyarrow


# Copy application code
COPY pipeline.py .

# Set entry point
ENTRYPOINT ["python", "pipeline.py"]