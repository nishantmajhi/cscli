<?php
// Course: CSC329 Web Technology
// Unit 6: Server Side Scripting using PHP - Operators
// Arithmetic, assignment, comparison (== vs ===, <=>), increment/decrement, logical,
// string, array, null coalescing, ternary, bitwise and error-control operators.
// Run: php wt_operators.php

$a = 17;
$b = 5;
echo "Arithmetic with \$a = $a, \$b = $b\n";
echo "  a + b = ", $a + $b, "\n";
echo "  a - b = ", $a - $b, "\n";
echo "  a * b = ", $a * $b, "\n";
echo "  a / b = ", $a / $b, "   (/ always gives a float when not exact)\n";
echo "  intdiv(a, b) = ", intdiv($a, $b), "\n";
echo "  a % b = ", $a % $b, "\n";
echo "  a ** 2 = ", $a ** 2, "\n";

echo "\nAssignment operators:\n";
$x = 10;
$x += 5;  echo "  x += 5  -> $x\n";
$x -= 3;  echo "  x -= 3  -> $x\n";
$x *= 2;  echo "  x *= 2  -> $x\n";
$x /= 4;  echo "  x /= 4  -> $x\n";
$x %= 4;  echo "  x %= 4  -> $x\n";
$s = "Web";
$s .= " Tech"; echo "  s .= ' Tech' -> $s\n";
$n = null;
$n ??= "default"; echo "  n ??= 'default' -> $n\n";

echo "\nIncrement / decrement:\n";
$i = 5;
echo "  i++ returns ", $i++, ", then i = $i\n";
echo "  ++i returns ", ++$i, "\n";
echo "  i-- returns ", $i--, ", then i = $i\n";

echo "\nComparison (results shown with var_export):\n";
$cmp = [
    '5 == "5"'      => 5 == "5",      // equal after type juggling
    '5 === "5"'     => 5 === "5",     // identical: same value AND type
    '5 != 6'        => 5 != 6,
    '5 <> 6'        => 5 <> 6,
    '5 !== "5"'     => 5 !== "5",
    '0 == "a"'      => 0 == "a",      // false since PHP 8 (true in PHP 7!)
    'null == false' => null == false,
    '"abc" < "abd"' => "abc" < "abd",
];
foreach ($cmp as $expr => $result) {
    printf("  %-14s => %s\n", $expr, var_export($result, true));
}
echo "  Spaceship 1 <=> 2 = ", 1 <=> 2, ", 2 <=> 2 = ", 2 <=> 2, ", 3 <=> 2 = ", 3 <=> 2, "\n";

echo "\nLogical:\n";
$t = true; $f = false;
echo "  true && false = ", var_export($t && $f, true), "\n";
echo "  true || false = ", var_export($t || $f, true), "\n";
echo "  !true         = ", var_export(!$t, true), "\n";
echo "  true xor true = ", var_export($t xor $t, true), "\n";
// 'and'/'or' have LOWER precedence than '=', a classic trap:
$r = true and false;    // means ($r = true) and false
echo "  \$r = true and false  ->  \$r is ", var_export($r, true), " (precedence trap)\n";

echo "\nString operators: 'Kath' . 'mandu' = ", 'Kath' . 'mandu', "\n";

echo "\nArray operators:\n";
$p = ["a" => 1, "b" => 2];
$q = ["b" => 20, "c" => 30];
echo "  p + q (union keeps p's keys): ", json_encode($p + $q), "\n";
echo "  array_merge(p, q):            ", json_encode(array_merge($p, $q)), "\n";
echo "  [1,2] == [1,2] : ", var_export([1, 2] == [1, 2], true), "\n";
echo "  [1,2] === ['0'=>1,'1'=>2] : ", var_export([1, 2] === ["0" => 1, "1" => 2], true), "\n";

echo "\nTernary and null coalescing:\n";
$marks = 72;
echo "  marks >= 40 ? 'Pass' : 'Fail' -> ", ($marks >= 40 ? "Pass" : "Fail"), "\n";
$nick = "";
echo "  '' ?: 'Guest'   -> ", ($nick ?: "Guest"), "   (short ternary: falsy test)\n";
$data = ["user" => "Hari"];
echo "  \$data['user'] ?? 'anon' -> ", $data["user"] ?? "anon", "\n";
echo "  \$data['age']  ?? 'n/a'  -> ", $data["age"] ?? "n/a", "   (no warning for missing key)\n";

echo "\nBitwise on 12 (1100) and 10 (1010):\n";
printf("  12 & 10 = %d (%04b)\n", 12 & 10, 12 & 10);
printf("  12 | 10 = %d (%04b)\n", 12 | 10, 12 | 10);
printf("  12 ^ 10 = %d (%04b)\n", 12 ^ 10, 12 ^ 10);
printf("  ~12     = %d\n", ~12);
printf("  12 << 2 = %d, 12 >> 2 = %d\n", 12 << 2, 12 >> 2);

echo "\nType operator: ";
$d = new DateTime();
echo '$d instanceof DateTime = ', var_export($d instanceof DateTime, true), "\n";

echo "Precedence: 2 + 3 * 4 = ", 2 + 3 * 4, ", (2 + 3) * 4 = ", (2 + 3) * 4, "\n";
