#!/usr/bin/env bash
set -euo pipefail

repo="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
test_dir="$(mktemp -d "${TMPDIR:-/tmp}/dotfiles-commit-tests.XXXXXXXX")"
trap 'rm -rf "$test_dir"' EXIT

mkdir "$test_dir/remote.git" "$test_dir/work"
git init --bare "$test_dir/remote.git" >/dev/null
git -C "$test_dir/work" init -b main >/dev/null
git -C "$test_dir/work" config user.name "Dotfiles Test"
git -C "$test_dir/work" config user.email "dotfiles-test@example.invalid"
printf 'initial\n' > "$test_dir/work/file"
git -C "$test_dir/work" add file
git -C "$test_dir/work" commit -m initial >/dev/null
git -C "$test_dir/work" remote add origin "$test_dir/remote.git"
git -C "$test_dir/work" push -u origin main >/dev/null

printf 'committed locally\n' > "$test_dir/work/file"
git -C "$test_dir/work" add file
git -C "$test_dir/work" commit -m 'local commit' >/dev/null
[[ "$(git --git-dir="$test_dir/remote.git" rev-parse refs/heads/main)" != \
   "$(git -C "$test_dir/work" rev-parse HEAD)" ]]

DOTFILES_DIR="$test_dir/work" "$repo/bin/.local/bin/commit.sh" dot > "$test_dir/output"
grep -q 'No changes to commit' "$test_dir/output"
[[ "$(git --git-dir="$test_dir/remote.git" rev-parse refs/heads/main)" == \
   "$(git -C "$test_dir/work" rev-parse HEAD)" ]]

printf 'updated\n' > "$test_dir/work/file"
DOTFILES_DIR="$test_dir/work" "$repo/bin/.local/bin/commit.sh" dot > "$test_dir/output"
[[ "$(git --git-dir="$test_dir/remote.git" rev-parse refs/heads/main)" == \
   "$(git -C "$test_dir/work" rev-parse HEAD)" ]]

mkdir "$test_dir/mockbin"
cat > "$test_dir/mockbin/git" <<'EOF'
#!/usr/bin/env bash
if [[ "$1" == status ]]; then
    echo "simulated git status failure" >&2
    exit 1
fi
echo "$1" >> "$TEST_GIT_LOG"
EOF
chmod +x "$test_dir/mockbin/git"
if TEST_GIT_LOG="$test_dir/git.log" PATH="$test_dir/mockbin:$PATH" \
    DOTFILES_DIR="$test_dir/work" "$repo/bin/.local/bin/commit.sh" dot > "$test_dir/output" 2>&1; then
    echo "FAIL: git status failure was ignored" >&2
    exit 1
fi
grep -q 'simulated git status failure' "$test_dir/output"
[[ ! -e "$test_dir/git.log" ]]

echo "PASS: commit script pushes clean and changed trees and stops on status failure"
