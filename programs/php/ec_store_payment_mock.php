<?php
// Course: CSC381 E-Commerce
// Unit 4: Integration with payment gateways (Unit 3: E-payment systems) - SIMULATED gateway
// The redirect flow used by wallets such as eSewa/Khalti and card gateways, with a FAKE
// gateway inside this file (no real money, no real credentials):
//   1. start:    the merchant signs (HMAC-SHA256) amount + transaction id and posts to the gateway
//   2. gateway:  the "gateway" checks the signature and the customer approves or declines
//   3. callback: the merchant verifies the gateway's signed response and the amount, asks the
//                gateway for the status (server-to-server), then marks the order paid exactly once.
// Run: place an online-payment order via ec_store_checkout.php (php -S localhost:8000 in programs/).

require __DIR__ . '/ec_store_common.php';
$pdo = db();

// Shared secret between merchant and gateway. A real key comes from the gateway's merchant
// dashboard and is kept in configuration, never in code or in the browser.
const MOCK_SECRET = 'mock-secret-for-teaching-only';
const MERCHANT_CODE = 'EPAYTEST';

function sign(array $fields): string
{
    // Sign a fixed, documented field order: "total_amount=..,transaction_uuid=..,product_code=.."
    $message = implode(',', array_map(fn($k) => "$k={$fields[$k]}", ['total_amount', 'transaction_uuid', 'product_code']));
    return base64_encode(hash_hmac('sha256', $message, MOCK_SECRET, true));
}

function load_order(PDO $pdo, int $id): ?array
{
    $st = $pdo->prepare('SELECT * FROM orders WHERE id = ?');
    $st->execute([$id]);
    return $st->fetch() ?: null;
}

/** Stands in for the gateway's server-to-server "transaction status" API. */
function gateway_status_api(string $uuid): string
{
    return $_SESSION['mock_gateway'][$uuid] ?? 'NOT_FOUND';
}

$step = $_GET['step'] ?? '';
$self = 'ec_store_payment_mock.php';

// ================= 1. Merchant: build and sign the payment request =================
if ($step === 'start') {
    $order = load_order($pdo, (int) ($_GET['order'] ?? 0));
    if (!$order || !in_array($order['id'], $_SESSION['my_orders'] ?? [], false) || $order['status'] !== 'awaiting_payment') {
        http_response_code(400);
        exit('This order cannot be paid.');
    }
    $req = [
        'total_amount'     => number_format((float) $order['total'], 2, '.', ''),
        'transaction_uuid' => $order['id'] . '-' . bin2hex(random_bytes(4)),   // unique per attempt
        'product_code'     => MERCHANT_CODE,
        'success_url'      => "$self?step=callback",
        'failure_url'      => "$self?step=callback",
    ];
    $req['signature'] = sign($req);
    page_start('Redirecting to payment');
    echo '<h1>Redirecting to the payment gateway...</h1>',
         '<p class="muted">The browser posts these signed fields to the gateway (shown for learning):</p>',
         '<form id="pay" method="post" action="', $self, '?step=gateway"><table>';
    foreach ($req as $k => $v) {
        echo '<tr><th>', e($k), '</th><td><input type="hidden" name="', e($k), '" value="', e($v), '">', e($v), '</td></tr>';
    }
    echo '</table><p><button>Continue to gateway</button></p></form>';
    page_end();
    exit;
}

