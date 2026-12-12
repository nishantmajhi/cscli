<?php
// Course: CSC381 E-Commerce
// Unit 6: Digital Marketing - Online marketing metrics and pricing models for online ads
// Campaign results from several channels (search keyword ads, display, video, email,
// affiliate, social) turned into the standard metrics: CTR, conversion rate, CPC, CPM, CPA,
// ROAS, ROI and customer lifetime value, and the cost of one campaign under the CPM, CPC
// and CPA (cost per action) pricing models.
// Run: php ec_marketing_metrics.php

$campaigns = [
    // channel => impressions, clicks, conversions (orders), cost (Rs.), revenue (Rs.)
    'Search keyword ads' => [120000, 3600, 144, 54000, 432000],
    'Display banners'    => [800000, 2400, 36, 40000, 108000],
    'Video pre-roll'     => [150000, 1500, 30, 45000, 90000],
    'Email newsletter'   => [40000, 2800, 112, 6000, 280000],
    'Affiliate links'    => [60000, 1800, 90, 27000, 225000],      // paid as commission on sales
    'Facebook / social'  => [300000, 4500, 90, 36000, 198000],
];

echo "Campaign metrics\n";
printf("%-20s %8s %8s %7s %7s %8s %8s %8s %6s %7s\n", 'Channel', 'Impr', 'Clicks', 'CTR%', 'Conv%', 'CPC', 'CPM', 'CPA', 'ROAS', 'ROI%');
$tot = array_fill(0, 5, 0);
foreach ($campaigns as $name => [$impr, $clicks, $conv, $cost, $rev]) {
    $ctr = 100 * $clicks / $impr;            // click-through rate
    $cr = 100 * $conv / $clicks;             // conversion rate (orders per click)
    $cpc = $cost / $clicks;                  // cost per click
    $cpm = 1000 * $cost / $impr;             // cost per thousand impressions (mille)
    $cpa = $cost / $conv;                    // cost per acquisition (order)
    $roas = $rev / $cost;                    // return on ad spend
    $roi = 100 * ($rev - $cost) / $cost;     // simple ROI on revenue (ignores product cost)
    printf("%-20s %8d %8d %7.2f %7.2f %8.2f %8.2f %8.2f %6.1f %7.0f\n", $name, $impr, $clicks, $ctr, $cr, $cpc, $cpm, $cpa, $roas, $roi);
    foreach ([$impr, $clicks, $conv, $cost, $rev] as $i => $v) $tot[$i] += $v;
}
[$ti, $tc, $tv, $tcost, $trev] = $tot;
printf("%-20s %8d %8d %7.2f %7.2f %8.2f %8.2f %8.2f %6.1f %7.0f\n", 'ALL CHANNELS', $ti, $tc, 100 * $tc / $ti, 100 * $tv / $tc,
    $tcost / $tc, 1000 * $tcost / $ti, $tcost / $tv, $trev / $tcost, 100 * ($trev - $tcost) / $tcost);

// ---- Profit-based ROI: revenue is not profit ----
$margin = 0.25;                              // the shop keeps 25% of revenue after product cost
echo "\nWith a 25% gross margin, profit after ad cost per channel:\n";
foreach ($campaigns as $name => [, , , $cost, $rev]) {
    $profit = $rev * $margin - $cost;
    printf("  %-20s Rs. %10s %s\n", $name, number_format($profit), $profit < 0 ? '<- loses money even though ROAS > 1' : '');
}
echo "  Break-even ROAS = 1 / margin = ", 1 / $margin, "\n";

// ---- Pricing models: what would one campaign cost under each? ----
$impr = 200000; $ctr = 0.012; $conv = 0.03;
$clicks = $impr * $ctr;
$orders = $clicks * $conv;
$rates = ['CPM (Rs. 150 per 1000 impressions)' => $impr / 1000 * 150,
          'CPC (Rs. 12 per click)'             => $clicks * 12,
          'CPA (Rs. 400 per order)'            => $orders * 400,
          'Flat fee (banner for a month)'      => 25000];
echo "\nPricing models for $impr impressions, CTR 1.2%, conversion 3% ($clicks clicks, $orders orders):\n";
foreach ($rates as $model => $cost) {
    printf("  %-36s Rs. %8s  (effective CPA Rs. %.0f)\n", $model, number_format($cost), $cost / $orders);
}
echo "  CPM puts the risk on the advertiser, CPA on the publisher; CPC is in between.\n";

// ---- Customer lifetime value and allowed acquisition cost ----
$aov = 3200;          // average order value
$ordersPerYear = 3;
$years = 2.5;         // average customer lifetime
$clv = $aov * $ordersPerYear * $years * $margin;
printf("\nCustomer lifetime value (profit): %s x %d orders/yr x %.1f yrs x %.0f%% = Rs. %s\n",
    number_format($aov), $ordersPerYear, $years, $margin * 100, number_format($clv));
printf("A first-order CPA up to about Rs. %s can still pay off over the customer's lifetime.\n", number_format($clv / 3));

// ---- Funnel ----
$funnel = ['Visitors' => 50000, 'Viewed a product' => 21000, 'Added to cart' => 4200, 'Started checkout' => 1900, 'Purchased' => 1150];
echo "\nConversion funnel:\n";
$prev = null;
foreach ($funnel as $stage => $n) {
    printf("  %-18s %6d  %5.1f%% of visitors%s\n", $stage, $n, 100 * $n / $funnel['Visitors'],
        $prev ? sprintf(', %4.1f%% of previous step', 100 * $n / $prev) : '');
    $prev = $n;
}
printf("  Cart abandonment rate: %.1f%%\n", 100 * (1 - $funnel['Purchased'] / $funnel['Added to cart']));
