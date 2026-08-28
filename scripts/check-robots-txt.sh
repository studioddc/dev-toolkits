#!/usr/bin/env bash
#
# check-robots-txt.sh
#
# Fetches a site's robots.txt file and performs basic structural validation:
# confirms the file is reachable, checks for at least one User-agent block,
# reports Disallow and Allow directives, and lists any Sitemap directives
# found. Intended as a first-pass Technical SEO check, not a full parser.
#
# Usage:
#   ./check-robots-txt.sh https://example.com
#
# Requirements:
#   curl

set -euo pipefail

if [ "$#" -ne 1 ]; then
    echo "Usage: $0 <site-root-url>" >&2
    exit 1
fi

site_root="${1%/}"
robots_url="${site_root}/robots.txt"

echo "Robots.txt Validation Report"
echo "Source: $robots_url"
echo "----------------------------------------"

body_file=$(mktemp)
trap 'rm -f "$body_file"' EXIT

http_status=$(curl -s -o "$body_file" -w "%{http_code}" --max-time 15 "$robots_url")

if [ "$http_status" != "200" ]; then
    echo "robots.txt is not reachable (HTTP $http_status)." >&2
    exit 2
fi

user_agent_count=$(grep -ci '^user-agent:' "$body_file" || true)
disallow_count=$(grep -ci '^disallow:' "$body_file" || true)
allow_count=$(grep -ci '^allow:' "$body_file" || true)
sitemap_lines=$(grep -i '^sitemap:' "$body_file" || true)

echo "HTTP Status: $http_status"
echo "User-agent Directives Found: $user_agent_count"
echo "Disallow Directives Found: $disallow_count"
echo "Allow Directives Found: $allow_count"

if [ -n "$sitemap_lines" ]; then
    echo ""
    echo "Sitemap Directives:"
    echo "$sitemap_lines"
else
    echo ""
    echo "Warning: No Sitemap directive found in robots.txt." >&2
fi

if [ "$user_agent_count" -eq 0 ]; then
    echo ""
    echo "Warning: No User-agent directive found. File may not be a valid robots.txt." >&2
    exit 3
fi

if grep -qi '^user-agent: \*' "$body_file" && grep -qi '^disallow: /$' "$body_file"; then
    echo ""
    echo "Critical: 'Disallow: /' found for User-agent: * - this blocks the entire site from crawling." >&2
    exit 4
fi

echo ""
echo "Result: robots.txt is reachable and structurally valid."
