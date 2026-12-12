<?php
// Course: CSC329 Web Technology
// Unit 6: Server Side Scripting using PHP - Cookies
// setcookie() with expiry, path, HttpOnly and SameSite options, reading $_COOKIE,
// a visit counter, a "remember my theme" preference, and deleting a cookie.
// Cookies are sent in HTTP headers, so setcookie() must run before any output.
// Run: from programs/: php -S localhost:8000, open http://localhost:8000/php/wt_cookies.php

$options = [
    'expires'  => time() + 30 * 24 * 60 * 60,   // 30 days from now (0 = until the browser closes)
    'path'     => '/',
    'httponly' => true,                         // JavaScript cannot read it (protects against XSS theft)
    'samesite' => 'Lax',                        // not sent on most cross-site requests (CSRF protection)
    // 'secure' => true,                        // only over HTTPS: enable on a real site
];

// 1. Visit counter: read the old value (cookies are strings), add one, send it back
$visits = isset($_COOKIE['visits']) ? (int) $_COOKIE['visits'] + 1 : 1;
setcookie('visits', (string) $visits, $options);

// 2. Theme preference chosen with a form
$themes = ['light', 'dark'];
$theme = $_COOKIE['theme'] ?? 'light';
if (isset($_POST['theme']) && in_array($_POST['theme'], $themes, true)) {
    $theme = $_POST['theme'];
    setcookie('theme', $theme, $options);
}

// 3. Delete cookies: set the same name with an expiry time in the past
if (isset($_POST['forget'])) {
    setcookie('theme', '', ['expires' => time() - 3600, 'path' => '/']);
    setcookie('visits', '', ['expires' => time() - 3600, 'path' => '/']);
    $theme = 'light';
    $visits = 0;
}
$bg = $theme === 'dark' ? '#222' : '#fff';
$fg = $theme === 'dark' ? '#eee' : '#222';
?>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>PHP Cookies</title>
    <style>body { font-family: sans-serif; margin: 20px; background: <?= $bg ?>; color: <?= $fg ?>; }</style>
</head>
<body>
<h1>Cookies</h1>
<p><?= $visits === 1 ? 'Welcome! This is your first visit.' : "You have visited this page $visits times." ?></p>
<p>Current theme cookie: <strong><?= htmlspecialchars($theme) ?></strong></p>

<form method="post">
    <label><input type="radio" name="theme" value="light" <?= $theme === 'light' ? 'checked' : '' ?>> Light</label>
    <label><input type="radio" name="theme" value="dark" <?= $theme === 'dark' ? 'checked' : '' ?>> Dark</label>
    <button type="submit">Remember theme</button>
    <button type="submit" name="forget" value="1">Forget me (delete cookies)</button>
</form>

<h2>$_COOKIE sent by your browser with this request</h2>
<pre><?= htmlspecialchars(print_r($_COOKIE, true)) ?></pre>
<p>Note: a cookie set now is only visible in $_COOKIE on the NEXT request.</p>
</body>
</html>
