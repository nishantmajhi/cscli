<?php
// Course: CSC329 Web Technology
// Unit 4/5: JSON with PHP - json_encode and json_decode
// Converting PHP arrays/objects to JSON (pretty print, unescaped Unicode/slashes,
// JsonSerializable), decoding JSON to objects or associative arrays, handling invalid
// JSON with JSON_THROW_ON_ERROR, and reading a JSON "API response".
// Run: php wt_json.php

// ---- PHP -> JSON ----
$student = [
    'id'       => 101,
    'name'     => 'Sita Sharma',
    'city'     => 'काठमाडौं',
    'subjects' => ['Web Technology', 'DBMS'],
    'gpa'      => 3.75,
    'active'   => true,
    'mentor'   => null,
    'profile'  => 'https://example.com/u/101',
];
echo "json_encode (default):\n", json_encode($student), "\n\n";
echo "json_encode (pretty, unescaped Unicode and slashes):\n";
echo json_encode($student, JSON_PRETTY_PRINT | JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES), "\n\n";

// Indexed array -> JSON array; associative array -> JSON object
echo "Indexed array : ", json_encode([1, 2, 3]), "\n";
echo "Assoc array   : ", json_encode(['a' => 1, 'b' => 2]), "\n";
echo "Empty array   : ", json_encode([]), " vs empty object: ", json_encode(new stdClass()), "\n";
echo "Gaps in keys  : ", json_encode([0 => 'x', 2 => 'y']), " (becomes an object!)\n\n";

// ---- Objects: public properties, or JsonSerializable to control the output ----
class Product implements JsonSerializable
{
    public function __construct(private int $id, private string $name, private float $price) {}
    public function jsonSerialize(): array
    {
        return ['id' => $this->id, 'name' => $this->name, 'price' => $this->price, 'priceWithVat' => round($this->price * 1.13, 2)];
    }
}
echo "JsonSerializable object: ", json_encode(new Product(7, 'Mouse', 800)), "\n\n";

// ---- JSON -> PHP ----
$json = '{"order":5001,"customer":{"name":"Ram","email":"ram@example.com"},"items":[{"sku":"A1","qty":2,"price":250},{"sku":"B7","qty":1,"price":1200}]}';

$obj = json_decode($json);                  // default: stdClass objects
echo "json_decode to object: order {$obj->order} for {$obj->customer->name}\n";

$arr = json_decode($json, true);            // true: associative arrays
$total = 0;
foreach ($arr['items'] as $item) {
    $total += $item['qty'] * $item['price'];
    echo "  item {$item['sku']}: {$item['qty']} x {$item['price']}\n";
}
echo "json_decode to array: total = $total\n\n";

// ---- Invalid JSON ----
$bad = "{'name': 'single quotes are not JSON'}";
var_dump(json_decode($bad));
echo "json_last_error_msg(): ", json_last_error_msg(), "\n";
try {
    json_decode('{"a":1,}', false, 512, JSON_THROW_ON_ERROR);
} catch (JsonException $e) {
    echo "JsonException: ", $e->getMessage(), "\n";
}

// ---- A JSON API response, as an AJAX script would send it ----
$response = ['status' => 'ok', 'count' => 2, 'data' => [new Product(1, 'Laptop', 85000), new Product(2, 'Monitor', 22000)]];
echo "\nAPI response body (a web script would also send header('Content-Type: application/json')):\n";
echo json_encode($response, JSON_PRETTY_PRINT), "\n";

// Round trip: encode then decode gives back the same data
var_dump(json_decode(json_encode($student), true) === $student);
