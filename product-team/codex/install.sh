#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'EOF'
Install the product-team Codex adapter.

Usage:
  product-team/codex/install.sh [target-project]
  product-team/codex/install.sh --global

Examples:
  ./product-team/codex/install.sh .
  ./product-team/codex/install.sh /path/to/project
  ./product-team/codex/install.sh --global
EOF
}

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PLUGIN_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
SKILL_SOURCE="${SCRIPT_DIR}/skills/product-team"
AGENTS_SOURCE="${SCRIPT_DIR}/AGENTS.product-team.md"

MODE="project"
TARGET_DIR="${1:-$(pwd)}"

case "${TARGET_DIR}" in
  -h|--help)
    usage
    exit 0
    ;;
  --global)
    MODE="global"
    ;;
esac

REQUIRED_SOURCE_PATHS=(
  "${SKILL_SOURCE}/SKILL.md"
  "${AGENTS_SOURCE}"
  "${PLUGIN_ROOT}/agents"
  "${PLUGIN_ROOT}/commands"
  "${PLUGIN_ROOT}/rules"
  "${PLUGIN_ROOT}/skills"
  "${PLUGIN_ROOT}/.claude-plugin"
)

for source_path in "${REQUIRED_SOURCE_PATHS[@]}"; do
  if [[ ! -e "${source_path}" ]]; then
    echo "Missing required source: ${source_path}" >&2
    exit 1
  fi
done

if [[ "${MODE}" == "global" ]]; then
  SKILL_DEST="${HOME}/.codex/skills/product-team"
  AGENTS_DEST_DIR="${HOME}/.codex"
else
  mkdir -p "${TARGET_DIR}"
  TARGET_DIR="$(cd "${TARGET_DIR}" && pwd)"
  SKILL_DEST="${TARGET_DIR}/.agents/skills/product-team"
  AGENTS_DEST_DIR="${TARGET_DIR}/.codex"
fi

mkdir -p "${SKILL_DEST}" "${AGENTS_DEST_DIR}"
cp -R "${SKILL_SOURCE}/." "${SKILL_DEST}/"
cp "${AGENTS_SOURCE}" "${AGENTS_DEST_DIR}/AGENTS.product-team.md"

REFERENCE_DEST="${SKILL_DEST}/references/claude-plugin"
mkdir -p "${REFERENCE_DEST}"
rm -rf \
  "${REFERENCE_DEST}/agents" \
  "${REFERENCE_DEST}/commands" \
  "${REFERENCE_DEST}/rules" \
  "${REFERENCE_DEST}/skills" \
  "${REFERENCE_DEST}/.claude-plugin"
cp -R "${PLUGIN_ROOT}/agents" "${REFERENCE_DEST}/agents"
cp -R "${PLUGIN_ROOT}/commands" "${REFERENCE_DEST}/commands"
cp -R "${PLUGIN_ROOT}/rules" "${REFERENCE_DEST}/rules"
cp -R "${PLUGIN_ROOT}/skills" "${REFERENCE_DEST}/skills"
cp -R "${PLUGIN_ROOT}/.claude-plugin" "${REFERENCE_DEST}/.claude-plugin"

cat <<EOF
Installed product-team Codex adapter.

Skill:
  ${SKILL_DEST}/SKILL.md

Source parity references:
  ${REFERENCE_DEST}

Supplement:
  ${AGENTS_DEST_DIR}/AGENTS.product-team.md

Restart Codex in the target project, then ask:
  product-team ask-po: Should we improve onboarding?
EOF
