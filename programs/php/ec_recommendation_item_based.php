<?php
// Course: CSC381 E-Commerce
// Unit 7: Optimizing E-commerce Systems - Recommendation systems: item-based collaborative filtering
// From a user x product rating matrix, computes the adjusted cosine similarity between every
// pair of products (over the users who rated both, after subtracting each user's mean),
// predicts a user's rating for unseen products as a similarity-weighted average of their
// own ratings of similar products, and recommends the top N.
// Run: php ec_recommendation_item_based.php

$products = ['Laptop', 'Mouse', 'Keyboard', 'Monitor', 'Webcam', 'Headset'];
// ratings[user][product] = 1..5 ; missing = not rated
$ratings = [
    'Anita'   => ['Laptop' => 5, 'Mouse' => 4, 'Keyboard' => 4, 'Monitor' => 2],
    'Bikash'  => ['Laptop' => 4, 'Mouse' => 5, 'Keyboard' => 5, 'Webcam' => 1],
    'Chandra' => ['Mouse' => 2, 'Monitor' => 5, 'Webcam' => 4, 'Headset' => 5],
    'Dipa'    => ['Laptop' => 5, 'Keyboard' => 4, 'Monitor' => 1, 'Headset' => 2],
    'Eshan'   => ['Monitor' => 4, 'Webcam' => 5, 'Headset' => 4],
    'Firoj'   => ['Laptop' => 4, 'Mouse' => 4, 'Webcam' => 2],
];

/** Cosine similarity of two items over the users who rated both. */
function cosine(array $ratings, string $a, string $b): float
{
    $dot = $na = $nb = 0.0;
    foreach ($ratings as $userRatings) {
        if (isset($userRatings[$a], $userRatings[$b])) {
            $dot += $userRatings[$a] * $userRatings[$b];
            $na += $userRatings[$a] ** 2;
            $nb += $userRatings[$b] ** 2;
        }
    }
    return ($na && $nb) ? $dot / (sqrt($na) * sqrt($nb)) : 0.0;
}

/** Adjusted cosine: subtract each user's mean rating first (removes "generous rater" bias). */
function adjustedCosine(array $ratings, string $a, string $b): float
{
    $dot = $na = $nb = 0.0;
    $common = 0;
    foreach ($ratings as $userRatings) {
        if (isset($userRatings[$a], $userRatings[$b])) {
            $common++;
            $mean = array_sum($userRatings) / count($userRatings);
            $da = $userRatings[$a] - $mean;
            $db = $userRatings[$b] - $mean;
            $dot += $da * $db;
            $na += $da ** 2;
            $nb += $db ** 2;
        }
    }
    // fewer than 2 users in common is too little evidence: treat as unrelated
    return ($common >= 2 && $na && $nb) ? $dot / (sqrt($na) * sqrt($nb)) : 0.0;
}

// ---- 1. Item-item similarity matrix (computed offline in a real shop) ----
$sim = [];
foreach ($products as $a) {
    foreach ($products as $b) {
        $sim[$a][$b] = $a === $b ? 1.0 : adjustedCosine($ratings, $a, $b);
    }
}
echo "Item-item adjusted cosine similarity (-1..1; 0 = fewer than 2 common raters):\n", str_pad('', 10);
foreach ($products as $p) printf("%9s", substr($p, 0, 8));
echo "\n";
foreach ($products as $a) {
    printf("%-10s", $a);
    foreach ($products as $b) printf("%9.3f", $sim[$a][$b]);
    echo "\n";
}

// ---- 2. "Customers who liked X also liked" ----
echo "\nMost similar items:\n";
foreach (['Laptop', 'Monitor'] as $item) {
    $row = $sim[$item];
    unset($row[$item]);
    arsort($row);
    echo "  $item -> ", implode(', ', array_map(fn($k, $v) => sprintf('%s (%.2f)', $k, $v), array_keys(array_slice($row, 0, 3)), array_slice($row, 0, 3))), "\n";
}

// ---- 3. Predict ratings and recommend for each user ----
// pred(u, i) = sum over rated j of sim(i, j) * r(u, j)  /  sum of |sim(i, j)|
function recommend(array $ratings, array $sim, array $products, string $user, int $n = 2): array
{
    $pred = [];
    foreach ($products as $i) {
        if (isset($ratings[$user][$i])) continue;          // already rated / bought
        $num = $den = 0.0;
        foreach ($ratings[$user] as $j => $r) {
            if ($sim[$i][$j] > 0) {                          // use only positively similar items
                $num += $sim[$i][$j] * $r;
                $den += $sim[$i][$j];
            }
        }
        if ($den > 0) $pred[$i] = $num / $den;
    }
    arsort($pred);
    return array_slice($pred, 0, $n, true);
}

echo "\nPredicted ratings for unseen products (recommend when >= 3.5):\n";
foreach (array_keys($ratings) as $user) {
    $recs = recommend($ratings, $sim, $products, $user);
    $text = array_map(fn($k, $v) => sprintf('%s %.2f%s', $k, $v, $v >= 3.5 ? ' [recommend]' : ''), array_keys($recs), $recs);
    echo sprintf("  %-8s", $user), $text ? implode(', ', $text) : '(no positively similar items to predict from)', "\n";
}

// ---- 4. Plain vs adjusted cosine for one pair ----
printf("\nLaptop vs Monitor: plain cosine %.3f, adjusted cosine %.3f\n", cosine($ratings, 'Laptop', 'Monitor'), $sim['Laptop']['Monitor']);
echo "Plain cosine on 1-5 ratings is always positive; adjusted cosine shows that people\n",
     "who like laptops tend to rate monitors BELOW their own average.\n";
