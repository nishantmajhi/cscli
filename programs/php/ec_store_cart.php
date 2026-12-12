<?php
// Course: CSC381 E-Commerce
// Unit 4: Building E-commerce System - Building a shopping cart (session based)
// The cart lives in $_SESSION as [product_id => qty]: add (checking stock), update
// quantities, remove, empty, apply a coupon code, and totals with discount, 13% VAT and
// shipping, always recomputed from database prices. Uses ec_store_common.php.
// Run: from programs/: php -S localhost:8000, open http://localhost:8000/php/ec_store_cart.php

require __DIR__ . '/ec_store_common.php';

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    csrf_check();
    $action = $_POST['action'] ?? '';
    $cart = cart();

    switch ($action) {
        case 'add':
            $p = product((int) ($_POST['product_id'] ?? 0));
            $qty = max(1, (int) ($_POST['qty'] ?? 1));
            if (!$p) {
                flash('Unknown product.');
            } else {
                $newQty = ($cart[$p['id']] ?? 0) + $qty;
                if ($newQty > $p['stock']) {
                    flash("Sorry, only {$p['stock']} of {$p['name']} in stock.");
                } else {
                    $cart[$p['id']] = $newQty;
                    flash("Added {$qty} x {$p['name']} to your cart.");
                }
            }
            break;

        case 'update':
            foreach ((array) ($_POST['qty'] ?? []) as $id => $qty) {
                $p = product((int) $id);
                $qty = (int) $qty;
                if (!$p || $qty <= 0) {
                    unset($cart[$id]);                       // quantity 0 removes the line
                } else {
                    $cart[$id] = min($qty, (int) $p['stock']);
                }
            }
            flash('Cart updated.');
            break;

        case 'remove':
            unset($cart[(int) ($_POST['product_id'] ?? 0)]);
            flash('Item removed.');
            break;

        case 'clear':
            $cart = [];
            unset($_SESSION['coupon']);
            flash('Cart emptied.');
            break;

        case 'coupon':
            $code = strtoupper(trim($_POST['coupon'] ?? ''));
            if (in_array($code, ['CSIT10', 'NEPAL5'], true)) {
                $_SESSION['coupon'] = $code;
                flash("Coupon $code applied.");
            } else {
                unset($_SESSION['coupon']);
                flash('Invalid coupon code.');
            }
            break;
    }
    $_SESSION['cart'] = $cart;
    // Redirect back (Post/Redirect/Get): refreshing will not add the item twice
    header('Location: ec_store_cart.php', true, 303);
    exit;
}

$lines = cart_lines();
$t = cart_totals($lines);
page_start('Your cart');
echo '<h1>Shopping cart</h1>';
if (!$lines) {
    echo '<p>Your cart is empty. <a href="ec_store_catalog.php">Continue shopping</a></p>';
    page_end();
    exit;
}
?>
<form method="post"><?= csrf_field() ?>
<table>
    <tr><th>Product</th><th>Price</th><th>Qty</th><th>Total</th><th></th></tr>
    <?php foreach ($lines as $l): $p = $l['product']; ?>
        <tr>
            <td><a href="ec_store_catalog.php?id=<?= (int) $p['id'] ?>"><?= e($p['name']) ?></a></td>
            <td><?= money((float) $p['price']) ?></td>
            <td><input type="number" name="qty[<?= (int) $p['id'] ?>]" value="<?= (int) $l['qty'] ?>" min="0" max="<?= (int) $p['stock'] ?>" style="width:60px"></td>
            <td><?= money($l['line_total']) ?></td>
            <td><button form="rm<?= (int) $p['id'] ?>">Remove</button></td>
        </tr>
    <?php endforeach; ?>
</table>
<p><button name="action" value="update">Update quantities</button>
   <button name="action" value="clear" onclick="return confirm('Empty the cart?')">Empty cart</button></p>
</form>
<?php foreach ($lines as $l): ?>
    <form id="rm<?= (int) $l['product']['id'] ?>" method="post"><?= csrf_field() ?>
        <input type="hidden" name="action" value="remove"><input type="hidden" name="product_id" value="<?= (int) $l['product']['id'] ?>"></form>
<?php endforeach; ?>

<form method="post"><?= csrf_field() ?>
    Coupon: <input name="coupon" value="<?= e($t['coupon']) ?>" placeholder="CSIT10"> <button name="action" value="coupon">Apply</button>
    <span class="muted">(try CSIT10 or NEPAL5)</span>
</form>

<table style="max-width:380px;margin-top:12px">
    <tr><td>Subtotal</td><td><?= money($t['subtotal']) ?></td></tr>
    <?php if ($t['discount'] > 0): ?><tr><td>Discount (<?= e($t['coupon']) ?>)</td><td>- <?= money($t['discount']) ?></td></tr><?php endif; ?>
    <tr><td>VAT 13%</td><td><?= money($t['vat']) ?></td></tr>
    <tr><td>Shipping <?= $t['shipping'] == 0 ? '(free over ' . money(FREE_SHIPPING_FROM) . ')' : '' ?></td><td><?= money($t['shipping']) ?></td></tr>
    <tr><th>Total</th><th><?= money($t['total']) ?></th></tr>
</table>
<p><a href="ec_store_catalog.php">Continue shopping</a> &nbsp; <a href="ec_store_checkout.php"><strong>Proceed to checkout &raquo;</strong></a></p>
<?php page_end();
