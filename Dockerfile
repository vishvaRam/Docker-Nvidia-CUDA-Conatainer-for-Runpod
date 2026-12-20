# ============================================================
# NVIDIA PYTORCH 2.16 + CUDA 13.2 + CUDNN DEVEL
# RunPod Development Environment
# ============================================================

FROM pytorch/pytorch:2.16.0-cuda13.2-cudnn9-devel

SHELL ["/bin/bash", "-o", "pipefail", "-c"]

ENV DEBIAN_FRONTEND=noninteractive \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1 \
    PIP_BREAK_SYSTEM_PACKAGES=1 \
    PATH="/opt/conda/bin:/usr/local/bin:/usr/local/nvidia/bin:/usr/local/cuda/bin:/usr/bin:/bin:/usr/sbin:/sbin:$PATH" \
    HF_HOME="/workspace/.cache/huggingface" \
    HF_XET_HIGH_PERFORMANCE=1 \
    HF_HUB_ENABLE_HF_TRANSFER=1

WORKDIR /workspace

# ============================================================
# SYSTEM DEPENDENCIES
# ============================================================

RUN apt-get update && \
    apt-get install -y --no-install-recommends \
    git \
    openssh-server \
    nginx \
    curl \
    wget \
    ca-certificates \
    vim \
    nano \
    tmux \
    htop \
    tree \
    unzip \
    zip \
    jq \
    rsync \
    procps \
    iproute2 \
    dnsutils \
    lsof \
    file \
    build-essential \
    libgl1 \
    libglib2.0-0 \
    libsm6 \
    libxext6 \
    libxrender1 \
    libgomp1 \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# ============================================================
# SSH CONFIGURATION
# ============================================================

RUN mkdir -p /var/run/sshd /root/.ssh /etc/ssh/sshd_config.d && \
    chmod 700 /root/.ssh && \
    ssh-keygen -A && \
    echo 'root:runpod' | chpasswd && \
    sed -i 's/^#*PermitRootLogin.*/PermitRootLogin yes/' /etc/ssh/sshd_config && \
    sed -i 's/^#*PubkeyAuthentication.*/PubkeyAuthentication yes/' /etc/ssh/sshd_config && \
    sed -i 's/^#*PasswordAuthentication.*/PasswordAuthentication yes/' /etc/ssh/sshd_config && \
    sed -i 's/^#*UsePAM.*/UsePAM no/' /etc/ssh/sshd_config && \
    printf '%s\n' \
    'PermitRootLogin yes' \
    'PubkeyAuthentication yes' \
    'PasswordAuthentication yes' \
    'AuthorizedKeysFile .ssh/authorized_keys' \
    'UsePAM no' \
    > /etc/ssh/sshd_config.d/00-runpod.conf && \
    echo 'export PATH="/opt/conda/bin:/usr/local/bin:/usr/local/nvidia/bin:/usr/local/cuda/bin:$PATH"' >> /root/.bashrc

# ============================================================
# PYTHON DEVELOPMENT ENVIRONMENT
# ============================================================

RUN python -m pip install --upgrade pip setuptools wheel && \
    python -m pip install \
    jupyterlab \
    notebook \
    ipywidgets \
    ipykernel \
    jupyterlab-widgets \
    numpy \
    scipy \
    pandas \
    scikit-learn \
    matplotlib \
    tqdm \
    Pillow \
    opencv-python \
    rich \
    cryptography \
    hf_xet \
    hf_transfer \
    requests \
    httpx \
    aiohttp \
    aiofiles \
    websockets \
    fastapi \
    "uvicorn[standard]" \
    python-multipart \
    pyyaml \
    orjson \
    psutil \
    packaging \
    safetensors \
    sentencepiece \
    protobuf \
    huggingface_hub \
    transformers \
    tokenizers \
    accelerate \
    datasets \
    uv

# ============================================================
# EXPOSE RUNPOD PORTS
# ============================================================

EXPOSE 22 80 8888

# ============================================================
# ENTRYPOINT
# ============================================================

COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

ENTRYPOINT ["/bin/bash", "/usr/local/bin/entrypoint.sh"]