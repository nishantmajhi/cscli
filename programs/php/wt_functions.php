<?php
// Course: CSC329 Web Technology
// Unit 6: Server Side Scripting using PHP - Functions
// User-defined functions, default/named arguments, pass by value vs reference,
// variadic functions, type declarations, recursion, variable scope (global/static),
// anonymous functions, closures with use, arrow functions and callbacks.
// Run: php wt_functions.php

declare(strict_types=1);   // make scalar type declarations strict for this file

// ---- Basic function with typed parameters and return type ----
function area(float $length, float $breadth): float
{
    return $length * $breadth;
}
echo "area(5, 4) = ", area(5, 4), "\n";

// ---- Default and named arguments ----
function greet(string $name, string $greeting = "Namaste", string $mark = "!"): string
{
    return "$greeting, $name$mark";
}
echo greet("Ram"), "\n";
echo greet("Sita", "Hello"), "\n";
echo greet(name: "Hari", mark: "."), "   (named arguments, PHP 8)\n";

// ---- Pass by value vs pass by reference ----
function addTenByValue(int $n): void { $n += 10; }
function addTenByRef(int &$n): void { $n += 10; }
$v = 5;
addTenByValue($v);
echo "\nAfter addTenByValue: $v (unchanged copy)\n";
addTenByRef($v);
echo "After addTenByRef:   $v (original changed)\n";

// ---- Variadic function ----
function total(string $label, int ...$numbers): string
{
    return "$label: " . implode(" + ", $numbers) . " = " . array_sum($numbers);
}
echo "\n", total("Sum", 1, 2, 3, 4), "\n";
$list = [10, 20, 30];
echo total("Spread", ...$list), "\n";

// ---- Nullable and union types ----
function findUser(int $id): ?string
{
    $users = [1 => "admin", 2 => "guest"];
    return $users[$id] ?? null;
}
function describe(int|string $x): string { return gettype($x) . " " . $x; }
echo "\nfindUser(2) = ", var_export(findUser(2), true), ", findUser(9) = ", var_export(findUser(9), true), "\n";
echo "describe(5) = ", describe(5), ", describe('5') = ", describe("5"), "\n";

// ---- Recursion ----
function factorial(int $n): int
{
    return $n <= 1 ? 1 : $n * factorial($n - 1);
}
function fibonacci(int $n): int
{
    return $n < 2 ? $n : fibonacci($n - 1) + fibonacci($n - 2);
}
echo "\nfactorial(10) = ", factorial(10), "\n";
echo "fibonacci(0..10) = ", implode(", ", array_map('fibonacci', range(0, 10))), "\n";

// ---- Scope: functions do NOT see outer variables unless told to ----
$siteName = "CSIT Portal";
function showSite(): string
{
    global $siteName;                 // or $GLOBALS['siteName']
    return "Site (via global): $siteName";
}
echo "\n", showSite(), "\n";

// ---- Static variable keeps its value between calls ----
function counter(): int
{
    static $count = 0;
    return ++$count;
}
counter(); counter();
echo "static counter after 3 calls = ", counter(), "\n";

// ---- Anonymous function (closure) stored in a variable ----
$square = function (int $x): int { return $x * $x; };
echo "\n\$square(9) = ", $square(9), "\n";

// ---- Closure capturing an outer variable with use ----
$rate = 0.13;
$withVat = function (float $price) use ($rate): float { return round($price * (1 + $rate), 2); };
echo "withVat(1000) = ", $withVat(1000), "\n";

// ---- Arrow function (PHP 7.4+) captures outer variables automatically ----
$discount = 10;
$afterDiscount = fn(float $p): float => $p - $p * $discount / 100;
echo "afterDiscount(500) = ", $afterDiscount(500), "\n";

// ---- Callbacks and higher-order functions ----
$prices = [1200, 450, 3000, 799];
echo "\narray_map(withVat): ", implode(", ", array_map($withVat, $prices)), "\n";
echo "array_filter(> 1000): ", implode(", ", array_filter($prices, fn($p) => $p > 1000)), "\n";
echo "array_reduce(sum): ", array_reduce($prices, fn($carry, $p) => $carry + $p, 0), "\n";
usort($prices, fn($a, $b) => $b <=> $a);
echo "usort descending: ", implode(", ", $prices), "\n";

function applyTwice(callable $f, int $x): int { return $f($f($x)); }
echo "applyTwice(square, 3) = ", applyTwice($square, 3), "\n";

// ---- Function that returns a function ----
function multiplier(int $factor): Closure
{
    return fn(int $n): int => $n * $factor;
}
$triple = multiplier(3);
echo "multiplier(3)(14) = ", $triple(14), "\n";

// ---- Variable functions and built-in checks ----
$fname = "strtoupper";
echo "Variable function \$fname('php') = ", $fname("php"), "\n";
echo "function_exists('area') = ", var_export(function_exists('area'), true), "\n";
