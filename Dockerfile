# Copyright (c) Forge
# SPDX-License-Identifier: MPL-2.0

FROM docker.io/library/debian:latest

RUN apt-get update -y
RUN DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
        locales \
        python3 \
        systemd \
        systemd-sysv \
        sudo \
        ssh

RUN apt-get clean

RUN rm -Rf /var/lib/apt/lists/*
RUN rm -Rf /usr/share/doc
RUN rm -Rf /usr/share/man

RUN locale-gen en_US.UTF-8

RUN rm -rf /usr/lib/python3.12/EXTERNALLY-MANAGED

RUN rm -rf /sbin/init
RUN ln -s /lib/systemd/systemd /sbin/init

RUN rm -f /lib/systemd/system/multi-user.target.wants/getty.target

RUN systemctl enable ssh

RUN useradd -m forge
RUN useradd -m forge-pw

RUN echo "forge ALL=(ALL) NOPASSWD: ALL" >> /etc/sudoers
RUN echo "forge-pw ALL=(ALL) PASSWD: ALL" >> /etc/sudoers

RUN echo "forge:forge" | chpasswd
RUN echo "forge-pw:forge" | chpasswd

RUN mkdir -p /home/forge/.ssh
RUN mkdir -p /home/forge-pw/.ssh

RUN chmod 700 /home/forge/.ssh
RUN chmod 700 /home/forge-pw/.ssh

RUN sed -i \
    -e 's/#PubkeyAuthentication yes/PubkeyAuthentication yes/' \
    -e 's/#PasswordAuthentication yes/PasswordAuthentication yes/' \
    -e 's/#PermitRootLogin prohibit-password/PermitRootLogin no/' \
    -e 's|#AuthorizedKeysFile.*|AuthorizedKeysFile .ssh/authorized_keys|' \
    /etc/ssh/sshd_config

RUN echo "AuthorizedKeysFile .ssh/authorized_keys" >> /etc/ssh/ssh_config

RUN chown forge:forge /home/forge/.ssh
RUN chown forge-pw:forge-pw /home/forge-pw/.ssh

COPY ssh/authorized_keys /home/forge/.ssh/authorized_keys
COPY ssh/authorized_keys /home/forge-pw/.ssh/authorized_keys

RUN chmod 600 /home/forge/.ssh/authorized_keys
RUN chmod 600 /home/forge-pw/.ssh/authorized_keys

RUN chown forge:forge /home/forge/.ssh/authorized_keys
RUN chown forge-pw:forge-pw /home/forge-pw/.ssh/authorized_keys

EXPOSE 22

CMD ["/sbin/init"]