// ================= 2. The mock gateway's own page =================
if ($step === 'gateway') {
    $req = array_map('strval', $_POST);
    $valid = isset($req['signature']) && hash_equals(sign($req + ['total_amount' => '', 'transaction_uuid' => '', 'product_code' => '']), $req['signature']);
    $decision = $req['decision'] ?? '';
    if ($valid && in_array($decision, ['approve', 'decline'], true)) {
        // Gateway records the result, then redirects the customer back with a signed response
        $status = $decision === 'approve' ? 'COMPLETE' : 'FAILED';
        $_SESSION['mock_gateway'][$req['transaction_uuid']] = $status;
        $resp = ['transaction_code' => strtoupper(bin2hex(random_bytes(5))), 'status' => $status,
                 'total_amount' => $req['total_amount'], 'transaction_uuid' => $req['transaction_uuid'],
                 'product_code' => $req['product_code']];
        $resp['signature'] = sign($resp);
        header('Location: ' . $req['success_url'] . '&data=' . urlencode(base64_encode(json_encode($resp))), true, 303);
        exit;
    }
    echo '<!DOCTYPE html><html lang="en"><head><meta charset="UTF-8"><title>MOCK PAYMENT GATEWAY</title>',
         '<style>body{font-family:sans-serif;background:#f3f7f3;margin:40px}.box{background:#fff;border:2px dashed #2a8a2a;padding:20px;max-width:440px}</style></head><body><div class="box">',
         '<h1>MOCK PAYMENT GATEWAY</h1><p><strong>Simulation only: no money moves and no credentials are asked for.</strong></p>';
    if (!$valid) {
        echo '<p style="color:#b00">Signature check FAILED: the request was changed after the merchant signed it.</p></div></body></html>';
        exit;
    }
    echo '<p>Merchant: ', e($req['product_code']), '<br>Amount: <strong>Rs. ', e($req['total_amount']), '</strong><br>Transaction: ', e($req['transaction_uuid']), '</p>',
         '<form method="post" action="', $self, '?step=gateway">';
    foreach ($req as $k => $v) {
        echo '<input type="hidden" name="', e($k), '" value="', e($v), '">';
    }
    echo '<button name="decision" value="approve">Approve payment</button> ',
         '<button name="decision" value="decline">Decline</button></form></div></body></html>';
    exit;
}

// ================= 3. Merchant: verify the gateway's response =================
if ($step === 'callback') {
    $resp = json_decode(base64_decode((string) ($_GET['data'] ?? ''), true) ?: '', true);
    $orderId = (int) explode('-', $resp['transaction_uuid'] ?? '0')[0];
    $order = load_order($pdo, $orderId);
    $problems = [];
    if (!is_array($resp) || !hash_equals(sign($resp + ['total_amount' => '', 'transaction_uuid' => '', 'product_code' => '']), (string) ($resp['signature'] ?? ''))) {
        $problems[] = 'invalid signature';
    }
    if (!$order) {
        $problems[] = 'unknown order';
    } elseif (number_format((float) $order['total'], 2, '.', '') !== ($resp['total_amount'] ?? '')) {
        $problems[] = 'amount does not match the order';           // protects against a tampered amount
    }
    if (!$problems && gateway_status_api($resp['transaction_uuid']) !== $resp['status']) {
        $problems[] = 'status not confirmed by the gateway API';
    }

    if ($problems) {
        page_start('Payment error');
        echo '<h1>Payment could not be verified</h1><p class="err">', e(implode('; ', $problems)), '</p>';
        page_end();
        exit;
    }

    if ($order['status'] === 'awaiting_payment') {                    // idempotent: process only once
        $pdo->beginTransaction();
        if ($resp['status'] === 'COMPLETE') {
            $pdo->prepare("UPDATE orders SET status = 'paid' WHERE id = ?")->execute([$orderId]);
        } else {
            // Payment failed: cancel the order and release the reserved stock
            $pdo->prepare("UPDATE orders SET status = 'payment_failed' WHERE id = ?")->execute([$orderId]);
            $items = $pdo->prepare('SELECT product_id, qty FROM order_items WHERE order_id = ?');
            $items->execute([$orderId]);
            $restock = $pdo->prepare('UPDATE products SET stock = stock + ? WHERE id = ?');
            foreach ($items as $it) {
                $restock->execute([$it['qty'], $it['product_id']]);
            }
        }
        $pdo->prepare('INSERT INTO payments (order_id, gateway_ref, amount, status) VALUES (?, ?, ?, ?)')
            ->execute([$orderId, $resp['transaction_code'], $resp['total_amount'], $resp['status']]);
        $pdo->commit();
    }
    flash($resp['status'] === 'COMPLETE'
        ? "Payment received (ref {$resp['transaction_code']}). Thank you for your order #$orderId!"
        : "Payment declined for order #$orderId. The items were returned to stock.");
    header("Location: ec_store_account.php?order=$orderId", true, 303);
    exit;
}

http_response_code(400);
echo 'Unknown step. Start from ec_store_checkout.php.';
