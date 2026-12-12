<?php
// Course: CSC381 E-Commerce
// Unit 3: Electronic Payment System - Auctioning in e-commerce (English, Dutch, Vickrey, Double)
// Simulates the four auction types with the same bidders (each has a private valuation):
// English (ascending open bids), Dutch (descending price clock), Vickrey (sealed bid,
// second price) and a Double auction (buyers and sellers matched at a clearing price).
// Run: php ec_auction_types.php

$item = 'Vintage camera';
// Private valuations: the most each bidder is willing to pay (unknown to others)
$valuations = ['Anita' => 42000, 'Bikash' => 38000, 'Chandra' => 45500, 'Dipa' => 30000];
$reserve = 25000;                   // seller's minimum price

echo "Item: $item, reserve price Rs. $reserve\nBidder valuations: ",
    implode(', ', array_map(fn($k, $v) => "$k $v", array_keys($valuations), $valuations)), "\n";

// ---------- 1. English auction: price rises by an increment while 2+ bidders stay in ----------
function english(array $vals, int $start, int $increment): array
{
    $price = $start;
    $leader = null;
    $round = 0;
    while (true) {
        // bidders still willing to beat the current price (the leader does not bid against himself)
        $active = array_keys(array_filter($vals, fn($v, $b) => $b !== $leader && $v >= $price + $increment, ARRAY_FILTER_USE_BOTH));
        if (!$active) break;
        $bidder = $active[$round % count($active)];        // next bidder in turn raises
        $price += $increment;
        $leader = $bidder;
        $round++;
    }
    return [$leader, $price, $round];
}
[$w, $p, $r] = english($valuations, $reserve, 500);
echo "\n1. English (open, ascending, +500 per bid):\n   $w wins at Rs. $p after $r bids.\n",
     "   The winner pays about the SECOND highest valuation plus one increment.\n";

// ---------- 2. Dutch auction: price starts high and falls until someone accepts ----------
$price = 60000;
$step = 1000;
$winner = null;
while ($price >= $reserve) {
    // a rational bidder accepts as soon as the price is below their valuation
    // (in practice they wait a little to pay less, and risk losing the item)
    $takers = array_filter($valuations, fn($v) => $v >= $price);
    if ($takers) {
        $winner = array_key_first($takers);
        break;
    }
    $price -= $step;
}
echo "\n2. Dutch (descending clock from 60000, -1000 per tick):\n   ",
    $winner ? "$winner accepts at Rs. $price (first-price: pays what they accepted).\n" : "No sale: reserve reached.\n";

// ---------- 3. Vickrey auction: sealed bids, highest bid wins, pays the second highest ----------
$bids = $valuations;                // truthful bidding is the best strategy in a Vickrey auction
arsort($bids);
$names = array_keys($bids);
$secondPrice = max($bids[$names[1]], $reserve);
echo "\n3. Vickrey (sealed bid, second price):\n   Sealed bids: ", json_encode($bids), "\n",
     "   {$names[0]} wins and pays the second-highest bid Rs. $secondPrice.\n";
$firstPrice = $bids[$names[0]];
echo "   (A sealed FIRST-price auction would charge Rs. $firstPrice, so bidders there shade their bids.)\n";

// ---------- 4. Double auction: many buyers and sellers ----------
$buyers = ['B1' => 520, 'B2' => 480, 'B3' => 450, 'B4' => 400, 'B5' => 350];     // bid prices per share/unit
$sellers = ['S1' => 380, 'S2' => 420, 'S3' => 460, 'S4' => 500, 'S5' => 540];    // ask prices
arsort($buyers);                    // highest bids first
asort($sellers);                    // lowest asks first
$bNames = array_keys($buyers);
$sNames = array_keys($sellers);
$trades = [];
for ($i = 0; $i < min(count($buyers), count($sellers)); $i++) {
    if ($buyers[$bNames[$i]] < $sellers[$sNames[$i]]) break;      // no more profitable matches
    $trades[] = [$bNames[$i], $sNames[$i]];
}
$k = count($trades);
// Clearing price: midpoint between the last matched bid and ask
$clearing = $k ? ($buyers[$bNames[$k - 1]] + $sellers[$sNames[$k - 1]]) / 2 : null;
echo "\n4. Double auction (sorted bids vs sorted asks):\n";
echo "   Bids : ", json_encode($buyers), "\n   Asks : ", json_encode($sellers), "\n";
foreach ($trades as [$b, $s]) {
    echo "   match $b (bid {$buyers[$b]}) with $s (ask {$sellers[$s]})\n";
}
echo "   $k trades at the uniform clearing price Rs. $clearing\n";
$surplus = array_sum(array_map(fn($t) => $buyers[$t[0]] - $sellers[$t[1]], $trades));
echo "   Total gains from trade (bid - ask of matched pairs): Rs. $surplus\n";
