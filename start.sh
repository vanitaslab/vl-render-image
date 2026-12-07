#!/bin/bash
# RunPod start: sshd with the pod's PUBLIC_KEY, the Mac's absolute project paths mapped onto /workspace, then idle.
mkdir -p /root/.ssh /run/sshd /workspace
[ -n "$PUBLIC_KEY" ] && echo "$PUBLIC_KEY" >> /root/.ssh/authorized_keys && chmod 700 /root/.ssh && chmod 600 /root/.ssh/authorized_keys
ssh-keygen -A >/dev/null 2>&1; /usr/sbin/sshd
mkdir -p /Users && [ -e /Users/vanitaslab ] || ln -s /workspace /Users/vanitaslab
nvidia-smi -L 2>/dev/null
sleep infinity
