<?php
// Course: CSC329 Web Technology
// Unit 6: Server Side Scripting using PHP - include/require (the included library file)
// Shared constants, functions and a page header/footer used by wt_include_require.php.
// Not meant to be run alone: php wt_include_require.php
// The guard below lets this file be required several times without redeclaring things.

if (!defined('SITE_NAME')) {
    define('SITE_NAME', 'CSIT Web Lab');

    function page_header(string $title): string
    {
        $t = htmlspecialchars($title);
        return "<!DOCTYPE html>\n<html lang=\"en\">\n<head><meta charset=\"UTF-8\"><title>$t</title></head>\n"
             . "<body>\n<header><h1>$t</h1><nav><a href=\"#\">Home</a> | <a href=\"#\">About</a></nav></header>\n";
    }

    function page_footer(): string
    {
        return "<footer><small>&copy; " . date('Y') . " " . SITE_NAME . "</small></footer>\n</body>\n</html>\n";
    }

    function format_price(float $amount): string
    {
        return "Rs. " . number_format($amount, 2);
    }
}

// A file may return a value to the code that included it.
return ['db' => 'csit_lab', 'debug' => true];
