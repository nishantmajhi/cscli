<?php
// Course: CSC381 E-Commerce
// Unit 7: Optimizing E-commerce Systems - Search engine optimization: sitemap.xml and robots.txt
// Builds an XML sitemap (urlset with loc, lastmod, changefreq, priority) from the catalogue
// with XMLWriter, a sitemap index for large shops, an image sitemap entry, and a robots.txt
// that keeps crawlers out of cart/checkout/account pages and points to the sitemap.
// Run: php ec_sitemap_robots.php            (prints robots.txt and the sitemaps)
//      under php -S: ?file=sitemap.xml or ?file=robots.txt returns that file with the right Content-Type

$base = 'https://www.csitmart.example';
$categories = ['laptops' => '2026-12-01', 'mobiles' => '2026-11-28', 'accessories' => '2026-12-05', 'books' => '2026-10-10'];
$products = [
    ['slug' => 'lenovo-ideapad-3', 'cat' => 'laptops', 'updated' => '2026-12-07', 'image' => 'lenovo-ideapad-3.jpg', 'title' => 'Lenovo IdeaPad 3'],
    ['slug' => 'hp-pavilion-14', 'cat' => 'laptops', 'updated' => '2026-12-02', 'image' => 'hp-pavilion-14.jpg', 'title' => 'HP Pavilion 14'],
    ['slug' => 'samsung-galaxy-a35', 'cat' => 'mobiles', 'updated' => '2026-11-30', 'image' => 'galaxy-a35.jpg', 'title' => 'Samsung Galaxy A35'],
    ['slug' => 'wireless-mouse', 'cat' => 'accessories', 'updated' => '2026-12-05', 'image' => 'wireless-mouse.jpg', 'title' => 'Wireless Mouse'],
    ['slug' => 'web-technology-textbook', 'cat' => 'books', 'updated' => '2026-09-01', 'image' => 'web-tech-book.jpg', 'title' => 'Web Technology Textbook'],
];

function sitemap(string $base, array $categories, array $products): string
{
    $w = new XMLWriter();
    $w->openMemory();
    $w->setIndent(true);
    $w->startDocument('1.0', 'UTF-8');
    $w->startElement('urlset');
    $w->writeAttribute('xmlns', 'http://www.sitemaps.org/schemas/sitemap/0.9');
    $w->writeAttribute('xmlns:image', 'http://www.google.com/schemas/sitemap-image/1.1');

    $add = function (string $loc, string $lastmod, string $freq, string $priority, ?array $image = null) use ($w) {
        $w->startElement('url');
        $w->writeElement('loc', $loc);              // XMLWriter escapes & < > automatically
        $w->writeElement('lastmod', $lastmod);      // W3C date: helps crawlers revisit changed pages
        $w->writeElement('changefreq', $freq);
        $w->writeElement('priority', $priority);    // 0.0-1.0, relative to the other pages of this site
        if ($image) {
            $w->startElement('image:image');
            $w->writeElement('image:loc', $image[0]);
            $w->writeElement('image:title', $image[1]);
            $w->endElement();
        }
        $w->endElement();
    };
    $add("$base/", max($categories), 'daily', '1.0');
    foreach ($categories as $slug => $date) {
        $add("$base/$slug", $date, 'weekly', '0.8');
    }
    foreach ($products as $p) {
        $add("$base/{$p['cat']}/{$p['slug']}", $p['updated'], 'weekly', '0.6', ["$base/images/{$p['image']}", $p['title']]);
    }
    $add("$base/pages/about-us", '2026-01-15', 'yearly', '0.3');
    $w->endElement();
    $w->endDocument();
    return $w->outputMemory();
}

function sitemapIndex(string $base, array $files): string
{
    $x = new SimpleXMLElement('<sitemapindex xmlns="http://www.sitemaps.org/schemas/sitemap/0.9"/>');
    foreach ($files as $file => $date) {
        $s = $x->addChild('sitemap');
        $s->addChild('loc', "$base/$file");
        $s->addChild('lastmod', $date);
    }
    $dom = dom_import_simplexml($x)->ownerDocument;
    $dom->formatOutput = true;
    return $dom->saveXML();
}

function robots(string $base): string
{
    return implode("\n", [
        '# robots.txt: rules for well-behaved crawlers (not a security feature!)',
        'User-agent: *',
        'Disallow: /cart',
        'Disallow: /checkout',
        'Disallow: /account',
        'Disallow: /search?',          // endless combinations of search results waste crawl budget
        'Disallow: /*?sort=',
        'Allow: /',
        '',
        'User-agent: BadBot',
        'Disallow: /',
        '',
        "Sitemap: $base/sitemap.xml",
        '',
    ]);
}

$xml = sitemap($base, $categories, $products);
$file = $_GET['file'] ?? null;
if ($file === 'sitemap.xml') { header('Content-Type: application/xml; charset=utf-8'); echo $xml; exit; }
if ($file === 'robots.txt')  { header('Content-Type: text/plain; charset=utf-8'); echo robots($base); exit; }

echo "===== robots.txt =====\n", robots($base);
echo "\n===== sitemap.xml =====\n", $xml;

// Check: the sitemap is well-formed and every <loc> is an absolute URL under 50,000 entries / 50 MB
$doc = new DOMDocument();
$doc->loadXML($xml);
$locs = $doc->getElementsByTagNameNS('http://www.sitemaps.org/schemas/sitemap/0.9', 'loc');
$bad = 0;
foreach ($locs as $l) {
    if (!filter_var($l->textContent, FILTER_VALIDATE_URL) || !str_starts_with($l->textContent, $base)) $bad++;
}
printf("\nChecked: %d URLs, %d invalid, %d bytes (limits: 50,000 URLs and 50 MB per file)\n", $locs->length, $bad, strlen($xml));

echo "\n===== sitemap_index.xml (when a shop has more than 50,000 URLs) =====\n";
echo sitemapIndex($base, ['sitemap-products-1.xml' => '2026-12-07', 'sitemap-products-2.xml' => '2026-12-07', 'sitemap-categories.xml' => '2026-12-05']);
echo "\nSubmit the sitemap in Google Search Console / Bing Webmaster Tools, or let crawlers find it via robots.txt.\n";
