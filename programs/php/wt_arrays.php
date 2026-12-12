<?php
// Course: CSC329 Web Technology
// Unit 6: Server Side Scripting using PHP - Arrays
// Indexed, associative and multidimensional arrays; adding/removing elements,
// searching, slicing, merging, sorting (sort/rsort/asort/ksort/usort), and
// array functions (count, in_array, array_keys, array_map, array_column, ...).
// Run: php wt_arrays.php

// ---- Indexed arrays ----
$colors = ["Red", "Green", "Blue"];     // short syntax
$nums = array(5, 4, 9, 1, 8);           // older array() syntax
echo "colors[1] = $colors[1], count = ", count($colors), "\n";
$colors[] = "Yellow";                   // append
array_push($colors, "Black");
array_unshift($colors, "White");        // add at start
echo "After adding: ", implode(", ", $colors), "\n";
echo "array_pop removed ", array_pop($colors), ", array_shift removed ", array_shift($colors), "\n";
array_splice($colors, 1, 1, ["Lime", "Teal"]);   // replace 1 element at index 1 by 2
echo "After splice: ", implode(", ", $colors), "\n";

// ---- Associative arrays (key => value) ----
$student = ["roll" => 12, "name" => "Anita", "program" => "BSc CSIT"];
$student["semester"] = 5;               // add a key
unset($student["roll"]);                // remove a key
echo "\nStudent: ";
foreach ($student as $key => $value) {
    echo "$key=$value; ";
}
echo "\narray_key_exists('name') = ", var_export(array_key_exists("name", $student), true),
    ", isset(\$student['roll']) = ", var_export(isset($student["roll"]), true), "\n";
echo "keys: ", implode(", ", array_keys($student)), " | values: ", implode(", ", array_values($student)), "\n";

// ---- Multidimensional arrays ----
$marks = [
    ["name" => "Anita", "web" => 82, "dbms" => 75],
    ["name" => "Bikash", "web" => 67, "dbms" => 88],
    ["name" => "Chandra", "web" => 91, "dbms" => 79],
];
echo "\nMarks table:\n";
printf("  %-8s %4s %5s %6s\n", "Name", "Web", "DBMS", "Total");
foreach ($marks as $row) {
    printf("  %-8s %4d %5d %6d\n", $row["name"], $row["web"], $row["dbms"], $row["web"] + $row["dbms"]);
}
echo "Second student's DBMS mark: ", $marks[1]["dbms"], "\n";
echo "array_column(name): ", implode(", ", array_column($marks, "name")), "\n";
echo "Average web mark: ", array_sum(array_column($marks, "web")) / count($marks), "\n";

$matrix = [[1, 2, 3], [4, 5, 6]];
echo "2x3 matrix transposed: ";
$transposed = array_map(null, ...$matrix);
echo json_encode($transposed), "\n";

// ---- Searching ----
echo "\nin_array(9, nums) = ", var_export(in_array(9, $nums), true), "\n";
echo "array_search(9, nums) = ", array_search(9, $nums), " (index)\n";
echo "max = ", max($nums), ", min = ", min($nums), ", sum = ", array_sum($nums), ", product = ", array_product($nums), "\n";

// ---- Slicing, merging, combining ----
echo "\narray_slice(nums, 1, 3) = ", implode(",", array_slice($nums, 1, 3)), "\n";
echo "array_merge = ", implode(",", array_merge([1, 2], [3, 4])), "\n";
echo "array_combine = ", json_encode(array_combine(["a", "b"], [1, 2])), "\n";
echo "array_flip = ", json_encode(array_flip(["x" => 1, "y" => 2])), "\n";
echo "array_unique([1,2,2,3,3,3]) = ", implode(",", array_unique([1, 2, 2, 3, 3, 3])), "\n";
echo "array_reverse = ", implode(",", array_reverse($nums)), "\n";
echo "range('a','e') = ", implode(",", range("a", "e")), ", range(0,20,5) = ", implode(",", range(0, 20, 5)), "\n";
echo "array_fill(0,3,'x') = ", implode(",", array_fill(0, 3, "x")), "\n";
echo "array_diff([1,2,3,4],[2,4]) = ", implode(",", array_diff([1, 2, 3, 4], [2, 4])), "\n";
echo "array_intersect([1,2,3],[2,3,5]) = ", implode(",", array_intersect([1, 2, 3], [2, 3, 5])), "\n";
echo "array_chunk(range(1,7),3) = ", json_encode(array_chunk(range(1, 7), 3)), "\n";

// ---- Sorting ----
$a = $nums;      sort($a);   echo "\nsort   : ", implode(",", $a), "\n";
$a = $nums;      rsort($a);  echo "rsort  : ", implode(",", $a), "\n";
$age = ["Ram" => 25, "Sita" => 21, "Hari" => 30];
$b = $age;       asort($b);  echo "asort  (by value, keep keys): ", json_encode($b), "\n";
$b = $age;       arsort($b); echo "arsort : ", json_encode($b), "\n";
$b = $age;       ksort($b);  echo "ksort  (by key): ", json_encode($b), "\n";
$b = $age;       krsort($b); echo "krsort : ", json_encode($b), "\n";
usort($marks, fn($x, $y) => $y["web"] <=> $x["web"]);
echo "usort students by web mark desc: ", implode(", ", array_column($marks, "name")), "\n";

// ---- Functional helpers ----
$squares = array_map(fn($n) => $n * $n, $nums);
$odd = array_filter($nums, fn($n) => $n % 2 === 1);
echo "\narray_map squares: ", implode(",", $squares), "\n";
echo "array_filter odd (keys kept): ", json_encode($odd), " -> array_values: ", json_encode(array_values($odd)), "\n";
array_walk($age, function (&$v, $k) { $v = "$k is $v"; });
echo "array_walk: ", implode("; ", $age), "\n";

// ---- Destructuring ----
[$first, , $third] = $nums;
["name" => $n, "program" => $p] = $student;
echo "\nDestructuring: first=$first third=$third, name=$n program=$p\n";

// ---- print_r and var_dump for debugging ----
echo "\nprint_r of the student array:\n";
print_r($student);
