FROM oven/bun:1

WORKDIR /app

# Store Playwright browsers in a shared path
ENV PLAYWRIGHT_BROWSERS_PATH=/ms-playwright \
    NODE_ENV=production \
    HOST=0.0.0.0 \
    PORT=26406 \
    HEADLESS=true

# Install JS dependencies first for better layer caching
# Note: postinstall runs `node scripts/setup.js || exit 0`
COPY package.json bun.lock ./
RUN bun install --frozen-lockfile

# Install Chromium and required OS shared libraries for Playwright
RUN bunx playwright install chromium --with-deps

# Copy project source
COPY . .

# Pre-create runtime directories for state and request logs
RUN mkdir -p /app/.deepseek /app/.logs

EXPOSE 26406

# Lightweight health check against the built-in /ping endpoint
HEALTHCHECK --interval=30s --timeout=5s --start-period=15s --retries=3 \
  CMD bun -e "fetch('http://127.0.0.1:' + (process.env.PORT || 26406) + '/ping').then(r => process.exit(r.ok ? 0 : 1)).catch(() => process.exit(1))"

CMD ["bun", "src/index.tsx", "--host", "0.0.0.0"]
