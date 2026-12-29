#!/usr/bin/env bash
set -euo pipefail

matcher="$(dirname "$0")/../co-author-trailers.awk"
failures=0

expect_trailers() {
    local scenario=$1 message=$2 expected=$3 actual
    actual=$(printf '%s' "$message" | awk -f "$matcher")
    if [ "$actual" = "$expected" ]; then
        echo "ok $scenario"
        return
    fi
    echo "FAILED $scenario: expected [$expected], found [$actual]"
    failures=$((failures + 1))
}

expect_trailers a_co_author_trailer_is_refused_naming_its_line \
    $'feat: add x\n\nCo-Authored-By: Claude <noreply@anthropic.com>\n' \
    'Co-Authored-By: Claude <noreply@anthropic.com>'

expect_trailers a_co_author_trailer_in_lower_case_is_refused \
    $'feat: add x\n\nco-authored-by: A <a@example.com>\n' \
    'co-authored-by: A <a@example.com>'

expect_trailers a_co_author_trailer_in_upper_case_with_a_space_before_its_colon_is_refused \
    $'feat: add x\n\nCO-AUTHORED-BY : A <a@example.com>\n' \
    'CO-AUTHORED-BY : A <a@example.com>'

expect_trailers every_co_author_trailer_in_a_message_is_named \
    $'feat: add x\n\nCo-authored-by: A <a@example.com>\nCo-authored-by: B <b@example.com>\n' \
    $'Co-authored-by: A <a@example.com>\nCo-authored-by: B <b@example.com>'

expect_trailers a_message_with_no_co_author_trailer_is_accepted \
    $'feat: add x\n\nSigned-off-by: A <a@example.com>\n' \
    ''

expect_trailers a_subject_mentioning_a_co_author_trailer_is_accepted \
    $'fix: refuse a Co-Authored-By: trailer\n' \
    ''

expect_trailers a_body_mentioning_co_authoring_in_prose_is_accepted \
    $'fix: refuse co-authors\n\nCloud sessions add Co-Authored-By: Claude to a commit.\n' \
    ''

expect_trailers a_commented_out_co_author_line_is_accepted \
    $'fix: refuse co-authors\n\n# Co-Authored-By: A <a@example.com>\n' \
    ''

expect_trailers an_indented_co_author_line_is_accepted \
    $'fix: refuse co-authors\n\nReviewed-by: B\n   Co-Authored-By: A <a@example.com>\n' \
    ''

exit $((failures > 0))
