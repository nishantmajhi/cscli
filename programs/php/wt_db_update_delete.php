<?php
// Course: CSC329 Web Technology
// Unit 6: Working with PHP and MySQL - Updating and deleting records
// UPDATE and DELETE with prepared statements and WHERE clauses, rowCount() to see how
// many rows changed, updating with an expression, a transaction that transfers marks
// atomically, a soft delete, and the danger of a missing WHERE.
// Runs with SQLite in memory (MySQL DSN in the comment). Run: php wt_db_update_delete.php

// MySQL: new PDO('mysql:host=localhost;dbname=csit;charset=utf8mb4', 'root', '', $opts)
$pdo = new PDO('sqlite::memory:', null, null, [
    PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
    PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
]);
$pdo->exec("CREATE TABLE products (id INTEGER PRIMARY KEY, name TEXT, price REAL, stock INT, deleted INT DEFAULT 0)");
$pdo->exec("INSERT INTO products (name, price, stock) VALUES
    ('Laptop', 85000, 5), ('Mouse', 800, 50), ('Keyboard', 1500, 20),
    ('Monitor', 22000, 0), ('USB Cable', 250, 0), ('Webcam', 3500, 8)");

function show(PDO $pdo, string $title): void
{
    echo "$title\n";
    foreach ($pdo->query("SELECT * FROM products ORDER BY id") as $p) {
        printf("   %d %-10s %9.2f stock %3d%s\n", $p['id'], $p['name'], $p['price'], $p['stock'], $p['deleted'] ? '  [deleted]' : '');
    }
}
show($pdo, "Before:");

// ---- UPDATE one row by primary key ----
$stmt = $pdo->prepare("UPDATE products SET price = :price, stock = :stock WHERE id = :id");
$stmt->execute([':price' => 79999, ':stock' => 4, ':id' => 1]);
echo "\nUPDATE id 1: ", $stmt->rowCount(), " row changed\n";

// ---- UPDATE many rows with an expression ----
$stmt = $pdo->prepare("UPDATE products SET price = ROUND(price * (1 + :pct / 100.0), 2) WHERE price < :limit");
$stmt->execute([':pct' => 10, ':limit' => 2000]);
echo "10% price rise for items under Rs. 2000: ", $stmt->rowCount(), " rows changed\n";

// ---- UPDATE that matches nothing ----
$stmt = $pdo->prepare("UPDATE products SET stock = 1 WHERE name = ?");
$stmt->execute(['Printer']);
echo "UPDATE for a product that does not exist: ", $stmt->rowCount(), " rows (check this to report 'not found')\n";

// ---- Transaction: sell 2 laptops (stock down) and record the sale, both or neither ----
$pdo->exec("CREATE TABLE sales (product_id INT, qty INT)");
try {
    $pdo->beginTransaction();
    $upd = $pdo->prepare("UPDATE products SET stock = stock - :q WHERE id = :id AND stock >= :need");  // a name may be used only once with MySQL native prepares
    $upd->execute([":q" => 2, ":need" => 2, ":id" => 1]);
    if ($upd->rowCount() !== 1) {
        throw new RuntimeException("Not enough stock");
    }
    $pdo->prepare("INSERT INTO sales VALUES (?, ?)")->execute([1, 2]);
    $pdo->commit();
    echo "Sold 2 laptops in a transaction\n";
} catch (Exception $e) {
    $pdo->rollBack();
    echo "Sale cancelled: ", $e->getMessage(), "\n";
}

// ---- Soft delete: keep the row but mark it ----
$pdo->prepare("UPDATE products SET deleted = 1 WHERE id = ?")->execute([6]);
echo "Soft-deleted id 6 (row kept, flagged)\n";

// ---- DELETE ----
$stmt = $pdo->prepare("DELETE FROM products WHERE stock = 0 AND deleted = 0");
$stmt->execute();
echo "DELETE out-of-stock products: ", $stmt->rowCount(), " rows deleted\n";

$stmt = $pdo->prepare("DELETE FROM products WHERE id = ?");
$stmt->execute([99]);
echo "DELETE id 99: ", $stmt->rowCount(), " rows (nothing to delete)\n\n";

show($pdo, "After:");

// ---- Warning: UPDATE/DELETE without WHERE affects EVERY row ----
$n = $pdo->exec("UPDATE products SET stock = 0");   // exec() returns the affected row count
echo "\nUPDATE without WHERE changed $n rows. Always double-check the WHERE clause!\n";
$n = $pdo->exec("DELETE FROM products");
echo "DELETE without WHERE removed $n rows; table now has ",
    $pdo->query("SELECT COUNT(*) FROM products")->fetchColumn(), " rows.\n";
