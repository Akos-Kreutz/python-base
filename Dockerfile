FROM debian:trixie

RUN apt update \
    && apt upgrade -y --no-install-recommends

ARG PYTHON_VERSION=3.14.4

RUN apt install -y --no-install-recommends \
    wget \
    curl \
    libssl-dev \
    zlib1g-dev \
    libbz2-dev \
    libreadline-dev \
    libsqlite3-dev \
    libgdbm-dev \
    tk-dev \
    uuid-dev \
    ca-certificates \
    tzdata \
    build-essential \
    gcc \
    musl-dev \
    libxml2-dev \
    libxslt-dev \
    python3-dev \
    libffi-dev \
    openssl

RUN rm -rf /var/lib/apt/lists/*

WORKDIR /tmp

RUN wget https://www.python.org/ftp/python/${PYTHON_VERSION}/Python-${PYTHON_VERSION}.tgz \
 && tar -xzf Python-${PYTHON_VERSION}.tgz

WORKDIR /tmp/Python-${PYTHON_VERSION}

RUN ./configure --enable-optimizations --with-lto --enable-shared \
 && make -j$(nproc) \
 && make altinstall

RUN PYTHON_MAJOR_MINOR_VERSION=$(echo $PYTHON_VERSION | cut -d. -f1,2) \
 && ln -s /usr/local/bin/python${PYTHON_MAJOR_MINOR_VERSION} /usr/local/bin/python \
 && ln -s /usr/local/bin/pip${PYTHON_MAJOR_MINOR_VERSION} /usr/local/bin/pip

RUN ldconfig

RUN python -m ensurepip \
 && pip install --upgrade pip

RUN rm -rf /tmp/Python-${PYTHON_VERSION}*

RUN python -m venv /opt/venv

ENV PATH="/opt/venv/bin:$PATH"
ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1
ENV PIP_NO_CACHE_DIR=1

RUN apt autoremove -y \
    && apt clean \
    && apt autoclean

RUN useradd -m pythonuser

USER pythonuser