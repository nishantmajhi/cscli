<?php
// Course: CSC381 E-Commerce
// Unit 7: Optimizing E-commerce Systems - On-page SEO audit (what SEO tools check)
// Parses an HTML page with DOMDocument and scores it: title and meta description length,
// one h1 containing the keyword, heading order, keyword density, image alt text, internal
// vs external links, canonical, viewport, structured data and word count.
// Run: php ec_seo_page_analyzer.php [file.html] [keyword]   (default: a built-in sample page)
//      e.g. php ec_seo_page_analyzer.php ../html/ec_static_catalog.html laptop

$sample = <<<'HTML'
<!DOCTYPE html>
<html lang="en"><head>
<title>Buy Laptops Online in Nepal at Best Price | CSIT Mart</title>
<meta name="description" content="Shop laptops online in Nepal. Compare Lenovo, HP and Acer laptops with free delivery.">
<meta name="viewport" content="width=device-width, initial-scale=1">
</head><body>
<h1>Laptops</h1>
<h3>Top picks</h3>
<p>Find the best laptop for study and work. Our laptop range includes budget and gaming models.</p>
<img src="lenovo.jpg" alt="Lenovo IdeaPad 3 laptop"><img src="hp.jpg">
<a href="/laptops/lenovo-ideapad-3">Lenovo IdeaPad 3</a> <a href="/cart">click here</a>
<a href="https://www.example.com/review">Review</a>
<h1>Offers</h1>
</body></html>
HTML;

$file = $argv[1] ?? null;
$keyword = strtolower($argv[2] ?? 'laptop');
$html = $file ? file_get_contents($file) : $sample;
if ($html === false) exit("Cannot read $file\n");

libxml_use_internal_errors(true);                   // real-world HTML is rarely perfect
$doc = new DOMDocument();
$doc->loadHTML('<?xml encoding="UTF-8">' . $html);
$xp = new DOMXPath($doc);
$checks = [];
$add = function (string $name, bool $ok, string $detail, int $weight = 1) use (&$checks) {
    $checks[] = compact('name', 'ok', 'detail', 'weight');
};

$title = trim($xp->evaluate('string(//title)'));
$add('Title present, 30-60 chars', $title !== '' && mb_strlen($title) >= 30 && mb_strlen($title) <= 60, mb_strlen($title) . " chars: \"$title\"", 3);
$add('Keyword in title', str_contains(strtolower($title), $keyword), "keyword '$keyword'", 2);

$desc = trim($xp->evaluate('string(//meta[@name="description"]/@content)'));
$add('Meta description 70-160 chars', mb_strlen($desc) >= 70 && mb_strlen($desc) <= 160, mb_strlen($desc) . ' chars', 2);

$h1 = $xp->query('//h1');
$add('Exactly one h1', $h1->length === 1, "{$h1->length} found", 2);
$add('Keyword in h1', $h1->length > 0 && str_contains(strtolower($h1->item(0)->textContent), $keyword), $h1->length ? '"' . trim($h1->item(0)->textContent) . '"' : 'none');

// Headings should not skip levels (h1 -> h3 without h2)
$levels = [];
foreach ($xp->query('//h1|//h2|//h3|//h4|//h5|//h6') as $h) $levels[] = (int) $h->nodeName[1];
$skip = false;
for ($i = 1; $i < count($levels); $i++) if ($levels[$i] > $levels[$i - 1] + 1) $skip = true;
$add('Heading levels in order', !$skip, 'sequence h' . implode(' h', $levels));

// Keyword density: occurrences / words in the visible body text
$text = strtolower(preg_replace('/\s+/', ' ', $xp->evaluate('string(//body)')));
$words = str_word_count($text, 1);
$hits = count(array_filter($words, fn($w) => str_starts_with($w, $keyword)));
$density = $words ? 100 * $hits / count($words) : 0;
$add('Keyword density 0.5%-3%', $density >= 0.5 && $density <= 3, sprintf('%d of %d words = %.1f%% (higher looks like keyword stuffing)', $hits, count($words), $density));
$add('Enough content (>= 300 words)', count($words) >= 300, count($words) . ' words');

$imgs = $xp->query('//img');
$noAlt = $xp->query('//img[not(@alt) or normalize-space(@alt)=""]')->length;
$add('All images have alt text', $noAlt === 0, "{$noAlt} of {$imgs->length} images missing alt", 2);

$internal = $external = $vague = 0;
foreach ($xp->query('//a[@href]') as $a) {
    $href = $a->getAttribute('href');
    preg_match('~^https?://~', $href) ? $external++ : $internal++;
    if (in_array(strtolower(trim($a->textContent)), ['click here', 'here', 'read more', 'link'], true)) $vague++;
}
$add('Has internal links', $internal > 0, "$internal internal, $external external");
$add('Descriptive anchor text', $vague === 0, "$vague vague anchors like 'click here'");

$add('Canonical link', $xp->query('//link[@rel="canonical"]')->length === 1, 'prevents duplicate-content problems');
$add('Mobile viewport meta', $xp->query('//meta[@name="viewport"]')->length > 0, 'needed for mobile-first indexing', 2);
$add('Structured data (JSON-LD)', $xp->query('//script[@type="application/ld+json"]')->length > 0, 'enables rich results');
$add('html lang attribute', $xp->evaluate('string(/html/@lang)') !== '', 'lang="' . $xp->evaluate('string(/html/@lang)') . '"');

echo "On-page SEO report for ", $file ?: 'the built-in sample page', " (keyword: $keyword)\n\n";
$score = $max = 0;
foreach ($checks as $c) {
    printf("  [%s] %-32s %s\n", $c['ok'] ? 'PASS' : 'FAIL', $c['name'], $c['detail']);
    $max += $c['weight'];
    if ($c['ok']) $score += $c['weight'];
}
printf("\nScore: %d / %d (%.0f%%)\n", $score, $max, 100 * $score / $max);
echo "Off-page SEO (backlinks, social signals, brand mentions) cannot be measured from the page itself.\n";
