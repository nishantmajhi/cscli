<?php
// Course: CSC329 Web Technology
// Unit 1: Introduction - HTTP request and response, static vs dynamic web pages
// Shows the parts of the HTTP request the browser sent (method, URL, headers, body) and
// builds a response with a status code and headers. ?format=json|text|redirect|404 change it.
// Run: from programs/: php -S localhost:8000, then try
//      curl -i "http://localhost:8000/php/wt_http_request_response.php?format=json"

// Request line and headers (getallheaders() exists under Apache and php -S)
$method  = $_SERVER['REQUEST_METHOD'] ?? 'CLI';
$uri     = $_SERVER['REQUEST_URI'] ?? '(none)';
$proto   = $_SERVER['SERVER_PROTOCOL'] ?? 'HTTP/1.1';
$headers = function_exists('getallheaders') ? getallheaders() : [];
$body    = file_get_contents('php://input');      // raw request body (for POST/PUT)
$format  = $_GET['format'] ?? 'html';

// Everything below is DYNAMIC: the content is produced per request on the server.
// A static page would be the same .html file sent unchanged to every client.
switch ($format) {
    case 'json':
        http_response_code(200);
        header('Content-Type: application/json; charset=utf-8');
        header('Cache-Control: no-store');
        echo json_encode([
            'request'  => ['method' => $method, 'uri' => $uri, 'protocol' => $proto, 'headers' => $headers, 'body' => $body],
            'response' => ['status' => 200, 'generated_at' => date('c')],
        ], JSON_PRETTY_PRINT | JSON_UNESCAPED_SLASHES), "\n";
        exit;

    case 'text':
        header('Content-Type: text/plain; charset=utf-8');
        echo "$method $uri $proto\n";
        foreach ($headers as $name => $value) {
            echo "$name: $value\n";
        }
        echo "\n$body\n";
        exit;

    case 'redirect':
        // 302 Found + Location header: the browser makes a second request
        header('Location: wt_http_request_response.php?format=text', true, 302);
        exit;

    case '404':
        http_response_code(404);
        header('Content-Type: text/plain; charset=utf-8');
        echo "404 Not Found: the server sets the status code, the browser shows the body\n";
        exit;
}

header('Content-Type: text/html; charset=utf-8');
header('X-Powered-By-Lesson: CSC329');        // custom response header (see it in curl -i or DevTools)
?>
<!DOCTYPE html>
<html lang="en">
<head><meta charset="UTF-8"><title>HTTP Request and Response</title></head>
<body>
<h1>HTTP request received by the server</h1>
<pre><?= htmlspecialchars("$method $uri $proto") ?>

<?php foreach ($headers as $name => $value): ?>
<?= htmlspecialchars("$name: $value") ?>

<?php endforeach; ?>

<?= htmlspecialchars($body) ?></pre>

<h2>Try other responses</h2>
<ul>
    <li><a href="?format=json">JSON response (Content-Type: application/json)</a></li>
    <li><a href="?format=text">Plain-text echo of the raw request</a></li>
    <li><a href="?format=redirect">302 redirect (Location header)</a></li>
    <li><a href="?format=404">404 status code</a></li>
</ul>
<form method="post" action="?format=text">
    <input name="message" value="Hello server"> <button>Send a POST request</button>
</form>
<p>This page was generated at <?= date('H:i:s') ?>: reload and the time changes (dynamic page).</p>
</body>
</html>
