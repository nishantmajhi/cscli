<?php
// Course: CSC329 Web Technology
// Unit 6: Server Side Scripting using PHP - Control structures
// if/elseif/else, switch, match (PHP 8), while, do-while, for, foreach,
// break/continue, and the alternative syntax (if: ... endif;) used inside HTML templates.
// Run: php wt_control_structures.php   (the template part prints HTML)

// ---- if / elseif / else ----
function division(float $percent): string
{
    if ($percent >= 80) {
        return "Distinction";
    } elseif ($percent >= 60) {
        return "First Division";
    } elseif ($percent >= 45) {
        return "Second Division";
    } else {
        return "Fail";
    }
}
foreach ([85, 67, 50, 30] as $p) {
    echo "$p% -> ", division($p), "\n";
}

// ---- switch (loose comparison, needs break) ----
$day = 6;
switch ($day) {
    case 0:
    case 6:
        $type = "weekend";      // fall-through: 0 and 6 share this code
        break;
    default:
        $type = "weekday";
}
echo "\nswitch: day $day is a $type\n";

// ---- match (strict comparison, returns a value, no break needed) ----
$status = 404;
$text = match ($status) {
    200, 201 => "OK",
    301, 302 => "Redirect",
    404      => "Not Found",
    500      => "Server Error",
    default  => "Unknown",
};
echo "match: HTTP $status = $text\n";

// ---- while: sum of digits ----
$n = 98765;
$sum = 0;
while ($n > 0) {
    $sum += $n % 10;
    $n = intdiv($n, 10);
}
echo "\nwhile: sum of digits of 98765 = $sum\n";

// ---- do-while: runs at least once ----
$k = 10;
do {
    echo "do-while body ran once even though k = $k is not < 5\n";
} while ($k < 5);

// ---- for: multiplication table ----
echo "\nfor: table of 7\n";
for ($i = 1; $i <= 10; $i++) {
    echo "  7 x $i = ", 7 * $i, "\n";
}

// ---- foreach over indexed and associative arrays ----
$subjects = ["HTML", "CSS", "JavaScript", "PHP"];
echo "\nforeach (value): ";
foreach ($subjects as $s) {
    echo "$s ";
}
$marks = ["HTML" => 78, "CSS" => 85, "PHP" => 91];
echo "\nforeach (key => value):\n";
foreach ($marks as $subject => $m) {
    echo "  $subject: $m\n";
}

// ---- break and continue: primes below 30, stop at 23 ----
echo "\nPrimes below 30 (continue skips, break stops at 23): ";
for ($x = 2; $x < 30; $x++) {
    for ($d = 2; $d * $d <= $x; $d++) {
        if ($x % $d === 0) {
            continue 2;        // skip to the next $x (outer loop)
        }
    }
    echo "$x ";
    if ($x === 23) {
        break;
    }
}
echo "\n";

// ---- Alternative syntax: handy when mixing PHP and HTML ----
$items = ["Laptop" => 85000, "Mouse" => 800];
$loggedIn = true;
?>

<!-- Alternative syntax output (HTML): -->
<?php if ($loggedIn): ?>
<p>Welcome back!</p>
<?php else: ?>
<p>Please log in.</p>
<?php endif; ?>
<ul>
<?php foreach ($items as $item => $price): ?>
    <li><?= htmlspecialchars($item) ?> - Rs. <?= number_format($price) ?></li>
<?php endforeach; ?>
</ul>
<?php for ($i = 1; $i <= 3; $i++): ?>
<h<?= $i ?>>Heading level <?= $i ?></h<?= $i ?>>
<?php endfor; ?>
