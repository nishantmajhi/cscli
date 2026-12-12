<?php
// Course: CSC381 E-Commerce
// Unit 7: Optimizing E-commerce Systems - Recommendation systems: content-based filtering
// Describes each product by its text (name, category, tags), builds TF-IDF vectors,
// makes a user profile from the products the user bought or liked, and ranks the other
// products by cosine similarity to that profile. Also shows "similar products".
// Run: php ec_recommendation_content_based.php

$products = [
    'P1' => 'Gaming laptop RTX graphics 16GB RAM high refresh display laptop',
    'P2' => 'Business laptop lightweight long battery fingerprint security',
    'P3' => 'Wireless gaming mouse RGB high DPI',
    'P4' => 'Mechanical gaming keyboard RGB backlight',
    'P5' => 'Office wireless keyboard and mouse combo quiet',
    'P6' => 'Laptop backpack waterproof travel 15.6 inch',
    'P7' => 'Noise cancelling headset gaming microphone',
    'P8' => 'Web technology textbook HTML CSS JavaScript PHP',
];
$names = ['P1' => 'Gaming Laptop', 'P2' => 'Business Laptop', 'P3' => 'Gaming Mouse', 'P4' => 'Gaming Keyboard',
          'P5' => 'Office Combo', 'P6' => 'Laptop Backpack', 'P7' => 'Gaming Headset', 'P8' => 'Web Tech Book'];
$stopWords = ['and', 'the', 'inch', 'high'];

function tokens(string $text, array $stop): array
{
    $words = preg_split('/[^a-z0-9.]+/', strtolower($text), -1, PREG_SPLIT_NO_EMPTY);
    return array_values(array_filter($words, fn($w) => !in_array($w, $stop, true)));
}

// ---- TF-IDF: tf = count / words in doc, idf = log(N / docs containing the term) ----
$docs = array_map(fn($t) => tokens($t, $stopWords), $products);
$N = count($docs);
$df = [];
foreach ($docs as $words) {
    foreach (array_unique($words) as $w) $df[$w] = ($df[$w] ?? 0) + 1;
}
$vectors = [];
foreach ($docs as $id => $words) {
    $counts = array_count_values($words);
    foreach ($counts as $w => $c) {
        $vectors[$id][$w] = ($c / count($words)) * log($N / $df[$w]);
    }
}

function cosine(array $a, array $b): float
{
    $dot = 0.0;
    foreach ($a as $k => $v) $dot += $v * ($b[$k] ?? 0);
    $na = sqrt(array_sum(array_map(fn($x) => $x * $x, $a)));
    $nb = sqrt(array_sum(array_map(fn($x) => $x * $x, $b)));
    return ($na && $nb) ? $dot / ($na * $nb) : 0.0;
}

echo "Top TF-IDF terms per product:\n";
foreach ($vectors as $id => $v) {
    arsort($v);
    printf("  %-16s %s\n", $names[$id], implode(', ', array_map(fn($w, $x) => sprintf('%s %.3f', $w, $x), array_keys(array_slice($v, 0, 3)), array_slice($v, 0, 3))));
}

// ---- "Similar products" for a product page ----
echo "\nSimilar to Gaming Mouse:\n";
$scores = [];
foreach ($vectors as $id => $v) {
    if ($id !== 'P3') $scores[$id] = cosine($vectors['P3'], $v);
}
arsort($scores);
foreach (array_slice($scores, 0, 3, true) as $id => $s) printf("  %-16s %.3f\n", $names[$id], $s);

// ---- User profile = weighted sum of the vectors of items the user interacted with ----
$users = [
    'Gamer Ram'    => ['P1' => 1.0, 'P7' => 0.8],                // bought laptop, liked headset
    'Office Sita'  => ['P2' => 1.0],
    'Student Hari' => ['P8' => 1.0, 'P6' => 0.5],
];
foreach ($users as $user => $history) {
    $profile = [];
    foreach ($history as $id => $weight) {
        foreach ($vectors[$id] as $w => $x) $profile[$w] = ($profile[$w] ?? 0) + $weight * $x;
    }
    $scores = [];
    foreach ($vectors as $id => $v) {
        if (!isset($history[$id])) $scores[$id] = cosine($profile, $v);
    }
    arsort($scores);
    echo "\nRecommended for $user (history: ", implode(', ', array_map(fn($i) => $names[$i], array_keys($history))), "):\n";
    foreach (array_slice($scores, 0, 3, true) as $id => $s) {
        printf("  %-16s %.3f%s\n", $names[$id], $s, $s == 0 ? '  (no shared terms)' : '');
    }
}
echo "\nContent-based filtering needs no other users (no cold-start for new products),\n",
     "but it only suggests items similar to what the user already knows.\n";
