<?php
// Course: CSC329 Web Technology
// Unit 6: Server Side Scripting using PHP - reading a query string, functions and loops
// Iterative factorial of n, taken from the query string (?n=5) under a web
// server or from the command line. PHP integers are 64-bit, so results are
// exact up to 20! (beyond that PHP switches to float).
// Run: php factorial.php 5   (or from programs/: php -S localhost:8000,
//      open http://localhost:8000/php/factorial.php?n=5)

function factorial($n)
{
    $product = 1;
    for ($i = $n; $i > 1; $i--) {
        $product *= $i;
    }
    return $product;
}

$num = (int) ($_GET['n'] ?? $argv[1] ?? 0);

if ($num < 0) {
    echo "Factorial of negative number can't be calculated!\n";
    exit;
}

echo "Factorial of " . $num . " = " . factorial($num) . "\n";
