# Multilingual SEO and International SEO Notes

Working notes on structuring multilingual and international WordPress websites for Technical SEO. These notes reflect practical implementation patterns rather than a general theory of international SEO.

## URL Structure Options

- **Subdirectories** (`example.com/es/`, `example.com/en/`): Consolidates domain authority under one domain. Common choice for small and mid-sized multilingual sites and generally the most practical for WordPress with plugins such as Polylang.
- **Subdomains** (`es.example.com`): Allows more independent hosting or infrastructure per market, at the cost of splitting some domain signals.
- **Country Code Top-Level Domains** (`example.es`, `example.com`): Strongest signal for country targeting, highest operational overhead.

## Hreflang Implementation

- Every language and region variant of a page must list all other variants, including itself, in its `hreflang` annotations.
- Hreflang relationships must be reciprocal: if Page A references Page B, Page B must reference Page A back.
- Use an `x-default` entry for the version shown to users who do not match any specific language or region.
- Validate hreflang implementation with Google Search Console's International Targeting report or a dedicated crawler.

## Canonical URLs Across Languages

- Each language version should have its own self-referencing Canonical URL.
- Do not canonicalize translated pages back to a single "main" language version, as this removes them from independent indexing.

## Content and Metadata

- Translate metadata (titles, meta descriptions, Open Graph tags) rather than duplicating the source language.
- Avoid automated machine translation without editorial review for content intended to rank.
- Adjust keyword targeting per market rather than translating keywords literally.

## WordPress Implementation Notes

- Polylang and WPML are the most common plugins for managing multilingual content in WordPress.
- Confirm the chosen plugin generates correct hreflang tags automatically, and audit a sample of pages to confirm it.
- Confirm each language has its own sitemap entry or that the sitemap correctly represents all language variants.
- Review taxonomy translations (categories, tags) to avoid duplicate or inconsistent taxonomy structures across languages.

## Common Issues Found in Audits

- Missing reciprocal hreflang tags after adding a new language.
- Sitemaps that only include the default language.
- Duplicate content between very similar regional variants (for example, Spain Spanish and Latin American Spanish) without adequate differentiation or hreflang targeting.
- Redirects based on browser language that prevent search engines from crawling all language versions.
