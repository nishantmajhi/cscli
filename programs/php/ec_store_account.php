<?php
// Course: CSC381 E-Commerce
// Unit 4: Building E-commerce System - Customer accounts
// Register (password_hash), log in (password_verify + session_regenerate_id), edit the
// profile used to prefill checkout, see order history and one order's details and
// payment status, and log out. Guests can view orders they placed in this session.
// Uses ec_store_common.php.
// Run: from programs/: php -S localhost:8000, open http://localhost:8000/php/ec_store_account.php

require __DIR__ . '/ec_store_common.php';
$pdo = db();
$user = current_user();
$errors = [];

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    csrf_check();
    $action = $_POST['action'] ?? '';
    $email = strtolower(trim($_POST['email'] ?? ''));

    if ($action === 'register') {
        $name = trim($_POST['name'] ?? '');
        $pass = $_POST['password'] ?? '';
        if (mb_strlen($name) < 3) $errors[] = 'Name is too short.';
        if (!filter_var($email, FILTER_VALIDATE_EMAIL)) $errors[] = 'Invalid email.';
        if (strlen($pass) < 8) $errors[] = 'Password must have at least 8 characters.';
        if (!$errors) {
            try {
                $pdo->prepare('INSERT INTO users (name, email, password_hash) VALUES (?, ?, ?)')
                    ->execute([$name, $email, password_hash($pass, PASSWORD_DEFAULT)]);
                session_regenerate_id(true);
                $_SESSION['user_id'] = (int) $pdo->lastInsertId();
                flash('Welcome, your account was created.');
                header('Location: ec_store_account.php', true, 303);
                exit;
            } catch (PDOException) {
                $errors[] = 'An account with this email already exists.';
            }
        }
    } elseif ($action === 'login') {
        $st = $pdo->prepare('SELECT id, password_hash FROM users WHERE email = ?');
        $st->execute([$email]);
        $row = $st->fetch();
        if ($row && password_verify($_POST['password'] ?? '', $row['password_hash'])) {
            session_regenerate_id(true);                 // the cart in the session is kept
            $_SESSION['user_id'] = (int) $row['id'];
            flash('Logged in.');
            header('Location: ec_store_account.php', true, 303);
            exit;
        }
        $errors[] = 'Wrong email or password.';
    } elseif ($action === 'profile' && $user) {
        $phone = trim($_POST['phone'] ?? '');
        if ($phone !== '' && !preg_match('/^9[78]\d{8}$/', $phone)) {
            $errors[] = 'Mobile must be 10 digits starting with 98 or 97.';
        } else {
            $pdo->prepare('UPDATE users SET phone = ?, address = ? WHERE id = ?')
                ->execute([$phone, trim($_POST['address'] ?? ''), $user['id']]);
            flash('Profile saved.');
            header('Location: ec_store_account.php', true, 303);
            exit;
        }
    } elseif ($action === 'logout') {
        unset($_SESSION['user_id']);
        session_regenerate_id(true);
        flash('Logged out.');
        header('Location: ec_store_catalog.php', true, 303);
        exit;
    }
}

// ---------- One order (owner or the guest who placed it) ----------
if (isset($_GET['order'])) {
    $st = $pdo->prepare('SELECT * FROM orders WHERE id = ?');
    $st->execute([(int) $_GET['order']]);
    $order = $st->fetch();
    $allowed = $order && (($user && (int) $order['user_id'] === $user['id']) || in_array($order['id'], $_SESSION['my_orders'] ?? [], false));
    page_start('Order details');
    if (!$allowed) {
        echo '<h1>Order not found</h1>';           // same answer for "missing" and "not yours"
        page_end();
        exit;
    }
    $items = $pdo->prepare('SELECT * FROM order_items WHERE order_id = ?');
    $items->execute([$order['id']]);
    $pays = $pdo->prepare('SELECT * FROM payments WHERE order_id = ? ORDER BY id');
    $pays->execute([$order['id']]);
    echo '<h1>Order #', (int) $order['id'], '</h1><p>Status: <strong>', e($order['status']), '</strong> | placed ', e($order['created_at']),
         ' | payment: ', e($order['payment_method']), '</p><p>Deliver to: ', e($order['customer_name']), ', ', e($order['address']), ', ', e($order['phone']), '</p><table>';
    foreach ($items as $it) {
        echo '<tr><td>', e($it['name']), ' x ', (int) $it['qty'], '</td><td>', money($it['price'] * $it['qty']), '</td></tr>';
    }
    foreach (['subtotal' => 'Subtotal', 'discount' => 'Discount', 'vat' => 'VAT', 'shipping' => 'Shipping', 'total' => 'Total'] as $k => $label) {
        echo '<tr><th>', $label, '</th><th>', money((float) $order[$k]), '</th></tr>';
    }
    echo '</table><h2>Payments</h2><ul>';
    foreach ($pays as $p) {
        echo '<li>', e($p['created_at']), ': ', e($p['status']), ' ', money((float) $p['amount']), ' (gateway ref ', e($p['gateway_ref']), ')</li>';
    }
    echo '</ul><p><a href="ec_store_account.php">My account</a></p>';
    page_end();
    exit;
}

page_start('My account');
foreach ($errors as $er) echo '<p class="err">', e($er), '</p>';

if ($user) {
    $orders = $pdo->prepare('SELECT id, total, status, created_at FROM orders WHERE user_id = ? ORDER BY id DESC');
    $orders->execute([$user['id']]);
    $orders = $orders->fetchAll();
    ?>
    <h1>Hello, <?= e($user['name']) ?></h1>
    <form method="post"><?= csrf_field() ?>
        <p>Email: <?= e($user['email']) ?></p>
        <p>Mobile <input name="phone" value="<?= e($user['phone']) ?>"> Address <input name="address" value="<?= e($user['address']) ?>" size="30">
           <button name="action" value="profile">Save profile</button></p>
    </form>
    <h2>Order history</h2>
    <?php if (!$orders): ?><p>No orders yet. <a href="ec_store_catalog.php">Start shopping</a></p><?php else: ?>
        <table><tr><th>Order</th><th>Date</th><th>Total</th><th>Status</th></tr>
        <?php foreach ($orders as $o): ?>
            <tr><td><a href="?order=<?= (int) $o['id'] ?>">#<?= (int) $o['id'] ?></a></td><td><?= e($o['created_at']) ?></td>
                <td><?= money((float) $o['total']) ?></td><td><?= e($o['status']) ?></td></tr>
        <?php endforeach; ?></table>
    <?php endif; ?>
    <form method="post"><?= csrf_field() ?><p><button name="action" value="logout">Log out</button></p></form>
    <?php
} else {
    ?>
    <div style="display:flex;gap:40px;flex-wrap:wrap">
        <form method="post"><?= csrf_field() ?><h2>Log in</h2>
            <p>Email<br><input name="email" type="email" required></p>
            <p>Password<br><input name="password" type="password" required></p>
            <button name="action" value="login">Log in</button></form>
        <form method="post"><?= csrf_field() ?><h2>Create an account</h2>
            <p>Name<br><input name="name" required></p>
            <p>Email<br><input name="email" type="email" required></p>
            <p>Password (8+ characters)<br><input name="password" type="password" minlength="8" required></p>
            <button name="action" value="register">Register</button></form>
    </div>
    <?php
}
page_end();
