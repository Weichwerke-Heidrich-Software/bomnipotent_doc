#!/bin/bash

# Prints which commits of BOMnipotent and its in-house libraries are not yet covered by a documented release.
#
# The libraries are pinned by tag in bomnipotent/Cargo.toml. Only what lies between the pin of the base version
# and the current pin reaches the user, so these pins define the ranges.
#
# Usage: change_ranges.sh [base ref of bomnipotent]
#   Default base: the newest release tag that has a changelog page and is an ancestor of HEAD.

set -euo pipefail

doc_repo="$(git -C "$(dirname "${BASH_SOURCE[0]}")" rev-parse --show-toplevel)"
git_dir="${BOMNIPOTENT_SIBLINGS:-$(dirname "$doc_repo")}"
main_repo="$git_dir/bomnipotent"
libraries=(db_server_base product_utils wwh_core_utils)

for repo in bomnipotent "${libraries[@]}"; do
    if ! git -C "$git_dir/$repo" rev-parse --git-dir > /dev/null 2>&1; then
        echo "Repository not found: $git_dir/$repo" >&2
        exit 1
    fi
done

newest_documented_tag() {
    local tag
    while read -r tag; do
        if compgen -G "$doc_repo/content/changelog/*_${tag//./-}.en.md" > /dev/null; then
            echo "$tag"
            return
        fi
    done < <(git -C "$main_repo" tag --merged HEAD --list 'v*' --sort=-version:refname)
    echo "No documented release tag found, pass a base ref." >&2
    return 1
}

# Prints the tag that the given library is pinned to in bomnipotent/Cargo.toml at the given ref.
pinned_tag() {
    local library="$1" ref="$2" tag
    tag=$(git -C "$main_repo" show "$ref:Cargo.toml" | sed -nE "s/^$library = .*tag = \"([^\"]+)\".*/\1/p")
    if [[ -z "$tag" ]]; then
        echo "No tag pinned for $library in Cargo.toml at $ref" >&2
        return 1
    fi
    echo "$tag"
}

print_range() {
    local repo="$1" from="$2" to="$3" path="$git_dir/$1"
    echo "== $repo: $from..$to"
    git -C "$path" log --format='%h %ad %s' --date=short "$from..$to"
    echo
}

base="${1:-$(newest_documented_tag)}"
git -C "$main_repo" rev-parse --verify --quiet "$base^{commit}" > /dev/null || { echo "Unknown ref: $base" >&2; exit 1; }

echo "bomnipotent branch: $(git -C "$main_repo" branch --show-current)"
echo "bomnipotent version: $(git -C "$main_repo" show HEAD:Cargo.toml | sed -nE 's/^version = "(.*)"/\1/p')"
echo "newest changelog page: $(basename "$(find "$doc_repo/content/changelog" -name '[0-9]*.en.md' | sort | head -1)")"
echo

print_range bomnipotent "$base" HEAD
for library in "${libraries[@]}"; do
    old=$(pinned_tag "$library" "$base")
    new=$(pinned_tag "$library" HEAD)
    print_range "$library" "$old" "$new"
    unshipped=$(git -C "$git_dir/$library" rev-list --count "$new..HEAD")
    if [[ "$unshipped" -gt 0 ]]; then
        echo "($unshipped newer commits in $library are not used by bomnipotent yet, do not document them)"
        echo
    fi
done

for repo in bomnipotent "${libraries[@]}"; do
    if [[ -n "$(git -C "$git_dir/$repo" status --porcelain)" ]]; then
        echo "Note: $repo has uncommitted changes, which are not part of the ranges."
    fi
done
