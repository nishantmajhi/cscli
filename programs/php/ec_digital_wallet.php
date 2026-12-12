<?php
// Course: CSC381 E-Commerce
// Unit 3: Electronic Payment System - Online stored value system, digital/mobile wallet,
// peer-to-peer payments and electronic bill presentment and payment (EBPP)
// A wallet ledger in a database: top-up from a bank, pay a merchant, send money to a friend
// (P2P), pay a presented electricity bill, daily limits, idempotency keys against double
// payments, and a balance that is always derived from double-entry ledger rows.
// Runs with SQLite in memory. Run: php ec_digital_wallet.php

$pdo = new PDO('sqlite::memory:', null, null, [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION, PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC]);
$pdo->exec("
    CREATE TABLE wallets (id TEXT PRIMARY KEY, owner TEXT, kind TEXT, daily_limit REAL);
    CREATE TABLE ledger (                       -- every transfer = one debit row + one credit row
        id INTEGER PRIMARY KEY, txn_id TEXT, wallet_id TEXT, amount REAL, memo TEXT, created_at TEXT);
    CREATE TABLE transactions (txn_id TEXT PRIMARY KEY, idem_key TEXT UNIQUE, type TEXT, status TEXT);
    CREATE TABLE bills (id TEXT PRIMARY KEY, biller TEXT, customer_wallet TEXT, amount REAL, due TEXT, status TEXT);
    INSERT INTO wallets VALUES
        ('BANK',   'Partner bank settlement account', 'system',   NULL),
        ('W-RAM',  'Ram Thapa',   'customer', 10000),
        ('W-SITA', 'Sita Rai',    'customer', 10000),
        ('M-MART', 'CSIT Mart',   'merchant', NULL),
        ('B-NEA',  'Electricity Authority', 'biller', NULL),
        ('FEES',   'Wallet company fee income', 'system', NULL);
");
$clock = strtotime('2026-12-08 09:00:00');

function balance(PDO $pdo, string $wallet): float
{
    $st = $pdo->prepare('SELECT COALESCE(SUM(amount), 0) FROM ledger WHERE wallet_id = ?');
    $st->execute([$wallet]);
    return round((float) $st->fetchColumn(), 2);
}

function spentToday(PDO $pdo, string $wallet, string $day): float
{
    $st = $pdo->prepare("SELECT COALESCE(-SUM(amount), 0) FROM ledger WHERE wallet_id = ? AND amount < 0 AND substr(created_at, 1, 10) = ?");
    $st->execute([$wallet, $day]);
    return (float) $st->fetchColumn();
}

/** Move money atomically: checks, then debit + credit (+ optional fee) in one transaction. */
function transfer(PDO $pdo, string $type, string $from, string $to, float $amount, string $memo, string $idemKey, float $fee = 0): string
{
    global $clock;
    $clock += 60;
    $now = date('Y-m-d H:i:s', $clock);
    // Idempotency: the same request (e.g. user double-clicks Pay) must not be applied twice
    $st = $pdo->prepare('SELECT txn_id FROM transactions WHERE idem_key = ?');
    $st->execute([$idemKey]);
    if ($done = $st->fetchColumn()) return "DUPLICATE ignored (already processed as $done)";
    if ($amount <= 0) return 'REJECTED: amount must be positive';

    $pdo->beginTransaction();
    try {
        $w = $pdo->prepare('SELECT * FROM wallets WHERE id = ?');
        $w->execute([$from]);
        $wallet = $w->fetch();
        if ($wallet['kind'] !== 'system' && balance($pdo, $from) < $amount + $fee) {
            throw new RuntimeException('insufficient balance');
        }
        if ($wallet['daily_limit'] && spentToday($pdo, $from, substr($now, 0, 10)) + $amount > $wallet['daily_limit']) {
            throw new RuntimeException('daily limit of Rs. ' . $wallet['daily_limit'] . ' exceeded');
        }
        $txn = 'TXN' . str_pad((string) random_int(1, 999999), 6, '0', STR_PAD_LEFT);
        $ins = $pdo->prepare('INSERT INTO ledger (txn_id, wallet_id, amount, memo, created_at) VALUES (?, ?, ?, ?, ?)');
        $ins->execute([$txn, $from, -$amount, $memo, $now]);
        $ins->execute([$txn, $to, $amount, $memo, $now]);
        if ($fee > 0) {
            $ins->execute([$txn, $from, -$fee, "fee: $memo", $now]);
            $ins->execute([$txn, 'FEES', $fee, "fee: $memo", $now]);
        }
        $pdo->prepare("INSERT INTO transactions VALUES (?, ?, ?, 'success')")->execute([$txn, $idemKey, $type]);
        $pdo->commit();
        return "OK $txn";
    } catch (RuntimeException $e) {
        $pdo->rollBack();
        return 'REJECTED: ' . $e->getMessage();
    }
}

function show(PDO $pdo, string $title): void
{
    echo "$title\n";
    foreach (['W-RAM', 'W-SITA', 'M-MART', 'B-NEA', 'FEES', 'BANK'] as $w) {
        printf("  %-7s %12s\n", $w, number_format(balance($pdo, $w), 2));
    }
}

$steps = [
    ['Top-up Ram from bank',              'topup',    'BANK',   'W-RAM',  20000, 'load from bank', 'k1'],
    ['Top-up Sita from bank',             'topup',    'BANK',   'W-SITA',  5000, 'load from bank', 'k2'],
    ['Ram pays CSIT Mart',                'purchase', 'W-RAM',  'M-MART',  4500, 'order ORD-1001', 'k3'],
    ['Same request again (double click)', 'purchase', 'W-RAM',  'M-MART',  4500, 'order ORD-1001', 'k3'],
    ['Ram sends Sita money (P2P, Rs. 10 fee)', 'p2p', 'W-RAM',  'W-SITA',  2000, 'momo party',     'k4', 10],
    ['Sita pays more than she has',       'purchase', 'W-SITA', 'M-MART', 50000, 'laptop',         'k5'],
];
echo "Wallet operations:\n";
foreach ($steps as $s) {
    printf("  %-42s %s\n", $s[0], transfer($pdo, $s[1], $s[2], $s[3], $s[4], $s[5], $s[6], $s[7] ?? 0));
}

// ---- EBPP: the biller PRESENTS the bill electronically, the customer pays it from the wallet ----
$pdo->exec("INSERT INTO bills VALUES ('NEA-2026-11-778', 'B-NEA', 'W-RAM', 1340.50, '2026-12-15', 'unpaid')");
echo "\nElectronic bill presentment:\n";
foreach ($pdo->query("SELECT * FROM bills WHERE customer_wallet = 'W-RAM' AND status = 'unpaid'") as $bill) {
    echo "  Bill {$bill['id']} from {$bill['biller']}: Rs. {$bill['amount']} due {$bill['due']}\n";
    $r = transfer($pdo, 'bill', 'W-RAM', $bill['biller'], (float) $bill['amount'], "bill {$bill['id']}", 'bill-' . $bill['id']);
    if (str_starts_with($r, 'OK')) {
        $pdo->prepare("UPDATE bills SET status = 'paid' WHERE id = ?")->execute([$bill['id']]);
    }
    echo "  Pay: $r\n";
}

echo "\nDaily limit check (Rs. 10,000 of spending per day for customers):\n";
echo "  Ram buys for Rs. 3,000 : ", transfer($pdo, 'purchase', 'W-RAM', 'M-MART', 3000, 'headphones', 'k6'), "\n";
echo "  Ram buys for Rs. 2,000 : ", transfer($pdo, 'purchase', 'W-RAM', 'M-MART', 2000, 'case', 'k7'), "\n";

show($pdo, "\nBalances (sum of ledger rows):");
$check = (float) $pdo->query('SELECT ROUND(SUM(amount), 2) FROM ledger')->fetchColumn();
echo "Sum of ALL ledger rows = $check (double entry: money is never created or lost)\n";

echo "\nRam's statement:\n";
$st = $pdo->prepare("SELECT created_at, txn_id, amount, memo FROM ledger WHERE wallet_id = 'W-RAM' ORDER BY id");
$st->execute();
$run = 0;
foreach ($st as $row) {
    $run += $row['amount'];
    printf("  %s %s %10.2f %10.2f  %s\n", $row['created_at'], $row['txn_id'], $row['amount'], $run, $row['memo']);
}
