<?php
// Course: CSC329 Web Technology
// Unit 5: AJAX and XML - The server side of an AJAX request (returns JSON)
// Back end for ../html/wt_ajax_fetch.html and ../html/wt_jquery_basics.html:
//   GET  ?action=time       -> {"time": "..."}
//   GET  ?action=products   -> [{"id":..,"name":..,"price":..}, ...]
//   POST action=search&q=.. -> ["matching name", ...]   (unknown action -> HTTP 400)
// Run: from programs/: php -S localhost:8000, open http://localhost:8000/html/wt_ajax_fetch.html
//      or test directly: curl "http://localhost:8000/php/wt_ajax_fetch.php?action=products"

header('Content-Type: application/json; charset=utf-8');   // tell the browser this is JSON
header('Cache-Control: no-store');

$products = [
    ['id' => 1, 'name' => 'Laptop', 'price' => 85000],
    ['id' => 2, 'name' => 'Laser Printer', 'price' => 32000],
    ['id' => 3, 'name' => 'Mouse', 'price' => 800],
    ['id' => 4, 'name' => 'Mechanical Keyboard', 'price' => 6500],
    ['id' => 5, 'name' => 'Monitor', 'price' => 22000],
    ['id' => 6, 'name' => 'USB Flash Drive', 'price' => 1200],
];

// $_REQUEST covers both the GET query string and the POST body
$action = $_REQUEST['action'] ?? '';

switch ($action) {
    case 'time':
        date_default_timezone_set('Asia/Kathmandu');
        echo json_encode(['time' => date('Y-m-d H:i:s'), 'timezone' => 'Asia/Kathmandu']);
        break;

    case 'products':
        echo json_encode($products);
        break;

    case 'search':
        $q = mb_strtolower(trim($_POST['q'] ?? $_GET['q'] ?? ''));
        $names = [];
        if ($q !== '') {
            foreach ($products as $p) {
                if (str_contains(mb_strtolower($p['name']), $q)) {
                    $names[] = $p['name'];
                }
            }
        }
        echo json_encode($names);
        break;

    default:
        http_response_code(400);                    // Bad Request: the JS checks response.ok / status
        echo json_encode(['error' => 'Unknown action. Use time, products or search.']);
}
