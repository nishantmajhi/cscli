<?php
// Course: CSC381 E-Commerce
// Unit 7: Optimizing E-commerce Systems - On-page SEO for product pages
// Generates everything search engines and social sites read from a product page: a
// keyword-first <title> (<= 60 chars), meta description (<= 160), canonical URL with a
// clean slug, robots, Open Graph and Twitter card tags, breadcrumb and Product JSON-LD
// structured data (price, availability, rating), plus a semantic h1 and image alt text.
// Run: php ec_seo_meta_tags.php [product-id]  (prints the page)  or under php -S: ?id=2

$site = ['name' => 'CSIT Mart', 'url' => 'https://www.csitmart.example', 'twitter' => '@csitmart'];
$products = [
    1 => ['name' => 'Lenovo IdeaPad 3 Laptop (Core i5, 8GB RAM, 512GB SSD)', 'brand' => 'Lenovo', 'category' => 'Laptops',
          'price' => 72000, 'stock' => 6, 'rating' => 4.3, 'reviews' => 58, 'sku' => 'LEN-IP3-I5',
          'desc' => 'Lenovo IdeaPad 3 with Intel Core i5, 8 GB RAM and 512 GB SSD. Fast boot, full HD 15.6 inch screen, ideal for students and office work. Free delivery in Kathmandu valley.'],
    2 => ['name' => 'Wireless Mouse', 'brand' => 'Logitech', 'category' => 'Accessories', 'price' => 1200, 'stock' => 0,
          'rating' => 4.1, 'reviews' => 12, 'sku' => 'LOG-M185', 'desc' => 'Silent wireless mouse with 18-month battery life.'],
];
$id = (int) ($_GET['id'] ?? $argv[1] ?? 1);
$p = $products[$id] ?? $products[1];

function slug(string $s): string { return trim(preg_replace('/[^a-z0-9]+/', '-', strtolower($s)), '-'); }
function e(string $s): string { return htmlspecialchars($s, ENT_QUOTES, 'UTF-8'); }

/** Cut text to a limit at a word boundary and add an ellipsis. */
function fit(string $text, int $max): string
{
    if (mb_strlen($text) <= $max) return $text;
    $cut = mb_substr($text, 0, $max - 1);
    return rtrim(mb_substr($cut, 0, (int) mb_strrpos($cut, ' ')), ' ,.-') . '…';
}

$url = "{$site['url']}/" . slug($p['category']) . '/' . slug($p['name']);          // descriptive, lowercase, hyphens
$suffix = " - Rs. " . number_format($p['price']) . " | {$site['name']}";
$title = fit($p['name'], 60 - mb_strlen($suffix)) . $suffix;       // shorten the name, keep price and brand
$description = fit($p['desc'], 160);
$image = "{$site['url']}/images/" . slug($p['name']) . '.jpg';
$inStock = $p['stock'] > 0;

$jsonLd = [
    '@context' => 'https://schema.org',
    '@type' => 'Product',
    'name' => $p['name'],
    'sku' => $p['sku'],
    'brand' => ['@type' => 'Brand', 'name' => $p['brand']],
    'description' => $p['desc'],
    'image' => $image,
    'aggregateRating' => ['@type' => 'AggregateRating', 'ratingValue' => $p['rating'], 'reviewCount' => $p['reviews']],
    'offers' => ['@type' => 'Offer', 'url' => $url, 'priceCurrency' => 'NPR', 'price' => $p['price'],
                 'availability' => 'https://schema.org/' . ($inStock ? 'InStock' : 'OutOfStock')],
];
$breadcrumb = [
    '@context' => 'https://schema.org', '@type' => 'BreadcrumbList',
    'itemListElement' => [
        ['@type' => 'ListItem', 'position' => 1, 'name' => 'Home', 'item' => $site['url']],
        ['@type' => 'ListItem', 'position' => 2, 'name' => $p['category'], 'item' => "{$site['url']}/" . slug($p['category'])],
        ['@type' => 'ListItem', 'position' => 3, 'name' => $p['name']],
    ],
];
$json = fn($d) => json_encode($d, JSON_PRETTY_PRINT | JSON_UNESCAPED_SLASHES | JSON_UNESCAPED_UNICODE);
?>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <!-- Title: main keyword first, unique per page, about 50-60 characters (<?= mb_strlen($title) ?> here) -->
    <title><?= e($title) ?></title>
    <!-- Description: the snippet under the link in results, up to ~160 characters (<?= mb_strlen($description) ?> here) -->
    <meta name="description" content="<?= e($description) ?>">
    <!-- One canonical URL so ?sort=... or ?ref=... copies do not compete with each other -->
    <link rel="canonical" href="<?= e($url) ?>">
    <!-- Out-of-stock pages stay indexed; thin pages like cart/checkout would use noindex -->
    <meta name="robots" content="index, follow">
    <!-- Open Graph: how the link looks when shared on Facebook/LinkedIn -->
    <meta property="og:type" content="product">
    <meta property="og:title" content="<?= e($p['name']) ?>">
    <meta property="og:description" content="<?= e($description) ?>">
    <meta property="og:url" content="<?= e($url) ?>">
    <meta property="og:image" content="<?= e($image) ?>">
    <meta property="og:site_name" content="<?= e($site['name']) ?>">
    <meta property="product:price:amount" content="<?= $p['price'] ?>">
    <meta property="product:price:currency" content="NPR">
    <!-- Twitter / X card -->
    <meta name="twitter:card" content="summary_large_image">
    <meta name="twitter:site" content="<?= e($site['twitter']) ?>">
    <meta name="twitter:title" content="<?= e($p['name']) ?>">
    <meta name="twitter:image" content="<?= e($image) ?>">
    <!-- Structured data: lets search engines show price, stock and stars (rich results) -->
    <script type="application/ld+json">
<?= $json($jsonLd) ?>

    </script>
    <script type="application/ld+json">
<?= $json($breadcrumb) ?>

    </script>
</head>
<body>
    <nav aria-label="Breadcrumb"><a href="/">Home</a> &gt; <a href="/<?= slug($p['category']) ?>"><?= e($p['category']) ?></a> &gt; <?= e($p['name']) ?></nav>
    <main>
        <!-- Exactly one h1 containing the main keyword -->
        <h1><?= e($p['name']) ?></h1>
        <!-- Descriptive alt text helps image search and accessibility -->
        <img src="<?= e($image) ?>" alt="<?= e($p['brand'] . ' ' . $p['name']) ?>" width="600" height="400" loading="lazy">
        <p><?= e($p['desc']) ?></p>
        <p>Price: Rs. <?= number_format($p['price']) ?> - <?= $inStock ? 'In stock' : 'Out of stock' ?></p>
        <h2>Specifications</h2>
        <p>Internal links with descriptive anchor text: <a href="/<?= slug($p['category']) ?>">more <?= e(strtolower($p['category'])) ?></a></p>
    </main>
</body>
</html>
