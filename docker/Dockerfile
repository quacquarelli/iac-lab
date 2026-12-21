# Immagine usata dalle pipeline per eseguire OpenTofu e Terragrunt su Azure.
# Le versioni si cambiano qui (o con --build-arg al momento della build).
FROM debian:12-slim

ARG TOFU_VERSION=1.13.0
ARG TERRAGRUNT_VERSION=1.2.3

ENV DEBIAN_FRONTEND=noninteractive

# Strumenti di base: certificati HTTPS, download, estrazione zip, git
RUN apt-get update \
 && apt-get install -y --no-install-recommends ca-certificates curl unzip git \
 && rm -rf /var/lib/apt/lists/*

# OpenTofu dal rilascio ufficiale su GitHub
RUN curl -fsSL -o /tmp/tofu.zip \
      "https://github.com/opentofu/opentofu/releases/download/v${TOFU_VERSION}/tofu_${TOFU_VERSION}_linux_amd64.zip" \
 && unzip /tmp/tofu.zip tofu -d /usr/local/bin \
 && rm /tmp/tofu.zip

# Terragrunt dal rilascio ufficiale su GitHub
RUN curl -fsSL -o /usr/local/bin/terragrunt \
      "https://github.com/gruntwork-io/terragrunt/releases/download/v${TERRAGRUNT_VERSION}/terragrunt_linux_amd64" \
 && chmod +x /usr/local/bin/terragrunt

# Azure CLI con lo script ufficiale Microsoft per Debian/Ubuntu
RUN curl -fsSL https://aka.ms/InstallAzureCLIDeb | bash \
 && rm -rf /var/lib/apt/lists/*

# Se uno strumento manca o non parte, la build fallisce qui
RUN tofu version && terragrunt --version && az version
