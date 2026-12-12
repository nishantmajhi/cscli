<?php
// Course: CSC381 E-Commerce
// Unit 4: Building E-commerce System - Checkout and transaction processing
// Checkout form (prefilled for logged-in users) with server-side validation, choice of
// payment method, then ONE database transaction that re-checks stock, reserves it,
// stores the order and its items with prices copied from the catalogue, and empties
// the cart. Cash on delivery is confirmed at once; online methods go to
// ec_store_payment_mock.php. Uses ec_store_common.php.
// Run: from programs/: php -S localhost:8000, open http://localhost:8000/php/ec_store_checkout.php

require __DIR__ . '/ec_store_common.php';
$pdo = db();
$lines = cart_lines();
$totals = cart_totals($lines);
$user = current_user();

if (!$lines) {
    flash('Your cart is empty.');
    header('Location: ec_store_cart.php');
    exit;
}

$methods = ['cod' => 'Cash on delivery', 'wallet' => 'Digital wallet (mock eSewa/Khalti-style gateway)', 'card' => 'Credit/debit card (mock gateway)'];
$form = ['name' => $user['name'] ?? '', 'email' => $user['email'] ?? '', 'phone' => $user['phone'] ?? '',
         'address' => $user['address'] ?? '', 'city' => 'Kathmandu', 'payment' => 'cod'];
$errors = [];

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    csrf_check();
    foreach ($form as $k => $v) {
        $form[$k] = trim((string) ($_POST[$k] ?? ''));
    }
    if (mb_strlen($form['name']) < 3) $errors['name'] = 'Enter your full name.';
    if (!filter_var($form['email'], FILTER_VALIDATE_EMAIL)) $errors['email'] = 'Enter a valid email.';
    if (!preg_match('/^9[78]\d{8}$/', $form['phone'])) $errors['phone'] = 'Enter a 10-digit mobile number (98/97...).';
    if (mb_strlen($form['address']) < 5) $errors['address'] = 'Enter a delivery address.';
    if (!in_array($form['city'], ['Kathmandu', 'Lalitpur', 'Bhaktapur', 'Pokhara'], true)) $errors['city'] = 'We deliver only to the listed cities.';
    if (!isset($methods[$form['payment']])) $errors['payment'] = 'Choose a payment method.';

    if (!$errors) {
        try {
            $pdo->beginTransaction();
            // Re-check and reserve stock inside the transaction: "stock >= qty" in the
            // UPDATE makes overselling impossible even if two customers order at once.
            $reserve = $pdo->prepare('UPDATE products SET stock = stock - ? WHERE id = ? AND stock >= ?');
            foreach ($lines as $l) {
                $reserve->execute([$l['qty'], $l['product']['id'], $l['qty']]);
                if ($reserve->rowCount() !== 1) {
                    throw new RuntimeException("Not enough stock for {$l['product']['name']}.");
                }
            }
            $status = $form['payment'] === 'cod' ? 'confirmed' : 'awaiting_payment';
            $pdo->prepare('INSERT INTO orders (user_id, customer_name, email, phone, address, subtotal, discount, vat, shipping, total, payment_method, status)
                           VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)')
                ->execute([$user['id'] ?? null, $form['name'], $form['email'], $form['phone'], $form['address'] . ', ' . $form['city'],
                           $totals['subtotal'], $totals['discount'], $totals['vat'], $totals['shipping'], $totals['total'], $form['payment'], $status]);
            $orderId = (int) $pdo->lastInsertId();
            $item = $pdo->prepare('INSERT INTO order_items (order_id, product_id, name, price, qty) VALUES (?, ?, ?, ?, ?)');
            foreach ($lines as $l) {
                // copy name and price: later catalogue changes must not alter old orders
                $item->execute([$orderId, $l['product']['id'], $l['product']['name'], $l['product']['price'], $l['qty']]);
            }
            $pdo->commit();
        } catch (Throwable $ex) {
            $pdo->rollBack();
            $errors['order'] = $ex instanceof RuntimeException ? $ex->getMessage() : 'Could not place the order, please try again.';
        }

        if (!$errors) {
            unset($_SESSION['cart'], $_SESSION['coupon']);
            $_SESSION['my_orders'][] = $orderId;          // lets a guest view their own order
            if ($form['payment'] === 'cod') {
                flash("Order #$orderId placed. Pay " . money($totals['total']) . ' on delivery.');
                header("Location: ec_store_account.php?order=$orderId", true, 303);
            } else {
                header("Location: ec_store_payment_mock.php?step=start&order=$orderId", true, 303);
            }
            exit;
        }
    }
}

page_start('Checkout');
$err = fn(string $k) => isset($errors[$k]) ? ' <span class="err">' . e($errors[$k]) . '</span>' : '';
?>
<h1>Checkout</h1>
<?= isset($errors['order']) ? '<p class="err">' . e($errors['order']) . '</p>' : '' ?>
<?php if (!$user): ?><p class="muted">Checking out as a guest. <a href="ec_store_account.php">Log in</a> to see your orders later.</p><?php endif; ?>
<div style="display:flex;gap:30px;flex-wrap:wrap">
<form method="post" style="flex:1;min-width:300px"><?= csrf_field() ?>
    <h2>Delivery details</h2>
    <p>Full name<br><input name="name" value="<?= e($form['name']) ?>" size="35"><?= $err('name') ?></p>
    <p>Email<br><input name="email" type="email" value="<?= e($form['email']) ?>" size="35"><?= $err('email') ?></p>
    <p>Mobile<br><input name="phone" value="<?= e($form['phone']) ?>" size="15"><?= $err('phone') ?></p>
    <p>Address<br><textarea name="address" rows="2" cols="35"><?= e($form['address']) ?></textarea><?= $err('address') ?></p>
    <p>City<br><select name="city">
        <?php foreach (['Kathmandu', 'Lalitpur', 'Bhaktapur', 'Pokhara'] as $c): ?>
            <option <?= $c === $form['city'] ? 'selected' : '' ?>><?= $c ?></option>
        <?php endforeach; ?></select><?= $err('city') ?></p>
    <h2>Payment</h2>
    <?php foreach ($methods as $k => $label): ?>
        <label><input type="radio" name="payment" value="<?= $k ?>" <?= $form['payment'] === $k ? 'checked' : '' ?>> <?= e($label) ?></label><br>
    <?php endforeach; ?><?= $err('payment') ?>
    <p><button>Place order (<?= money($totals['total']) ?>)</button></p>
</form>
<div style="flex:1;min-width:260px">
    <h2>Order summary</h2>
    <table>
        <?php foreach ($lines as $l): ?>
            <tr><td><?= e($l['product']['name']) ?> x <?= (int) $l['qty'] ?></td><td><?= money($l['line_total']) ?></td></tr>
        <?php endforeach; ?>
        <tr><td>Subtotal</td><td><?= money($totals['subtotal']) ?></td></tr>
        <?php if ($totals['discount'] > 0): ?><tr><td>Discount</td><td>- <?= money($totals['discount']) ?></td></tr><?php endif; ?>
        <tr><td>VAT 13%</td><td><?= money($totals['vat']) ?></td></tr>
        <tr><td>Shipping</td><td><?= money($totals['shipping']) ?></td></tr>
        <tr><th>Total</th><th><?= money($totals['total']) ?></th></tr>
    </table>
</div>
</div>
<?php page_end();
