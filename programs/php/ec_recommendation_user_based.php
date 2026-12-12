<?php
// Course: CSC381 E-Commerce
// Unit 7: Optimizing E-commerce Systems - Recommendation systems: user-based collaborative filtering
// Finds the k customers most similar to a target customer (Pearson correlation on the
// products both rated), predicts ratings for products the target has not rated using
// mean-centred, similarity-weighted neighbour ratings, and lists the top suggestions.
// Run: php ec_recommendation_user_based.php [user]     (default: Anita)

$ratings = [
    'Anita'   => ['Laptop' => 5, 'Mouse' => 3, 'Keyboard' => 4, 'Monitor' => 4],
    'Bikash'  => ['Laptop' => 3, 'Mouse' => 1, 'Keyboard' => 2, 'Monitor' => 3, 'Webcam' => 3, 'Headset' => 1],
    'Chandra' => ['Laptop' => 4, 'Mouse' => 3, 'Keyboard' => 4, 'Monitor' => 3, 'Webcam' => 5, 'Headset' => 4],
    'Dipa'    => ['Laptop' => 3, 'Mouse' => 3, 'Keyboard' => 1, 'Monitor' => 5, 'Webcam' => 4, 'Headset' => 2],
    'Eshan'   => ['Laptop' => 1, 'Mouse' => 5, 'Keyboard' => 5, 'Monitor' => 2, 'Webcam' => 1, 'Headset' => 5],
];
$target = $argv[1] ?? 'Anita';
$k = 2;
if (!isset($ratings[$target])) {
    exit("Unknown user. Choose one of: " . implode(', ', array_keys($ratings)) . "\n");
}

function mean(array $r): float { return array_sum($r) / count($r); }

/** Pearson correlation between two users over co-rated items (-1 .. 1). */
function pearson(array $a, array $b): float
{
    $common = array_keys(array_intersect_key($a, $b));
    if (count($common) < 2) return 0.0;
    $ma = mean(array_intersect_key($a, $b));
    $mb = mean(array_intersect_key($b, $a));
    $num = $da = $db = 0.0;
    foreach ($common as $i) {
        $num += ($a[$i] - $ma) * ($b[$i] - $mb);
        $da += ($a[$i] - $ma) ** 2;
        $db += ($b[$i] - $mb) ** 2;
    }
    return ($da && $db) ? $num / sqrt($da * $db) : 0.0;
}

echo "Target customer: $target ", json_encode($ratings[$target]), "\n\nSimilarity to other customers (Pearson):\n";
$sims = [];
foreach ($ratings as $user => $r) {
    if ($user === $target) continue;
    $sims[$user] = pearson($ratings[$target], $r);
    printf("  %-8s %+.3f\n", $user, $sims[$user]);
}
arsort($sims);
$neighbours = array_slice(array_filter($sims, fn($s) => $s > 0), 0, $k, true);
echo "\nNearest $k neighbours: ", implode(', ', array_keys($neighbours)), "\n";

// pred(u, i) = mean(u) + sum_v sim(u,v) * (r(v,i) - mean(v)) / sum_v |sim(u,v)|
$allItems = array_unique(array_merge(...array_map('array_keys', array_values($ratings))));
$targetMean = mean($ratings[$target]);
$predictions = [];
foreach ($allItems as $item) {
    if (isset($ratings[$target][$item])) continue;
    $num = $den = 0.0;
    foreach ($neighbours as $v => $s) {
        if (isset($ratings[$v][$item])) {
            $num += $s * ($ratings[$v][$item] - mean($ratings[$v]));
            $den += abs($s);
        }
    }
    if ($den > 0) {
        $predictions[$item] = max(1, min(5, $targetMean + $num / $den));
    }
}
arsort($predictions);
echo "\nPredicted ratings for products $target has not rated:\n";
foreach ($predictions as $item => $p) {
    printf("  %-8s %.2f %s\n", $item, $p, $p >= 3.5 ? '<- recommend' : '');
}
