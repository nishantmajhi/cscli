<?php
// Course: CSC329 Web Technology
// Unit 6: Server Side Scripting using PHP - include, require, include_once, require_once
// Reuses code from wt_include_require_lib.php (same folder): a shared header/footer,
// constants and helper functions, the way real sites split pages into parts.
// Run: php wt_include_require.php   (or php -S localhost:8000 and open /php/wt_include_require.php)

// require: a missing file is a FATAL error (script stops). Use it for code you need.
// require_once: the same, but the file is loaded only once even if required again
// (prevents "cannot redeclare function" errors).
require_once __DIR__ . '/wt_include_require_lib.php';
require_once __DIR__ . '/wt_include_require_lib.php';   // ignored: already loaded

// include: a missing file is only a WARNING and the script continues.
// The @ suppresses the warning so we can test the return value instead.
$ok = @include __DIR__ . '/no_such_file.php';
$includeResult = ($ok === false) ? "include of a missing file returned false, script continued" : "loaded";

// An included file can also RETURN a value, e.g. a configuration array:
$config = require __DIR__ . '/wt_include_require_lib.php';

echo page_header("Include and Require");
echo "<p>Site: " . SITE_NAME . " (constant defined in the library)</p>\n";
echo "<p>" . format_price(1499.5) . " (helper function from the library)</p>\n";
echo "<p>$includeResult</p>\n";
echo "<p>Config returned by require: db = {$config['db']}, debug = " . var_export($config['debug'], true) . "</p>\n";
echo "<p>Files loaded so far: " . implode(", ", array_map('basename', get_included_files())) . "</p>\n";
echo page_footer();
