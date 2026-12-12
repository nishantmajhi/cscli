<?php
// Course: CSC329 Web Technology
// Unit 6: Server Side Scripting using PHP - Strings and string functions
// Length, case, searching, extracting, replacing, trimming, padding, splitting/joining,
// comparing, formatting (printf/sprintf/number_format), HTML escaping and multibyte strings.
// Run: php wt_strings.php

$s = "  Web Technology with PHP  ";
$t = trim($s);
echo "Original: '$s'\n";
echo "trim / ltrim / rtrim: '", trim($s), "' | '", ltrim($s), "' | '", rtrim($s), "'\n";
echo "strlen('$t') = ", strlen($t), "\n";
echo "strtoupper = ", strtoupper($t), "\n";
echo "strtolower = ", strtolower($t), "\n";
echo "ucfirst('php') = ", ucfirst("php"), ", ucwords('hello web world') = ", ucwords("hello web world"), "\n";
echo "strrev = ", strrev("PHP rocks"), "\n";
echo "str_word_count = ", str_word_count($t), "\n";

echo "\nSearching:\n";
echo "  strpos(t, 'PHP') = ", strpos($t, "PHP"), "\n";
echo "  stripos(t, 'web') = ", stripos($t, "web"), " (case-insensitive)\n";
echo "  strrpos('a-b-c', '-') = ", strrpos("a-b-c", "-"), "\n";
// strpos can return 0 (found at start) which is falsy: always compare with !== false
var_dump(strpos($t, "Web") !== false);
echo "  str_contains / str_starts_with / str_ends_with (PHP 8): ",
    var_export(str_contains($t, "Tech"), true), " ",
    var_export(str_starts_with($t, "Web"), true), " ",
    var_export(str_ends_with($t, "PHP"), true), "\n";
echo "  substr_count('banana', 'a') = ", substr_count("banana", "a"), "\n";

echo "\nExtracting:\n";
echo "  substr(t, 4, 10) = '", substr($t, 4, 10), "'\n";
echo "  substr(t, -3) = '", substr($t, -3), "'\n";
echo "  strstr('user@example.com', '@') = ", strstr("user@example.com", "@"), "\n";
echo "  strstr(..., '@', true) = ", strstr("user@example.com", "@", true), "\n";

echo "\nReplacing:\n";
echo "  str_replace('PHP', 'JavaScript', t) = ", str_replace("PHP", "JavaScript", $t), "\n";
echo "  str_ireplace array = ", str_ireplace(["web", "php"], ["WEB", "Hypertext Preprocessor"], $t), "\n";
echo "  substr_replace('Hello World', 'PHP', 6, 5) = ", substr_replace("Hello World", "PHP", 6, 5), "\n";

echo "\nPadding and repeating:\n";
echo "  str_pad('7', 3, '0', STR_PAD_LEFT) = ", str_pad("7", 3, "0", STR_PAD_LEFT), "\n";
echo "  str_pad('Hi', 8, '*', STR_PAD_BOTH) = ", str_pad("Hi", 8, "*", STR_PAD_BOTH), "\n";
echo "  str_repeat('=-', 5) = ", str_repeat("=-", 5), "\n";

echo "\nSplitting and joining:\n";
$csv = "Ram,Shyam,Hari,Gita";
$names = explode(",", $csv);
echo "  explode -> ", json_encode($names), "
";
echo "  implode(' | ') -> ", implode(" | ", $names), "\n";
echo "  str_split('abcdef', 2) -> ", implode(",", str_split("abcdef", 2)), "\n";

echo "\nComparing:\n";
echo "  strcmp('apple','banana') = ", strcmp("apple", "banana"), "\n";
echo "  strcasecmp('PHP','php') = ", strcasecmp("PHP", "php"), "\n";
echo "  strncmp('Kathmandu','Kathy',4) = ", strncmp("Kathmandu", "Kathy", 4), "\n";
echo "  similar_text('World','Word') = ", similar_text("World", "Word"), ", levenshtein = ", levenshtein("World", "Word"), "\n";

echo "\nFormatting:\n";
printf("  printf: %s scored %d marks (%.2f%%)\n", "Sita", 456, 456 / 5);
$line = sprintf("%-10s|%8.2f|%05d", "Item", 12.5, 42);
echo "  sprintf: '$line'\n";
echo "  number_format(1234567.891, 2) = ", number_format(1234567.891, 2), "\n";
echo "  number_format(1234567.891, 2, '.', '') = ", number_format(1234567.891, 2, ".", ""), "\n";
echo "  nl2br(\"a\\nb\") = ", nl2br("a\nb"), "\n";
echo "  wordwrap: \n", wordwrap("The quick brown fox jumps over the lazy dog", 15, "\n", true), "\n";

echo "\nWeb-related:\n";
$input = '<script>alert("x")</script> Tom & Jerry';
echo "  htmlspecialchars: ", htmlspecialchars($input), "\n";
echo "  strip_tags: ", strip_tags($input), "\n";
echo "  addslashes: ", addslashes("O'Reilly"), "\n";
echo "  urlencode: ", urlencode("web tech & php?"), "\n";
echo "  md5('hello') = ", md5("hello"), "\n";
echo "  base64_encode('PHP') = ", base64_encode("PHP"), "\n";

echo "\nMultibyte (UTF-8) strings:\n";
$np = "नेपाल";
echo "  strlen('$np') = ", strlen($np), " bytes, mb_strlen = ", mb_strlen($np), " characters\n";
echo "  mb_substr('$np', 0, 2) = ", mb_substr($np, 0, 2), "\n";
echo "  mb_strtoupper('ça va') = ", mb_strtoupper("ça va"), "\n";

echo "\nCharacters: ord('A') = ", ord("A"), ", chr(97) = ", chr(97), ", t[0] = ", $t[0], ", t[-1] = ", $t[-1], "\n";
