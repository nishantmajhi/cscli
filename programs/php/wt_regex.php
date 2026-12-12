<?php
// Course: CSC329 Web Technology
// Unit 6: Server Side Scripting using PHP - Regular expressions (PCRE) for validation
// preg_match with capture and named groups, preg_match_all, preg_replace and
// preg_replace_callback, preg_split, preg_quote, modifiers (i, m, u, x), and a table
// of common validation patterns used in form handling.
// Run: php wt_regex.php

// ---- preg_match: returns 1 if the pattern matches, fills $m with groups ----
$date = "Exam on 2081-03-15 at 10:30";
if (preg_match('/(\d{4})-(\d{2})-(\d{2})/', $date, $m)) {
    echo "Found date $m[0]: year=$m[1] month=$m[2] day=$m[3]\n";
}
// Named groups
preg_match('/(?<hour>\d{1,2}):(?<min>\d{2})/', $date, $t);
echo "Named groups: hour={$t['hour']} min={$t['min']}\n";

// ---- preg_match_all: every match ----
$text = "Contact ram@example.com or sita.k@csit.edu.np; old: hari@mail";
$count = preg_match_all('/[\w.+-]+@[\w-]+(\.[\w-]+)+/', $text, $all);
echo "\npreg_match_all found $count emails: ", implode(", ", $all[0]), "\n";

preg_match_all('/#(\w+)/', "Learning #php and #regex with #CSIT", $tags);
echo "Hashtags: ", implode(", ", $tags[1]), "\n";

// ---- preg_replace ----
echo "\nCollapse spaces: '", preg_replace('/\s+/', ' ', "too    many \t spaces"), "'\n";
echo "Date to DD/MM/YYYY: ", preg_replace('/(\d{4})-(\d{2})-(\d{2})/', '$3/$2/$1', "2081-03-15"), "\n";
echo "Mask card: ", preg_replace('/\d(?=\d{4})/', '*', "4111111111111111"), "\n";
echo "Slug: ", trim(preg_replace('/[^a-z0-9]+/', '-', strtolower("Web Technology: PHP & MySQL!")), '-'), "\n";

// preg_replace_callback: compute the replacement
echo "Prices +13% VAT: ", preg_replace_callback('/Rs\. (\d+)/', fn($m) => "Rs. " . round($m[1] * 1.13), "Pen Rs. 20, Book Rs. 500"), "\n";

// ---- preg_split ----
echo "\npreg_split on commas/semicolons/spaces: ", json_encode(preg_split('/[\s,;]+/', "html, css;js  php", -1, PREG_SPLIT_NO_EMPTY)), "\n";

// ---- Modifiers ----
echo "\nModifiers:\n";
echo "  i (ignore case): ", preg_match('/php/i', "PHP"), "\n";
echo "  m (multi-line ^ and \$): ", preg_match_all('/^\w+/m', "one\ntwo\nthree"), " line starts\n";
echo "  u (UTF-8): ", preg_match_all('/./u', "नेपाल"), " characters (without u: ", preg_match_all('/./', "नेपाल"), " bytes)\n";
$verbose = '/
    ^(\+977-?)?     # optional country code
    9[78]\d{8}$     # Nepali mobile number
/x';
echo "  x (comments allowed): +977-9841234567 -> ", preg_match($verbose, "+977-9841234567"), "\n";

// ---- preg_quote: escape user text before putting it in a pattern ----
$userText = "1+1=2?";
echo "\npreg_quote('$userText') = ", preg_quote($userText, '/'), "\n";

// ---- Common validation patterns ----
$patterns = [
    'Username (4-16, letters/digits/_)' => ['/^\w{4,16}$/', ['ram_12', 'ab', 'hello world']],
    'Email'                             => ['/^[\w.+-]+@[\w-]+(\.[\w-]+)+$/', ['a.b@c.com', 'bad@', 'x@y']],
    'Nepali mobile'                     => ['/^9[78]\d{8}$/', ['9841234567', '9612345678', '98412']],
    'Strong password'                   => ['/^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*\W).{8,}$/', ['Abc@1234', 'abcdefgh']],
    'Date YYYY-MM-DD'                   => ['/^\d{4}-(0[1-9]|1[0-2])-(0[1-9]|[12]\d|3[01])$/', ['2024-12-31', '2024-13-01']],
    'Postal code (5 digits)'            => ['/^\d{5}$/', ['44600', '4460']],
    'Hex colour'                        => ['/^#([0-9a-f]{3}|[0-9a-f]{6})$/i', ['#FFF', '#12ab3C', '#1234']],
    'URL (http/https)'                  => ['~^https?://[\w.-]+(:\d+)?(/\S*)?$~', ['https://tu.edu.np/csit', 'ftp://x']],
];
echo "\nValidation table:\n";
foreach ($patterns as $label => [$regex, $tests]) {
    $results = array_map(fn($s) => "$s=" . (preg_match($regex, $s) ? 'ok' : 'NO'), $tests);
    printf("  %-34s %s\n", $label, implode('  ', $results));
}
