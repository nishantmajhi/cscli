<?php
// Course: CSC381 E-Commerce
// Unit 4: Building E-commerce System - shared code of the demo store (ec_store_*.php)
// Database connection and schema (categories, products, users, orders, order_items,
// payments), sample catalogue, session cart helpers, CSRF token, money formatting and
// the page layout. Included by ec_store_catalog/cart/checkout/payment_mock/account.php.
// Not run directly. Start the store: from programs/: php -S localhost:8000, then open
// http://localhost:8000/php/ec_store_catalog.php

declare(strict_types=1);
session_start();
date_default_timezone_set('Asia/Kathmandu');

const STORE_NAME = 'CSIT Mart';
const VAT_RATE = 0.13;                  // Nepal VAT 13%
const FREE_SHIPPING_FROM = 5000.0;
const SHIPPING_FEE = 150.0;

// ---------- Database ----------
// SQLite file in the system temp folder so the store works without a server.
// MySQL: new PDO('mysql:host=localhost;dbname=ec_store;charset=utf8mb4', 'root', '', $opts)
//        (use INT AUTO_INCREMENT instead of INTEGER PRIMARY KEY AUTOINCREMENT)
function db(): PDO
{
    static $pdo = null;
    if ($pdo) return $pdo;
    $pdo = new PDO('sqlite:' . sys_get_temp_dir() . '/ec_store.sqlite', null, null, [
        PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
        PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
    ]);
    $pdo->exec('PRAGMA foreign_keys = ON');
    $pdo->exec("
        CREATE TABLE IF NOT EXISTS categories (
            id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL UNIQUE, slug TEXT NOT NULL UNIQUE);
        CREATE TABLE IF NOT EXISTS products (
            id INTEGER PRIMARY KEY AUTOINCREMENT, category_id INTEGER NOT NULL REFERENCES categories(id),
            name TEXT NOT NULL, slug TEXT NOT NULL UNIQUE, description TEXT, price REAL NOT NULL,
            stock INTEGER NOT NULL DEFAULT 0, rating REAL DEFAULT 0);
        CREATE TABLE IF NOT EXISTS users (
            id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL, email TEXT NOT NULL UNIQUE,
            password_hash TEXT NOT NULL, phone TEXT, address TEXT, created_at TEXT DEFAULT CURRENT_TIMESTAMP);
        CREATE TABLE IF NOT EXISTS orders (
            id INTEGER PRIMARY KEY AUTOINCREMENT, user_id INTEGER REFERENCES users(id),
            customer_name TEXT NOT NULL, email TEXT NOT NULL, phone TEXT NOT NULL, address TEXT NOT NULL,
            subtotal REAL NOT NULL, discount REAL NOT NULL DEFAULT 0, vat REAL NOT NULL, shipping REAL NOT NULL, total REAL NOT NULL,
            payment_method TEXT NOT NULL, status TEXT NOT NULL DEFAULT 'pending',
            created_at TEXT DEFAULT CURRENT_TIMESTAMP);
        CREATE TABLE IF NOT EXISTS order_items (
            order_id INTEGER NOT NULL REFERENCES orders(id), product_id INTEGER NOT NULL REFERENCES products(id),
            name TEXT NOT NULL, price REAL NOT NULL, qty INTEGER NOT NULL);
        CREATE TABLE IF NOT EXISTS payments (
            id INTEGER PRIMARY KEY AUTOINCREMENT, order_id INTEGER NOT NULL REFERENCES orders(id),
            gateway_ref TEXT, amount REAL NOT NULL, status TEXT NOT NULL, created_at TEXT DEFAULT CURRENT_TIMESTAMP);
    ");
    if ((int) $pdo->query('SELECT COUNT(*) FROM products')->fetchColumn() === 0) {
        seed($pdo);
    }
    return $pdo;
}

function seed(PDO $pdo): void
{
    $catalog = [
        'Laptops'     => [['Lenovo IdeaPad 3', 'Core i5, 8 GB RAM, 512 GB SSD, 15.6" FHD', 72000, 6, 4.3],
                          ['HP Pavilion 14', 'Ryzen 7, 16 GB RAM, 1 TB SSD, 14" display', 98000, 3, 4.6],
                          ['Acer Aspire 5', 'Core i3, 8 GB RAM, 256 GB SSD', 55000, 0, 4.0]],
        'Mobiles'     => [['Samsung Galaxy A35', '6.6" AMOLED, 128 GB, 5000 mAh', 45000, 10, 4.4],
                          ['Redmi Note 13', '6.67" AMOLED, 256 GB, 108 MP camera', 32000, 15, 4.2]],
        'Accessories' => [['Wireless Mouse', '2.4 GHz, silent click, 18-month battery', 1200, 40, 4.1],
                          ['Mechanical Keyboard', 'Blue switches, RGB backlight', 6500, 12, 4.5],
                          ['USB-C Hub 7-in-1', 'HDMI 4K, 3x USB 3.0, SD/microSD, PD 100W', 3800, 20, 4.0],
                          ['Laptop Backpack', 'Water resistant, fits 15.6" laptops', 2900, 25, 4.3]],
        'Books'       => [['Web Technology Textbook', 'HTML, CSS, JavaScript, XML and PHP for CSIT', 850, 30, 4.7],
                          ['E-Commerce: Business, Technology, Society', 'Laudon and Traver', 1500, 8, 4.6]],
    ];
    $insCat = $pdo->prepare('INSERT INTO categories (name, slug) VALUES (?, ?)');
    $insProd = $pdo->prepare('INSERT INTO products (category_id, name, slug, description, price, stock, rating) VALUES (?, ?, ?, ?, ?, ?, ?)');
    $pdo->beginTransaction();
    foreach ($catalog as $cat => $items) {
        $insCat->execute([$cat, slugify($cat)]);
        $catId = (int) $pdo->lastInsertId();
        foreach ($items as [$name, $desc, $price, $stock, $rating]) {
            $insProd->execute([$catId, $name, slugify($name), $desc, $price, $stock, $rating]);
        }
    }
    $pdo->commit();
}

// ---------- Helpers ----------
function e(mixed $s): string { return htmlspecialchars((string) $s, ENT_QUOTES, 'UTF-8'); }
function money(float $amount): string { return 'Rs. ' . number_format($amount, 2); }
function slugify(string $s): string { return trim(preg_replace('/[^a-z0-9]+/', '-', strtolower($s)), '-'); }

function product(int $id): ?array
{
    $st = db()->prepare('SELECT p.*, c.name AS category FROM products p JOIN categories c ON c.id = p.category_id WHERE p.id = ?');
    $st->execute([$id]);
    return $st->fetch() ?: null;
}

function flash(?string $msg = null): ?string
{
    if ($msg !== null) { $_SESSION['flash'] = $msg; return null; }
    $m = $_SESSION['flash'] ?? null;
    unset($_SESSION['flash']);
    return $m;
}

function csrf_field(): string
{
    $_SESSION['csrf'] ??= bin2hex(random_bytes(16));
    return '<input type="hidden" name="csrf" value="' . e($_SESSION['csrf']) . '">';
}
function csrf_check(): void
{
    if (!hash_equals($_SESSION['csrf'] ?? '', (string) ($_POST['csrf'] ?? ''))) {
        http_response_code(400);
        exit('Invalid form token');
    }
}

function current_user(): ?array
{
    if (empty($_SESSION['user_id'])) return null;
    $st = db()->prepare('SELECT id, name, email, phone, address FROM users WHERE id = ?');
    $st->execute([$_SESSION['user_id']]);
    return $st->fetch() ?: null;
}

// ---------- Cart: stored in the session as [product_id => quantity] ----------
function cart(): array { return $_SESSION['cart'] ?? []; }
function cart_count(): int { return array_sum(cart()); }

/** Lines with current prices from the database (never trust prices sent by the browser). */
function cart_lines(): array
{
    $lines = [];
    foreach (cart() as $id => $qty) {
        $p = product((int) $id);
        if ($p) {
            $lines[] = ['product' => $p, 'qty' => $qty, 'line_total' => $p['price'] * $qty];
        }
    }
    return $lines;
}

/** Subtotal, coupon discount, VAT, shipping and grand total. */
function cart_totals(array $lines): array
{
    $subtotal = array_sum(array_column($lines, 'line_total'));
    $coupons = ['CSIT10' => 0.10, 'NEPAL5' => 0.05];
    $code = $_SESSION['coupon'] ?? '';
    $discount = round($subtotal * ($coupons[$code] ?? 0), 2);
    $taxable = $subtotal - $discount;
    $vat = round($taxable * VAT_RATE, 2);
    $shipping = ($subtotal == 0 || $taxable >= FREE_SHIPPING_FROM) ? 0.0 : SHIPPING_FEE;
    return ['subtotal' => $subtotal, 'coupon' => $code, 'discount' => $discount, 'vat' => $vat,
            'shipping' => $shipping, 'total' => round($taxable + $vat + $shipping, 2)];
}

// ---------- Layout ----------
function page_start(string $title, string $metaDescription = ''): void
{
    $user = current_user();
    $count = cart_count();
    $msg = flash();
    echo '<!DOCTYPE html><html lang="en"><head><meta charset="UTF-8">',
         '<meta name="viewport" content="width=device-width, initial-scale=1">',
         '<title>', e($title), ' | ', STORE_NAME, '</title>',
         $metaDescription ? '<meta name="description" content="' . e($metaDescription) . '">' : '',
         '<style>body{font-family:sans-serif;margin:0}header{background:#1f3a60;color:#fff;padding:10px 20px}',
         'header a{color:#fff;margin-right:14px}main{padding:20px;max-width:1000px}.grid{display:grid;grid-template-columns:repeat(auto-fill,minmax(210px,1fr));gap:14px}',
         '.card{border:1px solid #ddd;border-radius:6px;padding:12px}.price{color:#b33;font-weight:bold}.flash{background:#e7f7e7;padding:8px}',
         'table{border-collapse:collapse;width:100%}td,th{border-bottom:1px solid #ddd;padding:6px;text-align:left}.err{color:#b00}.muted{color:#777}</style>',
         '</head><body><header><strong>', STORE_NAME, '</strong> &nbsp; ',
         '<a href="ec_store_catalog.php">Products</a>',
         '<a href="ec_store_cart.php">Cart (', $count, ')</a>',
         $user ? '<a href="ec_store_account.php">' . e($user['name']) . '</a>' : '<a href="ec_store_account.php">Login / Register</a>',
         '</header><main>',
         $msg ? '<p class="flash">' . e($msg) . '</p>' : '';
}

function page_end(): void
{
    echo '</main><footer style="padding:10px 20px" class="muted">Demo store for CSC381 E-Commerce. ',
         'No real payments are made.</footer></body></html>';
}
