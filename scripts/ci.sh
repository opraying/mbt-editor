#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

export PATH="${HOME}/.moon/bin:${PATH}"

pkgs=(MarkdownCore HighlightCore DocCore RichtextCore EditorCore EditorView EditorUi)

echo "==> 1. moon fmt --check"
moon fmt --check "${pkgs[@]}"

echo "==> 2. moon check --deny-warn (native + js)"
moon check --deny-warn --target native "${pkgs[@]}"
moon check --deny-warn --target js "${pkgs[@]}"

echo "==> 3. moon test (native + js)"
moon test --target native "${pkgs[@]}"
moon test --target js "${pkgs[@]}"

if [ -d cmd/codegen ]; then
  echo "==> 4. cmd/codegen integration test (native)"
  (cd cmd/codegen && moon test --deny-warn --target native Codegen)
fi

echo "editor ci: PASS"
