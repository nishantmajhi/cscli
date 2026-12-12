<?php
// Course: CSC329 Web Technology
// Unit 6: Server Side Scripting using PHP - PHP syntax, variables, data types, constants
// PHP tags, echo vs print, comments, variable naming, the eight data types,
// var_dump/gettype, type casting and juggling, constants (define/const) and magic constants.
// Run: php wt_syntax_variables_types.php   (or through a web server: php -S localhost:8000)

// PHP code lives between the opening tag "<?php" and an optional closing tag.
// A file that is pure PHP should leave out the closing tag (no stray whitespace is sent).

# This is also a one-line comment (shell style)
/* and this is a
   multi-line comment */

echo "Hello from PHP ", PHP_VERSION, "\n";   // echo takes several arguments, returns nothing
print "print returns 1, so it can be used in expressions\n";

// ---- Variables: start with $, then a letter or _, case-sensitive, no declaration ----
$name = "Sita";
$Name = "Gita";            // a different variable: names are case-sensitive
$age = 21;
$_score = 88.5;
echo "\$name = $name, \$Name = $Name\n";        // double quotes interpolate variables
echo 'Single quotes do not: $name' . "\n";      // . is the concatenation operator
echo "Braces for clarity: {$name}'s age is {$age}\n";

// Variable variables: the value of one variable is used as the name of another
$field = "city";
$$field = "Pokhara";       // creates $city
echo "Variable variable \$\$field set \$city = $city\n";

// ---- The data types ----
$values = [
    "int"    => 42,
    "float"  => 3.14,
    "string" => "PHP",
    "bool"   => true,
    "array"  => [1, 2, 3],
    "object" => new stdClass(),
    "null"   => null,
];
echo "\nData types (gettype):\n";
foreach ($values as $label => $v) {
    printf("  %-7s -> %s\n", $label, gettype($v));
}
echo "  resource -> ", gettype(STDOUT), " (e.g. an open file or stream)\n";

echo "\nvar_dump shows type and value:\n";
var_dump(42, 3.14, "PHP", false, null);
var_dump([10, "a" => "apple"]);

// ---- Type juggling (automatic) and casting (explicit) ----
echo "\nType juggling and casting:\n";
echo '  "5" + 3       = ', "5" + 3, "\n";             // string converted to number
echo '  "5" . 3       = ', "5" . 3, "\n";             // number converted to string
echo '  (int) "12abc" = ', (int) "12abc", "\n";
echo '  (float) "2.5" = ', (float) "2.5", "\n";
echo '  (bool) 0      = ', var_export((bool) 0, true), "\n";
echo '  (bool) "0"    = ', var_export((bool) "0", true), " (the string \"0\" is falsy!)\n";
echo '  (string) 1.0  = ', (string) 1.0, "\n";
echo '  intval("0x1A", 16) = ', intval("0x1A", 16), "\n";
echo '  is_numeric("12.5e3") = ', var_export(is_numeric("12.5e3"), true), "\n";
echo '  PHP_INT_MAX = ', PHP_INT_MAX, ", PHP_INT_MAX + 1 is a ", gettype(PHP_INT_MAX + 1), "\n";

// ---- Constants: cannot be changed or unset, no $ sign ----
define("COLLEGE", "Tribhuvan University");   // define() works anywhere, even in if blocks
const VAT_RATE = 0.13;                       // const is resolved at compile time
echo "\nConstants: COLLEGE = ", COLLEGE, ", VAT_RATE = ", VAT_RATE, "\n";
echo "defined('COLLEGE') = ", var_export(defined('COLLEGE'), true), "\n";

// ---- Magic constants: change depending on where they are used ----
echo "\nMagic constants:\n";
echo "  __FILE__ = ", basename(__FILE__), "\n";
echo "  __LINE__ = ", __LINE__, "\n";
echo "  __DIR__ ends with ", basename(__DIR__), "\n";
function whoAmI() { return __FUNCTION__; }
echo "  __FUNCTION__ inside whoAmI() = ", whoAmI(), "\n";

// ---- Heredoc and nowdoc strings ----
$course = "Web Technology";
echo <<<TEXT

Heredoc (interpolates): course = $course
TEXT;
echo "\n";
echo <<<'TEXT'
Nowdoc (literal): course = $course
TEXT;
echo "\n";
