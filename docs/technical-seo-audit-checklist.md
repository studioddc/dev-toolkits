# Technical SEO Audit Checklist

A structured checklist used as the basis for Technical SEO Audits on WordPress websites. This is a working reference, not an exhaustive academic list, and is meant to be adapted to the specific site under review.

## Crawling and Indexation

- Confirm `robots.txt` is reachable and does not block important sections of the site.
- Confirm `blog_public` (Search Engine Visibility) is enabled in WordPress Settings.
- Review Google Search Console Coverage and Indexing reports for excluded or error pages.
- Identify orphan pages with no internal links pointing to them.
- Confirm important pages are not blocked by `noindex` directives unintentionally.

## Website and URL Architecture

- Review URL structure for consistency and readability.
- Confirm the permalink structure is stable and not subject to unnecessary change.
- Check for duplicate content across parameterized URLs, tag archives, and pagination.
- Confirm Canonical URLs are present, correct, and self-referencing where appropriate.
- Review Taxonomy Architecture (categories, tags, custom taxonomies) for depth and clarity.

## Redirects

- Confirm legacy URLs redirect with HTTP 301 to their current equivalent.
- Check for redirect chains longer than one hop.
- Check for redirect loops.
- Confirm redirects preserve query parameters where relevant to tracking or functionality.

## Sitemaps

- Confirm the XML sitemap is reachable and referenced in `robots.txt`.
- Confirm the sitemap only includes indexable, canonical URLs.
- Confirm the sitemap is submitted in Google Search Console and Bing Webmaster Tools.
- For larger sites, confirm sitemap index structure is used correctly.

## Structured Data

- Validate structured data using Google's Rich Results Test or Schema.org validation tools.
- Confirm structured data types match the visible content on the page.
- Prioritize Organization, WebSite, BreadcrumbList, Article, and Product schema where relevant.

## Core Web Vitals and Performance

- Review Largest Contentful Paint (LCP), Interaction to Next Paint (INP), and Cumulative Layout Shift (CLS).
- Confirm images use appropriate dimensions, compression, and modern formats.
- Review render-blocking resources.
- Confirm caching and a CDN (such as Cloudflare) are configured appropriately.

## Multilingual and International SEO

- Confirm `hreflang` tags are implemented correctly and are reciprocal across language versions.
- Confirm each language version has its own canonical URL.
- Review URL structure for language and regional targeting (subdirectories, subdomains, or ccTLDs).
- Confirm sitemaps reflect all language versions.

## WordPress and WooCommerce Specific

- Review SEO plugin configuration (meta titles, meta descriptions, indexing rules).
- Confirm WooCommerce product and category URLs are clean and indexable.
- Review pagination handling on archive, category, and shop pages.
- Confirm image ALT text and file naming support Image SEO.

## Website Migrations

- Confirm a full URL mapping (old URL to new URL) exists before migration.
- Confirm redirects are implemented for every changed URL.
- Confirm Canonical URLs, sitemaps, and structured data are updated post-migration.
- Monitor Search Console for indexing and traffic changes after the migration.
