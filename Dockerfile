ARG UBUNTU_VERSION=22.04
FROM ubuntu:${UBUNTU_VERSION} AS dev

ARG GCC_VERSION=12
ARG CLANG_VERSION=12

ENV LANG=C.UTF-8 \
	LC_ALL=C.UTF-8

RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
	ca-certificates \
	curl \
	wget \
	git \
	zsh \
	vim \
	nano \
	less \
	file \
	tree \
	iproute2 \
	make \
	libc6-dev \
	dpkg-dev \
	"gcc-${GCC_VERSION}" \
	"g++-${GCC_VERSION}" \
	"clang-${CLANG_VERSION}" \
	cmake \
	pkg-config \
	libreadline-dev \
	libncurses-dev \
	gdb \
	valgrind \
	strace \
	python3 \
	python3-venv \
	python3-yaml \
	jq \
	unzip \
	zip \
	&& rm -rf /var/lib/apt/lists/*

RUN update-alternatives --install \
	/usr/bin/gcc gcc "/usr/bin/gcc-${GCC_VERSION}" 120 \
	&& update-alternatives --install \
	/usr/bin/g++ g++ "/usr/bin/g++-${GCC_VERSION}" 120 \
	&& update-alternatives --install /usr/bin/cc cc /usr/bin/gcc 120 \
	&& update-alternatives --install \
	/usr/bin/cpp cpp "/usr/bin/cpp-${GCC_VERSION}" 120 \
	&& update-alternatives --install /usr/bin/c++ c++ /usr/bin/g++ 120

COPY install-norminette.sh /tmp/install-norminette.sh

ARG NORMINETTE_VERSION=3.3.60
RUN bash /tmp/install-norminette.sh "${NORMINETTE_VERSION}" \
	&& rm /tmp/install-norminette.sh

WORKDIR /workspace

CMD ["/bin/bash"]

FROM dev AS codex

ARG NODE_MAJOR=22
ARG CODEX_VERSION=0.174.0

RUN curl -fsSL "https://deb.nodesource.com/setup_${NODE_MAJOR}.x" | bash - \
	&& apt-get install -y --no-install-recommends nodejs bubblewrap \
	&& npm install -g "@openai/codex@${CODEX_VERSION}" \
	&& rm -rf /root/.npm /var/lib/apt/lists/*

COPY agent-entrypoint.sh /usr/local/bin/agent-entrypoint.sh
ENTRYPOINT ["/bin/sh", "/usr/local/bin/agent-entrypoint.sh", "codex"]
CMD ["/bin/bash"]

FROM dev AS claude

ARG CLAUDE_VERSION=stable

RUN curl -fsSL https://claude.ai/install.sh -o /tmp/install-claude.sh \
	&& bash /tmp/install-claude.sh "${CLAUDE_VERSION}" \
	&& install -m 0755 /root/.local/bin/claude /usr/local/bin/claude \
	&& rm /tmp/install-claude.sh \
	&& rm -rf /root/.local/bin/claude /root/.local/share/claude

ENV HOME=/claude-home \
	DISABLE_AUTOUPDATER=1

RUN mkdir -m 0700 /claude-home && claude --version

COPY agent-entrypoint.sh /usr/local/bin/agent-entrypoint.sh
ENTRYPOINT ["/bin/sh", "/usr/local/bin/agent-entrypoint.sh", "claude"]
CMD ["/bin/bash"]
