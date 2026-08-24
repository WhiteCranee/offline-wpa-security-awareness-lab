FROM kalilinux/kali-rolling

ARG DEBIAN_FRONTEND=noninteractive

RUN apt-get update \
    && apt-get install --yes --no-install-recommends \
        aircrack-ng \
        ca-certificates \
        curl \
        fonts-dejavu \
        fonts-liberation \
        hashcat \
        hcxtools \
        make \
        pandoc \
        tshark \
        weasyprint \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/* \
    && useradd --create-home --uid 1000 lab

ENV LAB_REQUIRE_GUI=0

WORKDIR /lab
COPY --chown=lab:lab . .
RUN chown lab:lab /lab \
    && chmod +x scripts/*.sh
USER lab
RUN ./scripts/verify-install.sh

CMD ["/bin/bash"]
