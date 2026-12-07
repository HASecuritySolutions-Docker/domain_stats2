FROM python:3.13-slim

LABEL maintainer="Justin Henderson justin@hasecuritysolutions.com"

# domain_stats 1.0.1 (its last release) pins requests==2.25.1, which has known
# CVEs. Its dependencies are installed from the hash-locked requirements.txt
# (generated from requirements.in), then domain_stats itself with --no-deps.
# curl stays in the image for the healthcheck.
COPY requirements.txt requirements-domain-stats.txt /tmp/
RUN apt-get update \
  && apt-get upgrade -y \
  && apt-get install -y --no-install-recommends curl \
  && apt-get clean \
  && rm -rf /var/lib/apt/lists/* \
  && pip install --no-cache-dir --require-hashes -r /tmp/requirements.txt \
  && pip install --no-cache-dir --require-hashes --no-deps -r /tmp/requirements-domain-stats.txt \
  && rm /tmp/requirements.txt /tmp/requirements-domain-stats.txt \
  && useradd -ms /bin/bash domain_stats \
  && mkdir -p /data
COPY data /data/

RUN chown -R domain_stats:domain_stats /data \
  && chmod -R 700 /data

USER domain_stats

EXPOSE 8000

STOPSIGNAL SIGTERM

CMD ["domain-stats", "/data"]
