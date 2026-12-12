<?php
// Course: CSC381 E-Commerce
// Unit 4: Building E-commerce System - Transaction processing and integration with ERP
// An order moves through a state machine (pending -> paid -> packed -> shipped ->
// delivered, or cancelled/refunded); each step is validated, logged and done in a
// database transaction with stock reservation and release. Finally the orders are
// exported as JSON and CSV for an ERP/accounting system and stock levels are imported back.
// Runs with SQLite in memory. Run: php ec_order_processing.php

$pdo = new PDO('sqlite::memory:', null, null, [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION, PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC]);
$pdo->exec("
    CREATE TABLE products (sku TEXT PRIMARY KEY, name TEXT, price REAL, stock INT, reserved INT DEFAULT 0);
    CREATE TABLE orders (id INTEGER PRIMARY KEY, customer TEXT, total REAL, status TEXT);
    CREATE TABLE order_items (order_id INT, sku TEXT, qty INT, price REAL);
    CREATE TABLE order_log (order_id INT, from_status TEXT, to_status TEXT, note TEXT);
    INSERT INTO products (sku, name, price, stock) VALUES
        ('LAP-01', 'Laptop', 72000, 3), ('MOU-01', 'Mouse', 1200, 10), ('BAG-01', 'Backpack', 2900, 1);
");

// Allowed transitions: anything else is rejected
const TRANSITIONS = [
    'pending'   => ['paid', 'cancelled'],
    'paid'      => ['packed', 'refunded'],
    'packed'    => ['shipped'],
    'shipped'   => ['delivered'],
    'delivered' => ['refunded'],
    'cancelled' => [],
    'refunded'  => [],
];

/** Create an order: available stock = stock - reserved; reserve it atomically. */
function place_order(PDO $pdo, string $customer, array $items): int
{
    $pdo->beginTransaction();
    try {
        $total = 0;
        $reserve = $pdo->prepare('UPDATE products SET reserved = reserved + ? WHERE sku = ? AND stock - reserved >= CAST(? AS INTEGER)');
        // (CAST: PDO sends parameters as text, and SQLite compares an expression with text as text)
        $price = $pdo->prepare('SELECT price FROM products WHERE sku = ?');
        foreach ($items as $sku => $qty) {
            $reserve->execute([$qty, $sku, $qty]);
            if ($reserve->rowCount() !== 1) {
                throw new RuntimeException("insufficient stock for $sku");
            }
            $price->execute([$sku]);
            $total += $price->fetchColumn() * $qty;
        }
        $pdo->prepare("INSERT INTO orders (customer, total, status) VALUES (?, ?, 'pending')")->execute([$customer, $total * 1.13]);
        $id = (int) $pdo->lastInsertId();
        $ins = $pdo->prepare('INSERT INTO order_items SELECT ?, sku, ?, price FROM products WHERE sku = ?');
        foreach ($items as $sku => $qty) {
            $ins->execute([$id, $qty, $sku]);
        }
        $pdo->prepare("INSERT INTO order_log VALUES (?, NULL, 'pending', 'order placed')")->execute([$id]);
        $pdo->commit();
        return $id;
    } catch (Throwable $e) {
        $pdo->rollBack();                       // nothing reserved, no order row
        throw $e;
    }
}

/** Move an order to a new status, with the stock side effects of that step. */
function transition(PDO $pdo, int $id, string $to, string $note = ''): void
{
    $pdo->beginTransaction();
    try {
        $st = $pdo->prepare('SELECT status FROM orders WHERE id = ?');
        $st->execute([$id]);
        $from = $st->fetchColumn();
        if (!in_array($to, TRANSITIONS[$from] ?? [], true)) {
            throw new LogicException("order $id: $from -> $to is not allowed");
        }
        $items = $pdo->prepare('SELECT sku, qty FROM order_items WHERE order_id = ?');
        $items->execute([$id]);
        $items = $items->fetchAll();
        foreach ($items as $it) {
            if ($to === 'shipped') {            // goods leave the warehouse: reserved -> gone
                $pdo->prepare('UPDATE products SET stock = stock - ?, reserved = reserved - ? WHERE sku = ?')->execute([$it['qty'], $it['qty'], $it['sku']]);
            } elseif ($to === 'cancelled' || ($to === 'refunded' && $from === 'paid')) {   // release the reservation
                $pdo->prepare('UPDATE products SET reserved = reserved - ? WHERE sku = ?')->execute([$it['qty'], $it['sku']]);
            } elseif ($to === 'refunded' && $from === 'delivered') {                       // item returned to stock
                $pdo->prepare('UPDATE products SET stock = stock + ? WHERE sku = ?')->execute([$it['qty'], $it['sku']]);
            }
        }
        $pdo->prepare('UPDATE orders SET status = ? WHERE id = ?')->execute([$to, $id]);
        $pdo->prepare('INSERT INTO order_log VALUES (?, ?, ?, ?)')->execute([$id, $from, $to, $note]);
        $pdo->commit();
        echo "  order $id: $from -> $to", $note ? " ($note)" : '', "\n";
    } catch (Throwable $e) {
        $pdo->rollBack();
        echo "  REJECTED: ", $e->getMessage(), "\n";
    }
}

function stock(PDO $pdo, string $title): void
{
    echo "$title\n";
    foreach ($pdo->query('SELECT sku, stock, reserved, stock - reserved AS available FROM products') as $p) {
        printf("  %-7s stock %2d  reserved %2d  available %2d\n", $p['sku'], $p['stock'], $p['reserved'], $p['available']);
    }
}

stock($pdo, "Initial stock:");
echo "\nPlacing orders:\n";
$o1 = place_order($pdo, 'Ram', ['LAP-01' => 1, 'MOU-01' => 2]);
echo "  order $o1 placed for Ram\n";
$o2 = place_order($pdo, 'Sita', ['BAG-01' => 1]);
echo "  order $o2 placed for Sita\n";
try {
    place_order($pdo, 'Hari', ['MOU-01' => 1, 'BAG-01' => 1]);       // the only backpack is reserved
} catch (RuntimeException $e) {
    echo "  Hari's order failed: ", $e->getMessage(), " (and his mouse was not reserved either)\n";
}
$o3 = place_order($pdo, 'Gita', ['LAP-01' => 2]);
echo "  order $o3 placed for Gita\n";
stock($pdo, "\nAfter placing orders:");

echo "\nProcessing:\n";
transition($pdo, $o1, 'paid', 'wallet ref W123');
transition($pdo, $o1, 'shipped');                     // must be packed first
transition($pdo, $o1, 'packed');
transition($pdo, $o1, 'shipped', 'courier tracking NP-5531');
transition($pdo, $o1, 'delivered');
transition($pdo, $o2, 'cancelled', 'customer changed mind');
transition($pdo, $o3, 'paid');
transition($pdo, $o3, 'refunded', 'payment reversed before packing');
transition($pdo, $o1, 'refunded', 'returned within 7 days');
transition($pdo, $o2, 'paid');                        // cancelled is final
stock($pdo, "\nFinal stock:");

echo "\nAudit log of order $o1:\n";
$log = $pdo->prepare('SELECT * FROM order_log WHERE order_id = ?');
$log->execute([$o1]);
foreach ($log as $l) {
    printf("  %-9s -> %-9s %s\n", $l['from_status'] ?? '(new)', $l['to_status'], $l['note']);
}

// ---------- Integration with an ERP / accounting system ----------
echo "\nExport for the ERP (JSON):\n";
$orders = $pdo->query('SELECT id, customer, ROUND(total, 2) AS total, status FROM orders')->fetchAll();
foreach ($orders as &$o) {
    $it = $pdo->prepare('SELECT sku, qty, price FROM order_items WHERE order_id = ?');
    $it->execute([$o['id']]);
    $o['items'] = $it->fetchAll();
}
unset($o);
echo json_encode(['exported_at' => '2026-12-08T10:00:00+05:45', 'orders' => $orders], JSON_PRETTY_PRINT), "\n";

echo "\nExport for accounting (CSV):\n";
$out = fopen('php://output', 'w');
fputcsv($out, ['order_id', 'customer', 'net', 'vat_13', 'gross', 'status']);
foreach ($orders as $o) {
    $net = round($o['total'] / 1.13, 2);
    fputcsv($out, [$o['id'], $o['customer'], $net, round($o['total'] - $net, 2), $o['total'], $o['status']]);
}
fclose($out);

echo "\nImport stock levels sent back by the ERP (warehouse count):\n";
$erpStock = '[{"sku":"LAP-01","stock":5},{"sku":"MOU-01","stock":25},{"sku":"XYZ-99","stock":4}]';
$upd = $pdo->prepare('UPDATE products SET stock = ? WHERE sku = ?');
foreach (json_decode($erpStock, true) as $row) {
    $upd->execute([$row['stock'], $row['sku']]);
    echo "  {$row['sku']}: ", $upd->rowCount() ? "stock set to {$row['stock']}" : "unknown SKU, skipped", "\n";
}
