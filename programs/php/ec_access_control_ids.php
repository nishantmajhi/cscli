<?php
// Course: CSC381 E-Commerce
// Unit 5: Security in E-Commerce - Access controls and intrusion detection systems
// Part 1: role-based access control (RBAC) for a shop back office, with role inheritance
// and a check on every action. Part 2: a small intrusion detection system that scans a web
// server log with signature rules (SQL injection, XSS, path traversal, scanners) and
// anomaly rules (too many requests or failed logins from one IP).
// Run: php ec_access_control_ids.php

// ================= Part 1: RBAC =================
$roles = [
    'customer' => ['inherits' => [],              'perms' => ['product.view', 'order.create', 'order.view_own']],
    'support'  => ['inherits' => ['customer'],    'perms' => ['order.view_all', 'order.refund']],
    'manager'  => ['inherits' => ['support'],     'perms' => ['product.edit', 'product.price', 'report.sales']],
    'admin'    => ['inherits' => ['manager'],     'perms' => ['user.manage', 'settings.edit']],
];
$users = ['ram' => ['customer'], 'sita' => ['support'], 'hari' => ['manager'], 'gita' => ['admin'], 'kiran' => ['customer', 'support']];

/** All permissions of a role, including inherited ones (depth-first). */
function permissionsOf(array $roles, string $role, array &$seen = []): array
{
    if (isset($seen[$role])) return [];
    $seen[$role] = true;
    $perms = $roles[$role]['perms'];
    foreach ($roles[$role]['inherits'] as $parent) {
        $perms = array_merge($perms, permissionsOf($roles, $parent, $seen));
    }
    return array_unique($perms);
}

function can(array $roles, array $users, string $user, string $perm): bool
{
    foreach ($users[$user] ?? [] as $role) {           // default deny: unknown user has no roles
        if (in_array($perm, permissionsOf($roles, $role), true)) return true;
    }
    return false;
}

echo "Effective permissions:\n";
foreach (array_keys($roles) as $r) {
    printf("  %-8s %s\n", $r, implode(', ', permissionsOf($roles, $r)));
}

$checks = ['product.view', 'order.refund', 'product.price', 'user.manage'];
echo "\nAccess matrix (Y = allowed):\n", str_pad('', 8);
foreach ($checks as $c) printf("%15s", $c);
echo "\n";
foreach (array_merge(array_keys($users), ['mallory']) as $u) {
    printf("%-8s", $u);
    foreach ($checks as $c) printf("%15s", can($roles, $users, $u, $c) ? 'Y' : '-');
    echo "\n";
}

// Guarding an action, plus the "own data only" rule (object-level access control)
$orders = [101 => 'ram', 102 => 'kiran'];
function viewOrder(array $roles, array $users, array $orders, string $user, int $id): string
{
    if (can($roles, $users, $user, 'order.view_all')) return "$user views order $id (staff)";
    if (can($roles, $users, $user, 'order.view_own') && ($orders[$id] ?? null) === $user) return "$user views own order $id";
    return "403 Forbidden: $user may not view order $id";
}
echo "\n", viewOrder($roles, $users, $orders, 'ram', 101), "\n";
echo viewOrder($roles, $users, $orders, 'ram', 102), "   <- changing the id in the URL is blocked\n";
echo viewOrder($roles, $users, $orders, 'sita', 102), "\n";

// ================= Part 2: Intrusion detection =================
$log = <<<'LOG'
198.51.100.7 - - [08/Dec/2026:10:00:01 +0545] "GET /product.php?id=5 HTTP/1.1" 200 5120
198.51.100.7 - - [08/Dec/2026:10:00:09 +0545] "GET /cart.php HTTP/1.1" 200 2048
203.0.113.9 - - [08/Dec/2026:10:01:00 +0545] "GET /product.php?id=5%27%20OR%201=1-- HTTP/1.1" 500 312
203.0.113.9 - - [08/Dec/2026:10:01:02 +0545] "GET /search.php?q=%3Cscript%3Ealert(1)%3C/script%3E HTTP/1.1" 200 900
203.0.113.9 - - [08/Dec/2026:10:01:05 +0545] "GET /download.php?file=../../../../etc/passwd HTTP/1.1" 403 120
192.0.2.44 - - [08/Dec/2026:10:02:00 +0545] "POST /login.php HTTP/1.1" 401 300
192.0.2.44 - - [08/Dec/2026:10:02:01 +0545] "POST /login.php HTTP/1.1" 401 300
192.0.2.44 - - [08/Dec/2026:10:02:02 +0545] "POST /login.php HTTP/1.1" 401 300
192.0.2.44 - - [08/Dec/2026:10:02:03 +0545] "POST /login.php HTTP/1.1" 401 300
192.0.2.44 - - [08/Dec/2026:10:02:04 +0545] "POST /login.php HTTP/1.1" 401 300
192.0.2.44 - - [08/Dec/2026:10:02:05 +0545] "POST /login.php HTTP/1.1" 200 300
198.51.100.200 - - [08/Dec/2026:10:03:00 +0545] "GET /wp-admin/ HTTP/1.1" 404 150
198.51.100.200 - - [08/Dec/2026:10:03:00 +0545] "GET /.env HTTP/1.1" 404 150
198.51.100.200 - - [08/Dec/2026:10:03:01 +0545] "GET /phpmyadmin/ HTTP/1.1" 404 150
LOG;

// Signature-based detection: known attack patterns (checked on the URL-decoded request)
$signatures = [
    'SQL injection'  => "/('|%27)\s*(or|and)\s+\d+=\d+|union\s+select|--\s*$/i",
    'XSS'            => '/<script|javascript:|onerror\s*=/i',
    'Path traversal' => '~\.\./|/etc/passwd~',
    'Scanner probe'  => '~/(wp-admin|phpmyadmin|\.env|\.git)~i',
];
$alerts = [];
$failed = [];
$perIp = [];
foreach (explode("\n", trim($log)) as $line) {
    if (!preg_match('/^(\S+) .*?\[(.+?)\] "(\S+) (\S+) [^"]*" (\d{3})/', $line, $m)) continue;
    [, $ip, $time, $method, $url, $status] = $m;
    $decoded = urldecode($url);
    $perIp[$ip] = ($perIp[$ip] ?? 0) + 1;
    foreach ($signatures as $name => $re) {
        if (preg_match($re, $decoded)) {
            $alerts[] = sprintf('%-14s %-15s %s', $name, $ip, $decoded);
        }
    }
    if ($status === '401' && str_contains($url, 'login')) {
        $failed[$ip] = ($failed[$ip] ?? 0) + 1;
    }
    if ($status === '200' && str_contains($url, 'login') && ($failed[$ip] ?? 0) >= 5) {
        $alerts[] = sprintf('%-14s %-15s %s', 'Brute force OK', $ip, "successful login after {$failed[$ip]} failures - account may be compromised");
    }
}
// Anomaly-based detection: behaviour far from normal
foreach ($failed as $ip => $n) {
    if ($n >= 5) $alerts[] = sprintf('%-14s %-15s %s', 'Brute force', $ip, "$n failed logins");
}
foreach ($perIp as $ip => $n) {
    if ($n >= 6) $alerts[] = sprintf('%-14s %-15s %s', 'Rate anomaly', $ip, "$n requests in the log window");
}

echo "\nIDS alerts:\n";
foreach ($alerts as $a) echo "  $a\n";
echo "\nResponse: block the IPs at the firewall/WAF, lock or re-verify the attacked account, keep the logs as evidence.\n";
