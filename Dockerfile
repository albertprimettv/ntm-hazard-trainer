# The only precompiled Linux vasm is x86_64, so this stage is amd64 on every host.
FROM --platform=linux/amd64 python:3.13-slim AS builder
ADD http://sun.hasenbraten.de/vasm/bin/rel/vasmm68k_mot_linux.tar.gz /tmp/vasm.tar.gz
RUN tar xzf /tmp/vasm.tar.gz -C /usr/local/bin vasmm68k_mot
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
WORKDIR /work
COPY . .
RUN python3 gen_distances.py 200-p1.p1 > distances.inc && \
    python3 build.py 200-p1.p1 /usr/local/bin/vasmm68k_mot

FROM scratch
COPY --from=builder /work/200-p1.p1.hazard-trainer.ips /200-p1.p1.hazard-trainer.ips
