<?php
// Course: CSC381 E-Commerce
// Unit 7: Optimizing E-commerce Systems - Using Google Analytics / social media analytics (the ideas)
// Computes the reports an analytics tool shows from raw page-view events: page views,
// unique visitors, sessions (30-minute inactivity rule), pages per session, average session
// duration, bounce rate, top pages, traffic sources from referrers and UTM tags, device
// split, goal conversion rate and a social post engagement report.
// Run: php ec_web_analytics.php

// Events as an analytics tag (gtag.js) would collect them: time, visitor id (cookie), page, referrer, device
$raw = <<<'CSV'
2026-12-08 09:00:05,v1,/,https://www.google.com/search?q=laptop+nepal,mobile
2026-12-08 09:01:10,v1,/laptops,,mobile
2026-12-08 09:03:40,v1,/laptops/lenovo-ideapad-3,,mobile
2026-12-08 09:05:00,v1,/cart,,mobile
2026-12-08 09:06:30,v1,/checkout/thank-you,,mobile
2026-12-08 09:10:00,v2,/laptops,https://www.facebook.com/,mobile
2026-12-08 09:20:00,v3,/?utm_source=newsletter&utm_medium=email&utm_campaign=dashain,,desktop
2026-12-08 09:21:30,v3,/mobiles,,desktop
2026-12-08 09:25:00,v3,/mobiles/galaxy-a35,,desktop
2026-12-08 10:15:00,v3,/mobiles/galaxy-a35,,desktop
2026-12-08 10:17:00,v3,/cart,,desktop
2026-12-08 09:30:00,v4,/blog/best-laptops-2026,https://www.bing.com/search?q=best+laptops,desktop
2026-12-08 09:45:00,v5,/,,tablet
2026-12-08 09:46:00,v5,/books,,tablet
2026-12-08 11:00:00,v6,/laptops/hp-pavilion-14,https://twitter.com/,mobile
2026-12-08 11:02:00,v6,/cart,,mobile
2026-12-08 11:04:00,v6,/checkout/thank-you,,mobile
2026-12-08 12:00:00,v7,/,https://www.techblog.example/review,desktop
CSV;

$events = [];
foreach (explode("\n", trim($raw)) as $line) {
    [$time, $visitor, $url, $ref, $device] = str_getcsv($line);
    $events[] = ['t' => strtotime($time), 'v' => $visitor, 'url' => $url, 'path' => parse_url($url, PHP_URL_PATH), 'ref' => $ref, 'device' => $device];
}
usort($events, fn($a, $b) => [$a['v'], $a['t']] <=> [$b['v'], $b['t']]);

// ---- Sessions: a new session starts after 30 minutes without activity ----
$sessions = [];
$last = [];
foreach ($events as $e) {
    if (!isset($last[$e['v']]) || $e['t'] - $last[$e['v']] > 30 * 60) {
        $sessions[] = ['v' => $e['v'], 'events' => [], 'source' => null, 'device' => $e['device']];
    }
    $sessions[array_key_last($sessions)]['events'][] = $e;
    $last[$e['v']] = $e['t'];
}

/** Traffic source of a session from its first hit: UTM tags win, then the referrer. */
function source(array $first): string
{
    parse_str((string) parse_url($first['url'], PHP_URL_QUERY), $q);
    if (isset($q['utm_source'])) return "{$q['utm_source']} / {$q['utm_medium']} (campaign {$q['utm_campaign']})";
    if ($first['ref'] === '') return '(direct) / (none)';
    $host = preg_replace('/^www\./', '', parse_url($first['ref'], PHP_URL_HOST));
    if (preg_match('/google|bing|yahoo|duckduckgo/', $host)) return "$host / organic";
    if (preg_match('/facebook|twitter|instagram|linkedin|pinterest|tiktok/', $host)) return "$host / social";
    return "$host / referral";
}

$pageviews = count($events);
$visitors = count(array_unique(array_column($events, 'v')));
$bounces = 0;
$duration = 0;
$conversions = 0;
$sources = [];
$devices = [];
foreach ($sessions as $s) {
    $n = count($s['events']);
    if ($n === 1) $bounces++;                                   // single-page session
    $duration += end($s['events'])['t'] - $s['events'][0]['t'];
    if (in_array('/checkout/thank-you', array_column($s['events'], 'path'), true)) $conversions++;   // goal: purchase
    $src = source($s['events'][0]);
    $sources[$src] = ($sources[$src] ?? 0) + 1;
    $devices[$s['device']] = ($devices[$s['device']] ?? 0) + 1;
}
$ns = count($sessions);

echo "Overview\n";
printf("  Page views %d | Unique visitors %d | Sessions %d\n", $pageviews, $visitors, $ns);
printf("  Pages / session %.2f | Avg. session duration %s | Bounce rate %.1f%%\n", $pageviews / $ns, gmdate('i:s', intdiv($duration, $ns)), 100 * $bounces / $ns);
printf("  Goal 'purchase' conversions %d -> conversion rate %.1f%% of sessions\n", $conversions, 100 * $conversions / $ns);

echo "\nTop pages\n";
$pages = array_count_values(array_column($events, 'path'));
arsort($pages);
foreach (array_slice($pages, 0, 5, true) as $p => $n) printf("  %-28s %d\n", $p, $n);

echo "\nTraffic sources (sessions)\n";
arsort($sources);
foreach ($sources as $src => $n) printf("  %-50s %d\n", $src, $n);

echo "\nDevices\n";
foreach ($devices as $d => $n) printf("  %-8s %5.1f%%\n", $d, 100 * $n / $ns);

echo "\nPath of each converting session\n";
foreach ($sessions as $s) {
    $paths = array_column($s['events'], 'path');
    if (in_array('/checkout/thank-you', $paths, true)) echo "  {$s['v']}: ", implode(' > ', $paths), "\n";
}

// ---- Social media analytics: engagement per post ----
$posts = [
    ['Dashain sale 20% off laptops', 'facebook', 15000, 420, 85, 60, 310],
    ['Unboxing Galaxy A35 video', 'facebook', 22000, 980, 140, 210, 540],
    ['Student discount thread', 'twitter', 8000, 150, 40, 95, 120],
    ['Desk setup inspiration board', 'pinterest', 12000, 300, 10, 180, 260],
];
echo "\nSocial media posts (engagement rate = (likes + comments + shares) / reach)\n";
printf("  %-30s %-9s %6s %8s %6s\n", 'Post', 'Network', 'Reach', 'Engage%', 'Clicks');
foreach ($posts as [$title, $net, $reach, $likes, $comments, $shares, $clicks]) {
    printf("  %-30s %-9s %6d %8.2f %6d\n", $title, $net, $reach, 100 * ($likes + $comments + $shares) / $reach, $clicks);
}
echo "\nTo collect real data: add the Google Analytics tag (gtag.js) to every page, tag campaign links\n",
     "with utm_source/utm_medium/utm_campaign, and mark /checkout/thank-you as a conversion event.\n";
