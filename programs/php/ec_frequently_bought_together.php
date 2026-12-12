<?php
// Course: CSC381 E-Commerce
// Unit 7: Recommendation systems in e-commerce - "Frequently bought together"
// Market-basket analysis of past orders: counts item pairs, then computes support,
// confidence and lift of the rules X -> Y, keeps rules above minimum thresholds, and
// produces the "customers who bought X also bought" list for a product page and a cart.
// Run: php ec_frequently_bought_together.php

$orders = [
    ['Laptop', 'Mouse', 'Laptop Bag'],
    ['Laptop', 'Mouse'],
    ['Mouse', 'Mouse Pad'],
    ['Laptop', 'Laptop Bag', 'USB Hub'],
    ['Phone', 'Phone Cover', 'Screen Guard'],
    ['Phone', 'Screen Guard'],
    ['Laptop', 'Mouse', 'Mouse Pad'],
    ['Phone', 'Phone Cover'],
    ['Keyboard', 'Mouse'],
    ['Laptop', 'USB Hub'],
    ['Phone', 'Phone Cover', 'Power Bank'],
    ['Laptop', 'Mouse', 'Laptop Bag'],
];
$minSupport = 0.15;       // the pair must appear in at least 15% of orders
$minConfidence = 0.5;

$n = count($orders);
$itemCount = [];
$pairCount = [];
foreach ($orders as $basket) {
    $basket = array_values(array_unique($basket));
    sort($basket);
    foreach ($basket as $i) $itemCount[$i] = ($itemCount[$i] ?? 0) + 1;
    for ($a = 0; $a < count($basket); $a++) {
        for ($b = $a + 1; $b < count($basket); $b++) {
            $key = $basket[$a] . '|' . $basket[$b];
            $pairCount[$key] = ($pairCount[$key] ?? 0) + 1;
        }
    }
}
arsort($itemCount);
echo "$n orders. Item frequency: ", implode(', ', array_map(fn($k, $v) => "$k $v", array_keys($itemCount), $itemCount)), "\n\n";

// Rules in both directions: support(X,Y) = count(X,Y)/N ; confidence(X->Y) = count(X,Y)/count(X)
// lift(X->Y) = confidence / support(Y)   (> 1 means bought together more often than by chance)
$rules = [];
foreach ($pairCount as $key => $c) {
    [$a, $b] = explode('|', $key);
    $support = $c / $n;
    if ($support < $minSupport) continue;
    foreach ([[$a, $b], [$b, $a]] as [$x, $y]) {
        $conf = $c / $itemCount[$x];
        if ($conf >= $minConfidence) {
            $rules[] = ['x' => $x, 'y' => $y, 'support' => $support, 'confidence' => $conf, 'lift' => $conf / ($itemCount[$y] / $n)];
        }
    }
}
usort($rules, fn($r1, $r2) => [$r2['lift'], $r2['confidence']] <=> [$r1['lift'], $r1['confidence']]);
echo "Association rules (support >= $minSupport, confidence >= $minConfidence):\n";
printf("  %-28s %8s %11s %6s\n", 'Rule', 'support', 'confidence', 'lift');
foreach ($rules as $r) {
    printf("  %-28s %8.2f %11.2f %6.2f\n", "{$r['x']} -> {$r['y']}", $r['support'], $r['confidence'], $r['lift']);
}

// ---- Product page widget ----
function boughtTogether(array $rules, string $product, int $limit = 3): array
{
    $list = array_filter($rules, fn($r) => $r['x'] === $product);
    usort($list, fn($a, $b) => $b['confidence'] <=> $a['confidence']);   // most likely first
    return array_slice(array_map(fn($r) => sprintf('%s (%.0f%%)', $r['y'], $r['confidence'] * 100), $list), 0, $limit);
}
echo "\nFrequently bought together:\n";
foreach (['Laptop', 'Phone', 'Mouse'] as $p) {
    echo "  with $p: ", implode(', ', boughtTogether($rules, $p)) ?: 'none', "\n";
}

// ---- Cart widget: suggest items for everything in the cart, skipping what is already there ----
$cart = ['Laptop', 'Mouse'];
$suggest = [];
foreach ($rules as $r) {
    if (in_array($r['x'], $cart, true) && !in_array($r['y'], $cart, true)) {
        $suggest[$r['y']] = max($suggest[$r['y']] ?? 0, $r['confidence']);
    }
}
arsort($suggest);
echo "\nCart [", implode(', ', $cart), "] -> you may also need: ",
    implode(', ', array_map(fn($k, $v) => sprintf('%s (%.0f%%)', $k, $v * 100), array_keys($suggest), $suggest)), "\n";
