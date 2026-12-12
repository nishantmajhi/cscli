<?php
// Course: CSC381 E-Commerce
// Unit 6: Digital Marketing - E-mail marketing (and affiliate tracking links)
// Segments customers (RFM: recency, frequency, monetary), personalises one campaign
// template per segment (mail merge), adds UTM-tagged links and a signed one-click
// unsubscribe link, skips people who opted out, and reports opens/clicks/sales.
// Nothing is actually sent: the messages are printed. Run: php ec_email_marketing.php

$today = strtotime('2026-12-08');
$secret = 'demo-unsubscribe-secret';            // keep real secrets in configuration
$customers = [
    ['id' => 1, 'name' => 'Anita',   'email' => 'anita@example.com',   'last_order' => '2026-12-01', 'orders' => 9, 'spent' => 185000, 'opted_in' => true],
    ['id' => 2, 'name' => 'Bikash',  'email' => 'bikash@example.com',  'last_order' => '2026-06-15', 'orders' => 4, 'spent' => 52000,  'opted_in' => true],
    ['id' => 3, 'name' => 'Chandra', 'email' => 'chandra@example.com', 'last_order' => '2026-11-20', 'orders' => 1, 'spent' => 3200,   'opted_in' => true],
    ['id' => 4, 'name' => 'Dipa',    'email' => 'dipa@example.com',    'last_order' => '2025-12-30', 'orders' => 2, 'spent' => 8000,   'opted_in' => true],
    ['id' => 5, 'name' => 'Eshan',   'email' => 'eshan@example.com',   'last_order' => '2026-11-29', 'orders' => 6, 'spent' => 64000,  'opted_in' => false],
];

// ---- 1. RFM scoring (1-3 each) and segments ----
function rfm(array $c, int $today): array
{
    $days = ($today - strtotime($c['last_order'])) / 86400;
    $r = $days <= 30 ? 3 : ($days <= 180 ? 2 : 1);
    $f = $c['orders'] >= 5 ? 3 : ($c['orders'] >= 2 ? 2 : 1);
    $m = $c['spent'] >= 50000 ? 3 : ($c['spent'] >= 10000 ? 2 : 1);
    $segment = match (true) {
        $r === 3 && $f === 3        => 'VIP',
        $r === 3 && $f === 1        => 'New customer',
        $r === 1                    => 'Lapsed',
        default                     => 'At risk',
    };
    return [$r, $f, $m, $segment];
}

$templates = [
    'VIP'          => ['subject' => '{name}, your VIP early access to the Dashain sale', 'offer' => 'an extra 10% off with code VIP10', 'code' => 'VIP10'],
    'New customer' => ['subject' => 'Welcome back, {name}! Accessories for your new purchase', 'offer' => 'free delivery on your second order', 'code' => 'SECOND'],
    'At risk'      => ['subject' => 'We miss you, {name}', 'offer' => 'Rs. 500 off orders over Rs. 5,000', 'code' => 'MISSYOU'],
    'Lapsed'       => ['subject' => '{name}, it has been a while - 15% off to come back', 'offer' => '15% off everything', 'code' => 'COMEBACK15'],
];

function trackedLink(string $url, string $campaign, int $customerId): string
{
    return $url . '?' . http_build_query(['utm_source' => 'newsletter', 'utm_medium' => 'email', 'utm_campaign' => $campaign, 'cid' => $customerId]);
}
function unsubscribeLink(int $id, string $secret): string
{
    $sig = substr(hash_hmac('sha256', "unsub:$id", $secret), 0, 16);     // cannot be forged for another id
    return "https://www.csitmart.example/unsubscribe?id=$id&sig=$sig";
}

echo "Segments:\n";
$queue = [];
foreach ($customers as $c) {
    [$r, $f, $m, $seg] = rfm($c, $today);
    printf("  %-8s R%d F%d M%d -> %-13s %s\n", $c['name'], $r, $f, $m, $seg, $c['opted_in'] ? '' : '(opted out: will NOT be emailed)');
    if ($c['opted_in']) $queue[] = [$c, $seg];
}

// ---- 2. Mail merge ----
echo "\nMessages:\n";
foreach ($queue as [$c, $seg]) {
    $t = $templates[$seg];
    $subject = str_replace('{name}', $c['name'], $t['subject']);
    $link = trackedLink('https://www.csitmart.example/dashain-sale', 'dashain2026_' . strtolower(str_replace(' ', '_', $seg)), $c['id']);
    echo "  To: {$c['name']} <{$c['email']}>\n  Subject: $subject\n";
    echo "  Hi {$c['name']}, as a thank you we have {$t['offer']}. Shop now: $link\n";
    echo "  Unsubscribe: ", unsubscribeLink($c['id'], $secret), "\n";
    echo "  (header) List-Unsubscribe: <", unsubscribeLink($c['id'], $secret), ">\n\n";
}

// ---- 3. Verify an unsubscribe click ----
$clicked = parse_url(unsubscribeLink(3, $secret), PHP_URL_QUERY);
parse_str($clicked, $q);
$valid = hash_equals(substr(hash_hmac('sha256', "unsub:{$q['id']}", $secret), 0, 16), $q['sig']);
echo "Unsubscribe request for id {$q['id']}: ", $valid ? 'valid, customer opted out' : 'invalid', "\n";
echo "Forged request for id 1 with that signature: ",
    hash_equals(substr(hash_hmac('sha256', 'unsub:1', $secret), 0, 16), $q['sig']) ? 'valid' : 'rejected', "\n";

// ---- 4. Campaign report (numbers an email service returns) ----
$sent = 4000; $bounced = 120; $opens = 1150; $clicks = 310; $orders = 46; $revenue = 391000; $unsubs = 18;
$delivered = $sent - $bounced;
echo "\nCampaign report:\n";
printf("  Delivered %d (bounce rate %.1f%%)\n", $delivered, 100 * $bounced / $sent);
printf("  Open rate %.1f%% | Click rate %.1f%% | Click-to-open %.1f%%\n", 100 * $opens / $delivered, 100 * $clicks / $delivered, 100 * $clicks / $opens);
printf("  Orders %d (conversion %.1f%% of clicks) | Revenue Rs. %s | Revenue per email Rs. %.2f\n", $orders, 100 * $orders / $clicks, number_format($revenue), $revenue / $delivered);
printf("  Unsubscribe rate %.2f%%\n", 100 * $unsubs / $delivered);

// ---- 5. Affiliate marketing: a partner's tracking link and commission ----
$affiliate = ['id' => 'TECHBLOG42', 'rate' => 0.05];
echo "\nAffiliate link for a partner blog: https://www.csitmart.example/laptops/lenovo-ideapad-3?ref={$affiliate['id']}\n";
echo "  The shop stores ref in a 30-day cookie; orders placed within 30 days earn the partner commission.\n";
foreach ([72000, 1200] as $sale) {
    printf("  sale Rs. %s -> commission Rs. %s\n", number_format($sale), number_format($sale * $affiliate['rate'], 2));
}
