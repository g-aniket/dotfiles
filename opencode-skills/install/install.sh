#!/usr/bin/env bash
# Install or refresh the global OpenCode skills from upstream sources.
#
#   bash install/install.sh                 # clone/update + install
#   bash install/install.sh --skip-clone    # reuse ~/.cache/opencode-skills
#   bash install/install.sh --skills-root ~/.config/opencode/skills
#
# Layout it produces:
#   $SKILLS_ROOT/<skill-id>/SKILL.md
#   ~/.config/opencode/AGENTS.md          (only if absent)

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

SKILLS_ROOT="${SKILLS_ROOT:-$HOME/.config/opencode/skills}"
CACHE_DIR="${CACHE_DIR:-$HOME/.cache/opencode-skills}"
SKIP_CLONE=0

while [[ $# -gt 0 ]]; do
    case "$1" in
        --skip-clone) SKIP_CLONE=1 ;;
        --skills-root) SKILLS_ROOT="$2"; shift ;;
        --cache-dir)   CACHE_DIR="$2"; shift ;;
        -h|--help) sed -n '2,12p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'; exit 0 ;;
        *) echo "unknown argument: $1" >&2; exit 2 ;;
    esac
    shift
done

# repo | source path | installed id ("*" = every child dir containing a SKILL.md) | sparse
MANIFEST=(
    "obra/superpowers|skills/*|*|"
    "mattpocock/skills|skills/engineering/code-review|code-review|"
    "mattpocock/skills|skills/engineering/domain-modeling|domain-modeling|"
    "mattpocock/skills|skills/engineering/pr|pr|"
    "mattpocock/skills|skills/engineering/research|research|"
    "mattpocock/skills|skills/engineering/to-spec|to-spec|"
    "mattpocock/skills|skills/engineering/to-tickets|to-tickets|"
    "mattpocock/skills|skills/productivity/grilling|grilling|"
    "mattpocock/skills|skills/productivity/grill-me|grill-me|"
    "Nutlope/hallmark|skills/hallmark|hallmark|"
    "pbakaus/impeccable|.opencode/skills/impeccable|impeccable|"
    "Leonxlnx/taste-skill|skills/taste-skill|design-taste-frontend|"
    "chiruu12/OSS-Skills|skills/*|*|"
    "abullaisi/upwork-skills|upwork-client-messenger|upwork-client-messenger|"
    "abullaisi/upwork-skills|upwork-invitation-responder|upwork-invitation-responder|"
    "abullaisi/upwork-skills|upwork-job-qualifier|upwork-job-qualifier|"
    "abullaisi/upwork-skills|upwork-profile-optimizer|upwork-profile-optimizer|"
    "abullaisi/upwork-skills|upwork-proposal-writer|upwork-proposal-writer|"
    "alvindemesadev/boring-engineering|.|boring-engineering|"
    "anthropics/skills|skills/frontend-design|frontend-design|"
    "anthropics/skills|skills/pptx|pptx|"
    "anthropics/skills|skills/docx|docx|"
    "anthropics/skills|skills/xlsx|xlsx|"
    "anthropics/skills|skills/pdf|pdf|"
    "anthropics/skills|skills/webapp-testing|webapp-testing|"
    "anthropics/skills|skills/canvas-design|canvas-design|"
    "anthropics/skills|skills/brand-guidelines|brand-guidelines|"
    "anthropics/skills|skills/theme-factory|theme-factory|"
    "waybarrios/opencode-power-pack|skills/security-review|security-review|"
    "waybarrios/opencode-power-pack|skills/security-threat-model|security-threat-model|"
    "waybarrios/opencode-power-pack|skills/insecure-defaults|insecure-defaults|"
    "waybarrios/opencode-power-pack|skills/differential-review|differential-review|"
    "waybarrios/opencode-power-pack|skills/sharp-edges|sharp-edges|"
    "waybarrios/opencode-power-pack|skills/semgrep|semgrep|"
    "addyosmani/agent-skills|skills/accessibility-engineering|accessibility-engineering|"
    "addyosmani/agent-skills|skills/performance-optimization|performance-optimization|"
    "addyosmani/agent-skills|skills/api-and-interface-design|api-and-interface-design|"
    "addyosmani/agent-skills|skills/ci-cd-and-automation|ci-cd-and-automation|"
    "addyosmani/agent-skills|skills/shipping-and-launch|shipping-and-launch|"
    "coreyhaines31/marketingskills|skills/copywriting|copywriting|"
    "coreyhaines31/marketingskills|skills/launch|launch|"
    "coreyhaines31/marketingskills|skills/analytics|analytics|"
    "shadcn-ui/ui|skills/shadcn|shadcn|skills"
    "currents-dev/playwright-best-practices-skill|playwright-best-practices|playwright-best-practices|"
    "heygen-com/hyperframes|skills/hyperframes|hyperframes|skills"
    "heygen-com/hyperframes|skills/media-use|media-use|skills"
)

