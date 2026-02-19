FROM ollama/ollama:latest

USER root
ENV DEBIAN_FRONTEND=noninteractive
ENV OPENCLAW_GATEWAY_TOKEN=openclaw-local-token
ENV OLLAMA_API_KEY=ollama-local
ENV OLLAMA_BASE_URL=http://127.0.0.1:11434/v1

# Install minimal tools and OpenClaw CLI
RUN apt-get update -y && \
    apt-get install -y curl ca-certificates gnupg lsb-release git python3 python3-pip build-essential procps tzdata && \
    apt-get clean && rm -rf /var/lib/apt/lists/*

# Install Node.js (needed for OpenClaw CLI) and OpenClaw CLI
RUN curl -fsSL https://deb.nodesource.com/setup_22.x | bash - && \
    apt-get install -y nodejs && \
    npm install -g npm@11.10.0 || true

RUN npm install -g openclaw@latest --unsafe-perm=true || true
# Add OpenClaw config and helper script
COPY openclaw.json /root/.openclaw/openclaw.json
RUN mkdir -p /root/.openclaw/canvas /root/.openclaw/agents

# Attempt to pull the preferred Ollama model at build time (best-effort)
RUN ollama pull kimi-k2.5:cloud || true

# Clone VoltAgent awesome skills (best-effort) and copy common job-hunting skills
RUN git clone --depth 1 https://github.com/VoltAgent/awesome-openclaw-skills.git /tmp/awesome-openclaw-skills || true && \
    mkdir -p /root/.openclaw/skills && \
    for d in browse arbiter resume-builder job-auto-apply jobbot job-search resume-claw job-auto; do \
      if [ -d \"/tmp/awesome-openclaw-skills/$d\" ]; then \
        cp -r \"/tmp/awesome-openclaw-skills/$d\" /root/.openclaw/skills/; \
      fi; \
    done || true

COPY start.sh /usr/local/bin/start.sh
RUN chmod +x /usr/local/bin/start.sh

EXPOSE 11434 18789

ENTRYPOINT ["/usr/local/bin/start.sh"]
