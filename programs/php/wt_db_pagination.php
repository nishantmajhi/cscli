<?php
// Course: CSC329 Web Technology
// Unit 6: Working with PHP and MySQL - Pagination with LIMIT and OFFSET
// Splits 53 products into pages: validates ?page= and ?per=, counts rows, computes the
// number of pages and the OFFSET, fetches one page with a prepared LIMIT query, and
// prints Previous/numbered/Next links. Works from the terminal too: php wt_db_pagination.php 3
// Run: from programs/: php -S localhost:8000, open http://localhost:8000/php/wt_db_pagination.php

// MySQL: new PDO('mysql:host=localhost;dbname=csit;charset=utf8mb4', 'root', '', $opts)
$pdo = new PDO('sqlite::memory:', null, null, [
    PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
    PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
]);
$pdo->exec("CREATE TABLE products (id INTEGER PRIMARY KEY, name TEXT, price REAL)");
$ins = $pdo->prepare("INSERT INTO products (name, price) VALUES (?, ?)");
$pdo->beginTransaction();
for ($i = 1; $i <= 53; $i++) {
    $ins->execute([sprintf("Product %02d", $i), 100 + ($i * 37) % 900]);
}
$pdo->commit();

// ---- 1. Read and validate the page number (from the URL, or argv in the terminal) ----
$perPage = filter_var($_GET['per'] ?? 10, FILTER_VALIDATE_INT, ['options' => ['min_range' => 5, 'max_range' => 50]]) ?: 10;
$page = filter_var($_GET['page'] ?? ($argv[1] ?? 1), FILTER_VALIDATE_INT, ['options' => ['min_range' => 1]]) ?: 1;

// ---- 2. Total rows and pages ----
$total = (int) $pdo->query("SELECT COUNT(*) FROM products")->fetchColumn();
$pages = max(1, (int) ceil($total / $perPage));
$page = min($page, $pages);                         // page 99 -> last page
$offset = ($page - 1) * $perPage;

// ---- 3. Fetch only this page. LIMIT/OFFSET must be bound as integers ----
$stmt = $pdo->prepare("SELECT id, name, price FROM products ORDER BY id LIMIT :limit OFFSET :offset");
$stmt->bindValue(':limit', $perPage, PDO::PARAM_INT);
$stmt->bindValue(':offset', $offset, PDO::PARAM_INT);
$stmt->execute();
$rows = $stmt->fetchAll();

// ---- 4. Page links: Previous 1 2 ... Next, keeping the per-page setting ----
function pageLink(int $p, int $per, string $text, bool $active = true): string
{
    return $active ? "<a href=\"?page=$p&amp;per=$per\">$text</a>" : "<span>$text</span>";
}
$links = [pageLink($page - 1, $perPage, '&laquo; Previous', $page > 1)];
for ($p = max(1, $page - 2); $p <= min($pages, $page + 2); $p++) {   // a window of 5 pages
    $links[] = $p === $page ? "<strong>$p</strong>" : pageLink($p, $perPage, (string) $p);
}
$links[] = pageLink($page + 1, $perPage, 'Next &raquo;', $page < $pages);

$from = $total ? $offset + 1 : 0;
$to = $offset + count($rows);

if (PHP_SAPI === 'cli') {                             // plain-text output in the terminal
    echo "Page $page of $pages (rows $from-$to of $total, LIMIT $perPage OFFSET $offset)\n";
    foreach ($rows as $r) {
        printf("  %3d  %-12s Rs. %6.2f\n", $r['id'], $r['name'], $r['price']);
    }
    echo "Links: ", strip_tags(html_entity_decode(implode(' ', $links))), "\n";
    exit;
}
?>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Pagination</title>
    <style>
        body { font-family: sans-serif; margin: 20px; }
        table { border-collapse: collapse; } td, th { border: 1px solid #aaa; padding: 4px 10px; }
        .pager a, .pager span, .pager strong { margin-right: 8px; } .pager span { color: #aaa; }
    </style>
</head>
<body>
<h1>Products</h1>
<p>Showing <?= $from ?>-<?= $to ?> of <?= $total ?> (page <?= $page ?> of <?= $pages ?>)</p>
<table>
    <tr><th>ID</th><th>Name</th><th>Price</th></tr>
    <?php foreach ($rows as $r): ?>
        <tr><td><?= $r['id'] ?></td><td><?= htmlspecialchars($r['name']) ?></td><td>Rs. <?= number_format($r['price'], 2) ?></td></tr>
    <?php endforeach; ?>
</table>
<p class="pager"><?= implode(' ', $links) ?></p>
<form method="get">Rows per page:
    <select name="per" onchange="this.form.submit()">
        <?php foreach ([5, 10, 20, 50] as $n): ?>
            <option <?= $n === $perPage ? 'selected' : '' ?>><?= $n ?></option>
        <?php endforeach; ?>
    </select>
</form>
</body>
</html>
