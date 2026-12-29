#!/bin/bash

# Runs the documentation checks in parallel, without network access and without touching ./public.
#
# In contrast to scripts_hugo/check_links.sh, only internal links and anchors are checked. External links take
# minutes, and pages that are not published yet are always reported as missing there.
#
# Usage: check_docs.sh

set -uo pipefail

cd "$(git -C "$(dirname "${BASH_SOURCE[0]}")" rev-parse --show-toplevel)" || exit 1

# Not in /tmp: Hugo is installed as a snap and only sees a private /tmp, so the site would not arrive here.
tmp_dir=$(mktemp -d "$(git rev-parse --absolute-git-dir)/check_docs.XXXXXX") || exit 1
trap 'rm -rf "$tmp_dir"' EXIT
mkdir "$tmp_dir/site" "$tmp_dir/logs"

check_internal_links() {
    # The site config makes all links absolute (canonifyURLs), so that htmltest would skip them as external.
    HUGO_CANONIFYURLS=false hugo --buildFuture --baseURL / --destination "$tmp_dir/site" || return 1
    if [[ ! -f "$tmp_dir/site/index.html" ]]; then
        echo "Hugo did not write the site to $tmp_dir/site."
        return 1
    fi
    printf 'DirectoryPath: /test/\nCheckExternal: false\nOutputDir: /tmp/htmltest\n' > "$tmp_dir/htmltest.yml"
    local status=0
    docker run --rm --network=none \
        --volume "$tmp_dir/site:/test:ro" \
        --volume "$tmp_dir/htmltest.yml:/htmltest.yml:ro" \
        wjdp/htmltest --conf /htmltest.yml > "$tmp_dir/htmltest.log" 2>&1 || status=$?
    # The print pages repeat the findings of the normal pages, so they are only shown if there is nothing else.
    sed -E 's/\x1b\[[0-9;]*m//g' "$tmp_dir/htmltest.log" > "$tmp_dir/findings"
    if ! grep -- ' --- ' "$tmp_dir/findings" | grep -v 'index\.print\.html -->' | sort -u; then
        cat "$tmp_dir/findings"
    fi
    return $status
}

declare -A pids
run() {
    local name="$1"
    shift
    "$@" > "$tmp_dir/logs/$name" 2>&1 &
    pids[$name]=$!
}

run spelling ./scripts_hugo/check_spelling.sh
run translations ./scripts_hugo/missing_translations.sh
run descriptions ./scripts_hugo/missing_description.sh
run links check_internal_links

failed=0
for name in "${!pids[@]}"; do
    if wait "${pids[$name]}"; then
        echo "OK      $name"
    else
        echo "FAILED  $name"
        sed 's/^/    /' "$tmp_dir/logs/$name"
        failed=1
    fi
done
exit $failed
