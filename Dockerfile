# VANITAS LAB render node: Blender 5.3 (Cycles CUDA/OptiX + EEVEE via EGL), scipy, Molecular Nodes, ffmpeg, runpodctl.
# Tools only: no project or client data is ever baked into this image.
FROM ubuntu:24.04
ENV DEBIAN_FRONTEND=noninteractive \
    NVIDIA_VISIBLE_DEVICES=all \
    NVIDIA_DRIVER_CAPABILITIES=all
RUN apt-get update && apt-get install -y --no-install-recommends \
      ca-certificates curl wget xz-utils ffmpeg openssh-server rsync tmux pigz \
      libx11-6 libxi6 libxxf86vm1 libxfixes3 libxrender1 libxext6 libxkbcommon0 libsm6 libice6 \
      libgl1 libegl1 libglvnd0 libopengl0 libvulkan1 libwayland-client0 libwayland-egl1 libwayland-cursor0 \
      libdecor-0-0 libgomp1 libfontconfig1 libfreetype6 \
    && rm -rf /var/lib/apt/lists/*
ARG BLENDER_URL=https://download.blender.org/release/Blender5.3/blender-5.3.0-linux-x64.tar.xz
RUN mkdir -p /opt/blender && curl -fsSL "$BLENDER_URL" | tar -xJ -C /opt/blender --strip-components=1 \
    && ln -s /opt/blender/blender /usr/local/bin/blender && blender --version | head -1
RUN PY=$(ls /opt/blender/5.*/python/bin/python3.* | grep -v config | head -1) \
    && "$PY" -m ensurepip && "$PY" -m pip install --no-cache-dir scipy \
    && "$PY" -c "import scipy, numpy; print('scipy', scipy.__version__, 'numpy', numpy.__version__)"
# Molecular Nodes from extensions.blender.org (molecules are pre-baked in the project, this is for rebuilds)
RUN blender -b --online-mode -c extension sync \
    && blender -b --online-mode -c extension install --enable molecularnodes \
    && blender -b --online-mode -c extension list | grep -i molecular || (echo "Molecular Nodes install FAILED" && exit 1)
RUN curl -fsSL https://github.com/runpod/runpodctl/releases/latest/download/runpodctl-linux-amd64 -o /usr/local/bin/runpodctl \
    && chmod +x /usr/local/bin/runpodctl
COPY start.sh /start.sh
COPY render_node.sh /usr/local/bin/render_node
RUN chmod +x /start.sh /usr/local/bin/render_node
WORKDIR /workspace
CMD ["/start.sh"]