SUPERPOWERS_IDS=(brainstorming diagnosing-superpowers dispatching-parallel-agents executing-plans
    finishing-a-development-branch receiving-code-review requesting-code-review
    subagent-driven-development systematic-debugging test-driven-development using-git-worktrees
    using-superpowers verification-before-completion writing-plans writing-skills)

log() { printf '==> %s\n' "$*"; }

cache_path() { printf '%s/%s' "$CACHE_DIR" "$(printf '%s' "$1" | tr '/' '_' | sed 's/_/__/g')"; }

ensure_repo() {
    local repo="$1" sparse="$2" path
    path="$(cache_path "$repo")"
    if [[ $SKIP_CLONE -eq 1 ]]; then
        [[ -d "$path" ]] || { echo "cache miss for $repo ($path)" >&2; exit 1; }
        printf '%s' "$path"; return
    fi
    if [[ -d "$path/.git" ]]; then
        log "Updating $repo"
        git -C "$path" fetch --depth 1 --quiet origin
        git -C "$path" reset --hard --quiet FETCH_HEAD
    elif [[ -n "$sparse" ]]; then
        log "Cloning $repo (sparse: $sparse)"
        rm -rf "$path"
        git clone --depth 1 --filter=blob:none --sparse --quiet "https://github.com/$repo.git" "$path"
        git -C "$path" sparse-checkout set "$sparse"
    else
        log "Cloning $repo"
        rm -rf "$path"
        git clone --depth 1 --quiet "https://github.com/$repo.git" "$path"
    fi
    printf '%s' "$path"
}

copy_tree() {
    local src="$1" dst="$2"
    rm -rf "$dst"
    mkdir -p "$dst"
    if command -v rsync >/dev/null 2>&1; then
        rsync -a --exclude .git --exclude node_modules "$src"/ "$dst"/
    else
        cp -a "$src"/. "$dst"/
        rm -rf "$dst/.git"
    fi
}

mkdir -p "$SKILLS_ROOT" "$CACHE_DIR"

declare -A repo_cache=()
declare -a installed=()

for entry in "${MANIFEST[@]}"; do
    IFS='|' read -r repo from to sparse <<< "$entry"

    if [[ -z "${repo_cache[$repo]:-}" ]]; then
        repo_cache[$repo]="$(ensure_repo "$repo" "$sparse")"
    fi
    base="${repo_cache[$repo]}"

    if [[ "$from" == *'/*' ]]; then
        parent="$base/${from%/*}"
        shopt -s nullglob
        for dir in "$parent"/*/; do
            [[ -f "$dir/SKILL.md" ]] || continue
            id="$(basename "$dir")"
            copy_tree "${dir%/}" "$SKILLS_ROOT/$id"
            installed+=("$id")
        done
        shopt -u nullglob
        continue
    fi

    src="$base/$from"
    [[ -d "$src" ]] || { echo "missing source path: $src" >&2; exit 1; }
    id="${to/\*/}"
    copy_tree "$src" "$SKILLS_ROOT/$id"
    installed+=("$id")
done

# --- Superpowers namespace rewrite -------------------------------------------------
# "superpowers:<id>" -> "<id>" only for skills we actually install. The colon form is
# what makes this safe for docs/superpowers/ and .superpowers/sdd/ paths.
log "Patching Superpowers cross-references"
for id in "${SUPERPOWERS_IDS[@]}"; do
    [[ -d "$SKILLS_ROOT/$id" ]] || continue
    while IFS= read -r -d '' file; do
        for target in "${SUPERPOWERS_IDS[@]}"; do
            sed -i "s/superpowers:$target\b/$target/g" "$file"
        done
    done < <(find "$SKILLS_ROOT/$id" -type f \( -name '*.md' -o -name '*.txt' \) -print0)
done

# --- Personal skills ---------------------------------------------------------------
if [[ -d "$REPO_ROOT/local-skills" ]]; then
    log "Installing personal skills"
    shopt -s nullglob
    for dir in "$REPO_ROOT"/local-skills/*/; do
        [[ -f "$dir/SKILL.md" ]] || continue
        copy_tree "${dir%/}" "$SKILLS_ROOT/$(basename "$dir")"
        installed+=("$(basename "$dir")")
    done
    shopt -u nullglob
fi

# --- Global rules ------------------------------------------------------------------
CONFIG_ROOT="$(dirname "$SKILLS_ROOT")"
if [[ -f "$REPO_ROOT/AGENTS.md" && ! -f "$CONFIG_ROOT/AGENTS.md" ]]; then
    log "Writing $CONFIG_ROOT/AGENTS.md"
    cp "$REPO_ROOT/AGENTS.md" "$CONFIG_ROOT/AGENTS.md"
elif [[ -f "$CONFIG_ROOT/AGENTS.md" ]]; then
    log "Leaving existing $CONFIG_ROOT/AGENTS.md in place"
fi

log "Result"
printf '  %-32s %s\n' "skills root" "$SKILLS_ROOT"
printf '  %-32s %s\n' "installed this run" "${#installed[@]}"
printf '  %-32s %s\n' "skill folders now" "$(find "$SKILLS_ROOT" -maxdepth 2 -name SKILL.md | wc -l)"
