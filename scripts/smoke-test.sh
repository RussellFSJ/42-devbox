#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
if (($# == 0)); then
    set -- 42-dev 42-codex 42-claude
fi
docker compose build "$@"
for service in "$@"; do
    echo "Testing $service"
    # Use the image entrypoint without mounting the workspace or agent homes.
    image=$(docker compose config --images "$service")
    docker run --rm -i "$image" bash -eu -o pipefail -s -- "$service" <<'TEST'
cd /tmp
printf 'int main(void) {return 0;}\n' > test.c
for compiler in cc gcc /usr/bin/clang-[0-9]*; do
    "$compiler" --version | head -n 1
    "$compiler" -Wall -Wextra -Werror test.c -o test
    ./test
done
c++ -std=c++98 -x c++ test.c -o test
./test
norminette --version
case "$1" in
    42-codex) node --version; codex --version ;;
    42-claude) claude --version ;;
    42-dev) ! command -v codex || exit 1
            ! command -v claude || exit 1 ;;
    *) exit 2 ;;
esac
TEST
done
