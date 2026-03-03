FROM debian:12-slim

ARG TARGETARCH
ENV DEBIAN_FRONTEND=noninteractive
ENV KUBECONFIG=/home/candidate/.kube/config

RUN apt-get update && apt-get install -y --no-install-recommends \
    bash-completion \
    ca-certificates \
    curl \
    less \
    nano \
    openssh-server \
    vim \
    wget \
    && rm -rf /var/lib/apt/lists/*

RUN useradd -m -s /bin/bash candidate \
    && echo "candidate:cka" | chpasswd \
    && mkdir -p /home/candidate/.kube /home/candidate/lab /home/candidate/.ssh /var/run/sshd /etc/ssh/sshd_config.d \
    && printf 'PasswordAuthentication yes\nPermitRootLogin no\nUsePAM no\nAllowUsers candidate\n' > /etc/ssh/sshd_config.d/lab.conf \
    && chown -R candidate:candidate /home/candidate

RUN arch="${TARGETARCH:-$(dpkg --print-architecture)}" \
    && case "${arch}" in \
      amd64|arm64) true ;; \
      *) echo "Unsupported architecture: ${arch}" && exit 1 ;; \
    esac \
    && curl -fsSL -o /usr/local/bin/kubectl "https://dl.k8s.io/release/v1.34.1/bin/linux/${arch}/kubectl" \
    && chmod +x /usr/local/bin/kubectl

RUN printf '\nexport KUBECONFIG=/home/candidate/.kube/config\nalias k=kubectl\ncd /home/candidate/lab\n' >> /home/candidate/.bashrc \
    && chown candidate:candidate /home/candidate/.bashrc

COPY docker/lab-server/start-ssh.sh /usr/local/bin/start-ssh.sh

RUN chmod +x /usr/local/bin/start-ssh.sh

EXPOSE 22
WORKDIR /home/candidate

CMD ["/usr/local/bin/start-ssh.sh"]
