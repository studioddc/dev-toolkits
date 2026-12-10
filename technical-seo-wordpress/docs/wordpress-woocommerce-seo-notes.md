# WordPress and WooCommerce SEO Notes

Practical notes on Technical SEO considerations specific to WordPress and WooCommerce, intended as a reference alongside the general Technical SEO Audit Checklist in this repository.

## WordPress Core Considerations

- Confirm the permalink structure avoids query-string-based URLs (`?p=123`) in favor of readable, static paths.
- Review Custom Post Types and Custom Taxonomies to confirm their archive pages are intentionally indexable or intentionally excluded.
- Audit `noindex` usage across templates, especially archive, search results, and internal utility pages that should not be indexed.
- Confirm image uploads use descriptive file names and ALT text rather than default camera or CMS-generated file names.
- Review the XML sitemap output by the SEO plugin in use and confirm it reflects the current site structure.

## WooCommerce Considerations

- **Product URLs**: Keep them clean and stable. Avoid unnecessary category prefixes that get restructured frequently, since each restructuring requires a new redirect layer.
- **Category Architecture**: Design category and subcategory structure around how customers actually search, not only around internal merchandising needs.
- **Pagination**: Confirm paginated category and shop pages use correct `rel="next"` and `rel="prev"` handling or are otherwise structured so paginated pages do not compete with page one for the same keywords.
- **Out-of-Stock and Discontinued Products**: Define a clear policy (redirect, keep indexed with alternatives, or noindex) rather than leaving dead product pages indexed indefinitely.
- **Product Variations**: Confirm variation URLs, when present, do not create duplicate content against the parent product.
- **Structured Data**: Confirm Product schema includes price, availability, and review data accurately, since inaccurate structured data can affect Search Console health and rich result eligibility.
- **Filtered and Faceted Navigation**: Confirm filter combinations do not generate large volumes of indexable, near-duplicate URLs.

## Performance Considerations Specific to WooCommerce

- Product image galleries are frequently the largest contributor to page weight; confirm responsive image sizes and compression are applied.
- Review the number of active plugins on product and checkout pages, since WooCommerce sites often accumulate plugin-driven scripts that affect Core Web Vitals.
- Confirm cart and checkout pages are excluded from caching layers that would otherwise serve outdated cart state.

## Migration and Restructuring Notes

- Any change to product or category URL structure requires a full redirect map before deployment.
- Re-validate structured data and sitemaps immediately after a WooCommerce catalog migration or replatform.
