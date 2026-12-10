#!/usr/bin/env bash
#
# wp-seo-inspect.sh
#
# Runs a set of read-only WP-CLI commands that surface common Technical SEO
# risk points on a WordPress installation: search engine visibility,
# permalink structure, active SEO plugin state, and post counts by status.
# This script does not modify anything. It must be run from the WordPress
# root directory (where wp-config.php resides) or with --path pointing to it.
#
# Usage:
#   ./wp-seo-inspect.sh
#   ./wp-seo-inspect.sh --path=/path/to/wordpress
#
# Requirements:
#   WP-CLI installed and available on PATH (https://wp-cli.org)
#   A working WordPress installation with database access

set -euo pipefail

WP_PATH_ARG="${1:-}"

if ! command -v wp >/dev/null 2>&1; then
    echo "WP-CLI is not installed or not available on PATH. See https://wp-cli.org." >&2
    exit 1
fi

echo "WordPress Technical SEO Inspection"
echo "----------------------------------------"

echo ""
echo "Search Engine Visibility (blog_public option):"
echo "  0 = discourages search engines, 1 = visible to search engines"
wp option get blog_public $WP_PATH_ARG

echo ""
echo "Permalink Structure:"
wp option get permalink_structure $WP_PATH_ARG

echo ""
echo "Site URL and Home URL (should normally match):"
wp option get siteurl $WP_PATH_ARG
wp option get home $WP_PATH_ARG

echo ""
echo "Active Plugins (checking for common SEO plugins):"
wp plugin list --status=active --field=name $WP_PATH_ARG | grep -iE 'seo|yoast|rankmath|polylang|wpml' || echo "  No common SEO or multilingual plugin detected among active plugins."

echo ""
echo "Post Counts by Status (post type: post):"
wp post list --post_type=post --format=count --post_status=publish $WP_PATH_ARG | xargs echo "  Published:"
wp post list --post_type=post --format=count --post_status=draft $WP_PATH_ARG | xargs echo "  Draft:"

echo ""
echo "Page Counts by Status (post type: page):"
wp post list --post_type=page --format=count --post_status=publish $WP_PATH_ARG | xargs echo "  Published:"

echo ""
echo "Registered Taxonomies:"
wp taxonomy list --fields=name,object_type $WP_PATH_ARG

echo ""
echo "----------------------------------------"
echo "Inspection complete. This is a read-only summary; review each value"
echo "against your intended Technical SEO configuration before making changes."
