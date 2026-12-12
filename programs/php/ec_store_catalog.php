<?php
// Course: CSC381 E-Commerce
// Unit 4: Building E-commerce System - Building catalogs: dynamic product catalogue
// Products and categories come from the database: category menu with counts, keyword
// search, price filter, sorting, stock badges, a product detail page (?id=) and an
// "Add to cart" form that posts to ec_store_cart.php. Uses ec_store_common.php.
// Run: from programs/: php -S localhost:8000, open http://localhost:8000/php/ec_store_catalog.php

require __DIR__ . '/ec_store_common.php';
$pdo = db();

// ---------- Product detail page ----------
if (isset($_GET['id'])) {
    $p = product((int) $_GET['id']);
    if (!$p) {
        http_response_code(404);
        page_start('Product not found');
        echo '<h1>Product not found</h1><p><a href="ec_store_catalog.php">Back to products</a></p>';
        page_end();
        exit;
    }
    page_start($p['name'], $p['description']);
    echo '<p class="muted"><a href="ec_store_catalog.php">Products</a> / <a href="?cat=', e(slugify($p['category'])), '">',
         e($p['category']), '</a> / ', e($p['name']), '</p>';
    echo '<h1>', e($p['name']), '</h1><p>', e($p['description']), '</p>';
    echo '<p class="price">', money((float) $p['price']), '</p><p>Rating: ', str_repeat('&#9733;', (int) round((float) $p['rating'])), ' (', e($p['rating']), ')</p>';
    if ($p['stock'] > 0) {
        echo '<form method="post" action="ec_store_cart.php">', csrf_field(),
             '<input type="hidden" name="product_id" value="', (int) $p['id'], '">',
             'Qty <input type="number" name="qty" value="1" min="1" max="', (int) $p['stock'], '"> ',
             '<button name="action" value="add">Add to cart</button> <span class="muted">', (int) $p['stock'], ' in stock</span></form>';
    } else {
        echo '<p class="err">Out of stock</p>';
    }
    // Related products from the same category (a simple, content-based recommendation)
    $rel = $pdo->prepare('SELECT id, name, price FROM products WHERE category_id = ? AND id <> ? ORDER BY rating DESC LIMIT 3');
    $rel->execute([$p['category_id'], $p['id']]);
    $related = $rel->fetchAll();
    if ($related) {
        echo '<h2>Related products</h2><ul>';
        foreach ($related as $r) {
            echo '<li><a href="?id=', (int) $r['id'], '">', e($r['name']), '</a> ', money((float) $r['price']), '</li>';
        }
        echo '</ul>';
    }
    page_end();
    exit;
}

// ---------- Product list with filters ----------
$cat = $_GET['cat'] ?? '';
$q = trim($_GET['q'] ?? '');
$max = filter_var($_GET['max'] ?? '', FILTER_VALIDATE_FLOAT) ?: null;
$sorts = ['name' => 'p.name ASC', 'price_asc' => 'p.price ASC', 'price_desc' => 'p.price DESC', 'rating' => 'p.rating DESC'];
$sort = array_key_exists($_GET['sort'] ?? '', $sorts) ? $_GET['sort'] : 'name';   // whitelist: ORDER BY cannot be a parameter

$where = [];
$params = [];
if ($cat !== '') { $where[] = 'c.slug = ?'; $params[] = $cat; }
if ($q !== '')   { $where[] = '(p.name LIKE ? OR p.description LIKE ?)'; $params[] = "%$q%"; $params[] = "%$q%"; }
if ($max)        { $where[] = 'p.price <= ?'; $params[] = $max; }
$sql = 'SELECT p.*, c.name AS category FROM products p JOIN categories c ON c.id = p.category_id'
     . ($where ? ' WHERE ' . implode(' AND ', $where) : '') . ' ORDER BY ' . $sorts[$sort];
$st = $pdo->prepare($sql);
$st->execute($params);
$products = $st->fetchAll();

$categories = $pdo->query('SELECT c.name, c.slug, COUNT(p.id) AS n FROM categories c LEFT JOIN products p ON p.category_id = c.id GROUP BY c.id ORDER BY c.name')->fetchAll();

page_start('Products', 'Laptops, mobiles, accessories and books at the best prices in Nepal.');
echo '<h1>Products</h1><p>Categories: <a href="?">All</a>';
foreach ($categories as $c) {
    $style = $c['slug'] === $cat ? ' style="font-weight:bold"' : '';
    echo ' | <a href="?cat=', e($c['slug']), '"', $style, '>', e($c['name']), ' (', (int) $c['n'], ')</a>';
}
echo '</p>';
?>
<form method="get">
    <input type="hidden" name="cat" value="<?= e($cat) ?>">
    <input name="q" value="<?= e($q) ?>" placeholder="Search products">
    Max price <input name="max" type="number" value="<?= e($max ?? '') ?>" style="width:90px">
    <select name="sort">
        <?php foreach (['name' => 'Name', 'price_asc' => 'Price: low to high', 'price_desc' => 'Price: high to low', 'rating' => 'Top rated'] as $k => $label): ?>
            <option value="<?= $k ?>" <?= $k === $sort ? 'selected' : '' ?>><?= $label ?></option>
        <?php endforeach; ?>
    </select>
    <button>Apply</button>
</form>
<p class="muted"><?= count($products) ?> product(s)</p>
<div class="grid">
<?php foreach ($products as $p): ?>
    <div class="card">
        <div class="muted"><?= e($p['category']) ?></div>
        <h3><a href="?id=<?= (int) $p['id'] ?>"><?= e($p['name']) ?></a></h3>
        <p class="price"><?= money((float) $p['price']) ?></p>
        <?php if ($p['stock'] > 0): ?>
            <form method="post" action="ec_store_cart.php"><?= csrf_field() ?>
                <input type="hidden" name="product_id" value="<?= (int) $p['id'] ?>">
                <input type="hidden" name="qty" value="1">
                <button name="action" value="add">Add to cart</button>
                <?= $p['stock'] < 5 ? '<span class="err">Only ' . (int) $p['stock'] . ' left</span>' : '' ?>
            </form>
        <?php else: ?>
            <p class="err">Out of stock</p>
        <?php endif; ?>
    </div>
<?php endforeach; ?>
</div>
<?php page_end();
