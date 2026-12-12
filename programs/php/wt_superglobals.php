<?php
// Course: CSC329 Web Technology
// Unit 6: Server Side Scripting using PHP - Superglobals
// $GLOBALS, $_SERVER, $_GET, $_POST, $_REQUEST, $_COOKIE, $_SESSION, $_FILES and $_ENV:
// built-in arrays available in every scope. Shows their contents for the current request.
// Run: from programs/:  php -S localhost:8000   then open
//      http://localhost:8000/php/wt_superglobals.php?name=Sita&course=web  (also runs as: php wt_superglobals.php)

session_start();
$_SESSION['visits'] = ($_SESSION['visits'] ?? 0) + 1;

$counter = 10;
function bumpCounter(): void
{
    $GLOBALS['counter']++;          // $GLOBALS gives access to global variables inside a function
}
bumpCounter();

function show(string $title, array $data): void
{
    echo "<h2>" . htmlspecialchars($title) . "</h2>\n";
    if (!$data) {
        echo "<p><em>(empty)</em></p>\n";
        return;
    }
    echo "<table border=\"1\" cellpadding=\"3\">\n";
    foreach ($data as $k => $v) {
        $val = is_array($v) ? json_encode($v) : (string) $v;
        echo "<tr><th>" . htmlspecialchars((string) $k) . "</th><td>" . htmlspecialchars($val) . "</td></tr>\n";
    }
    echo "</table>\n";
}

$serverKeys = ['SERVER_NAME', 'SERVER_PORT', 'SERVER_SOFTWARE', 'REQUEST_METHOD', 'REQUEST_URI',
               'QUERY_STRING', 'SCRIPT_NAME', 'PHP_SELF', 'REMOTE_ADDR', 'HTTP_USER_AGENT', 'HTTP_HOST', 'REQUEST_TIME'];
$server = [];
foreach ($serverKeys as $k) {
    $server[$k] = $_SERVER[$k] ?? '(not set)';
}
?>
<!DOCTYPE html>
<html lang="en">
<head><meta charset="UTF-8"><title>PHP Superglobals</title></head>
<body>
<h1>PHP Superglobals</h1>
<p>$GLOBALS: counter was 10, bumpCounter() changed it to <?= $counter ?>.</p>
<p>PHP_SAPI = <?= PHP_SAPI ?> (cli when run from the terminal, cli-server under php -S)</p>

<form method="post" action="<?= htmlspecialchars($_SERVER['PHP_SELF'] ?? '') ?>?from=form">
    <input name="city" value="Pokhara"> <button>POST this form</button>
</form>
<?php
show('$_SERVER (selected keys)', $server);
show('$_GET (from the query string)', $_GET);
show('$_POST (from the request body)', $_POST);
show('$_REQUEST (GET + POST + COOKIE merged)', $_REQUEST);
show('$_COOKIE (includes the session id cookie)', $_COOKIE);
show('$_SESSION (kept on the server between requests)', $_SESSION);
show('$_FILES (uploaded files, see wt_file_upload.php)', $_FILES);
show('$_ENV / getenv() (selected)', ['PATH set' => getenv('PATH') !== false ? 'yes' : 'no']);
?>
</body>
</html>
