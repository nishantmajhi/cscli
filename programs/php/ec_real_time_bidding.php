<?php
// Course: CSC381 E-Commerce
// Unit 6: Digital Marketing - Ad targeting, advertising exchanges, programmatic advertising
// and real-time bidding (RTB)
// For each page view the ad exchange sends a bid request (user segment, location, device,
// page category); each advertiser's bidding engine checks its targeting rules, budget and
// frequency cap and bids (CPM); the exchange runs a second-price auction and the winner's
// ad is shown. A day of 12 impressions is simulated, then a campaign report is printed.
// Run: php ec_real_time_bidding.php

mt_srand(42);   // fixed seed: the same "random" traffic every run

$advertisers = [
    'LaptopShop' => ['target' => ['interest' => ['tech', 'students'], 'device' => ['desktop', 'mobile'], 'city' => ['Kathmandu', 'Lalitpur']],
                     'base_cpm' => 180, 'budget' => 1.00, 'cap' => 2],
    'TravelCo'   => ['target' => ['interest' => ['travel'], 'device' => ['mobile'], 'city' => ['Kathmandu', 'Pokhara']],
                     'base_cpm' => 220, 'budget' => 0.60, 'cap' => 3],
    'FoodApp'    => ['target' => ['interest' => ['food', 'students', 'travel'], 'device' => ['mobile'], 'city' => ['Kathmandu', 'Lalitpur', 'Pokhara']],
                     'base_cpm' => 120, 'budget' => 0.80, 'cap' => 4],
    'BankLoan'   => ['target' => ['interest' => ['finance', 'tech'], 'device' => ['desktop'], 'city' => ['Kathmandu']],
                     'base_cpm' => 260, 'budget' => 0.50, 'cap' => 2],
];
// Budgets are in Rs. for this short simulation (prices are per 1000 impressions, so 1 view costs CPM/1000)
$users = [
    'u1' => ['interest' => 'tech', 'city' => 'Kathmandu', 'device' => 'desktop'],
    'u2' => ['interest' => 'travel', 'city' => 'Pokhara', 'device' => 'mobile'],
    'u3' => ['interest' => 'students', 'city' => 'Lalitpur', 'device' => 'mobile'],
    'u4' => ['interest' => 'food', 'city' => 'Kathmandu', 'device' => 'mobile'],
];
$floor = 100;                                   // publisher's minimum CPM
$spent = array_fill_keys(array_keys($advertisers), 0.0);
$won = array_fill_keys(array_keys($advertisers), 0);
$freq = [];                                     // impressions per advertiser per user
$publisherRevenue = 0.0;

/** The advertiser's bidding engine: return a CPM bid or null (no bid). */
function bid(array $a, string $name, array $req, array $spent, array $freq): ?float
{
    $t = $a['target'];
    if (!in_array($req['interest'], $t['interest'], true)) return null;     // behavioural targeting
    if (!in_array($req['device'], $t['device'], true)) return null;         // device targeting
    if (!in_array($req['city'], $t['city'], true)) return null;             // geo / local targeting
    if (($freq[$name][$req['user']] ?? 0) >= $a['cap']) return null;        // frequency cap
    if ($spent[$name] + $a['base_cpm'] / 1000 > $a['budget']) return null;  // budget pacing
    $bid = $a['base_cpm'];
    if ($req['page'] === 'tech-review' && in_array('tech', $t['interest'], true)) $bid *= 1.3;  // contextual boost
    if ($req['retarget'] && $req['retarget'] === $name) $bid *= 1.5;       // user visited this advertiser before
    return round($bid * (0.9 + mt_rand(0, 20) / 100), 2);                  // small random shading
}

echo "Impression log (second-price auction, floor CPM Rs. $floor):\n";
$pages = ['tech-review', 'travel-blog', 'news', 'recipes'];
for ($i = 1; $i <= 12; $i++) {
    $uid = array_rand($users);
    $req = $users[$uid] + ['user' => $uid, 'page' => $pages[array_rand($pages)], 'retarget' => $uid === 'u1' ? 'LaptopShop' : null];
    $bids = [];
    foreach ($advertisers as $name => $a) {
        $b = bid($a, $name, $req, $spent, $freq);
        if ($b !== null && $b >= $floor) $bids[$name] = $b;
    }
    arsort($bids);
    if (!$bids) {
        printf("  #%02d %s %-9s %-7s %-11s no eligible bids -> house ad\n", $i, $uid, $req['city'], $req['device'], $req['page']);
        continue;
    }
    $winner = array_key_first($bids);
    $prices = array_values($bids);
    $clearing = count($prices) > 1 ? $prices[1] + 0.01 : $floor;           // pay the second price (+0.01) or the floor
    $cost = $clearing / 1000;
    $spent[$winner] += $cost;
    $won[$winner]++;
    $freq[$winner][$uid] = ($freq[$winner][$uid] ?? 0) + 1;
    $publisherRevenue += $cost;
    printf("  #%02d %s %-9s %-7s %-11s bids %-40s -> %s pays CPM %.2f\n", $i, $uid, $req['city'], $req['device'], $req['page'],
        implode(' ', array_map(fn($k, $v) => "$k:$v", array_keys($bids), $bids)), $winner, $clearing);
}

echo "\nCampaign report:\n";
foreach ($advertisers as $name => $a) {
    printf("  %-11s impressions %2d  spent Rs. %.3f of %.2f  effective CPM %s\n", $name, $won[$name], $spent[$name], $a['budget'],
        $won[$name] ? number_format(1000 * $spent[$name] / $won[$name], 2) : '-');
}
printf("Publisher revenue: Rs. %.3f (eCPM Rs. %.2f)\n", $publisherRevenue, 1000 * $publisherRevenue / 12);
echo "In a second-price auction the best strategy is to bid what an impression is really worth.\n";
