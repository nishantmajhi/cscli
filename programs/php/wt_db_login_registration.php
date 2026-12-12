<?php
// Course: CSC329 Web Technology
// Unit 6: Working with PHP and MySQL - Registration and login with password_hash
// A complete user system in one page: registration with validation and a UNIQUE username,
// passwords stored with password_hash() and checked with password_verify(), login
// with session_regenerate_id(), a protected profile page, logout, and a CSRF token.
// Uses SQLite in the system temp folder (MySQL DSN in the comment).
// Run: from programs/: php -S localhost:8000, open http://localhost:8000/php/wt_db_login_registration.php

session_start();

// MySQL: $pdo = new PDO('mysql:host=localhost;dbname=csit;charset=utf8mb4', 'root', '', [...]);
//        with id INT AUTO_INCREMENT PRIMARY KEY and password_hash VARCHAR(255)
$pdo = new PDO('sqlite:' . sys_get_temp_dir() . '/wt_users.sqlite', null, null, [
    PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
    PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
]);
$pdo->exec("CREATE TABLE IF NOT EXISTS users (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    username VARCHAR(30) NOT NULL UNIQUE,
    email VARCHAR(100) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    created_at TEXT DEFAULT CURRENT_TIMESTAMP)");

function e(?string $s): string { return htmlspecialchars($s ?? '', ENT_QUOTES, 'UTF-8'); }

// CSRF token: a random value stored in the session and sent back by every form
$_SESSION['csrf'] ??= bin2hex(random_bytes(16));
function checkCsrf(): void
{
    if (!hash_equals($_SESSION['csrf'], $_POST['csrf'] ?? '')) {
        http_response_code(400);
        exit('Invalid form token. Reload the page and try again.');
    }
}

$page = $_GET['page'] ?? 'login';
$errors = [];
$notice = '';

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    checkCsrf();
    $action = $_POST['action'] ?? '';

    if ($action === 'register') {
        $page = 'register';
        $username = trim($_POST['username'] ?? '');
        $email = trim($_POST['email'] ?? '');
        $password = $_POST['password'] ?? '';
        if (!preg_match('/^\w{4,30}$/', $username)) $errors[] = 'Username: 4-30 letters, digits or _.';
        if (!filter_var($email, FILTER_VALIDATE_EMAIL)) $errors[] = 'Enter a valid email.';
        if (strlen($password) < 8) $errors[] = 'Password must be at least 8 characters.';
        if ($password !== ($_POST['confirm'] ?? '')) $errors[] = 'Passwords do not match.';
        if (!$errors) {
            $check = $pdo->prepare("SELECT COUNT(*) FROM users WHERE username = ? OR email = ?");
            $check->execute([$username, $email]);
            if ($check->fetchColumn() > 0) {
                $errors[] = 'That username or email is already registered.';
            } else {
                // password_hash() makes a salted bcrypt hash; NEVER store plain passwords (or md5!)
                $hash = password_hash($password, PASSWORD_DEFAULT);
                $pdo->prepare("INSERT INTO users (username, email, password_hash) VALUES (?, ?, ?)")
                    ->execute([$username, $email, $hash]);
                $notice = 'Registration successful. Please log in.';
                $page = 'login';
            }
        }
    } elseif ($action === 'login') {
        $stmt = $pdo->prepare("SELECT * FROM users WHERE username = ?");
        $stmt->execute([trim($_POST['username'] ?? '')]);
        $user = $stmt->fetch();
        // Same message for "no such user" and "wrong password": do not reveal which usernames exist
        if ($user && password_verify($_POST['password'] ?? '', $user['password_hash'])) {
            if (password_needs_rehash($user['password_hash'], PASSWORD_DEFAULT)) {
                $pdo->prepare("UPDATE users SET password_hash = ? WHERE id = ?")
                    ->execute([password_hash($_POST['password'], PASSWORD_DEFAULT), $user['id']]);
            }
            session_regenerate_id(true);
            $_SESSION['user_id'] = $user['id'];
            header('Location: ?page=profile');
            exit;
        }
        $errors[] = 'Invalid username or password.';
    } elseif ($action === 'logout') {
        $_SESSION = [];
        session_destroy();
        header('Location: ?page=login');
        exit;
    }
}

// Protected page: only for logged-in users
$current = null;
if (isset($_SESSION['user_id'])) {
    $stmt = $pdo->prepare("SELECT id, username, email, created_at, password_hash FROM users WHERE id = ?");
    $stmt->execute([$_SESSION['user_id']]);
    $current = $stmt->fetch() ?: null;
}
if ($page === 'profile' && !$current) {
    $page = 'login';
    $errors[] = 'Please log in to see your profile.';
}
$csrf = '<input type="hidden" name="csrf" value="' . e($_SESSION['csrf']) . '">';
?>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Login and Registration</title>
    <style>
        body { font-family: sans-serif; margin: 30px; }
        form p { margin: 6px 0; } label { display: inline-block; width: 130px; }
        .err { color: #b00; } .ok { color: #070; }
    </style>
</head>
<body>
<nav><a href="?page=login">Login</a> | <a href="?page=register">Register</a> | <a href="?page=profile">Profile</a></nav>
<?php foreach ($errors as $err): ?><p class="err"><?= e($err) ?></p><?php endforeach; ?>
<?php if ($notice): ?><p class="ok"><?= e($notice) ?></p><?php endif; ?>

<?php if ($page === 'register'): ?>
    <h1>Register</h1>
    <form method="post"><?= $csrf ?>
        <p><label>Username</label><input name="username" value="<?= e($_POST['username'] ?? '') ?>" required></p>
        <p><label>Email</label><input type="email" name="email" value="<?= e($_POST['email'] ?? '') ?>" required></p>
        <p><label>Password</label><input type="password" name="password" required></p>
        <p><label>Confirm password</label><input type="password" name="confirm" required></p>
        <button name="action" value="register">Create account</button>
    </form>
<?php elseif ($page === 'profile'): ?>
    <h1>Welcome, <?= e($current['username']) ?></h1>
    <p>Email: <?= e($current['email']) ?> | member since <?= e($current['created_at']) ?></p>
    <p>Your password is stored only as this hash: <code><?= e($current['password_hash']) ?></code></p>
    <form method="post"><?= $csrf ?><button name="action" value="logout">Log out</button></form>
<?php else: ?>
    <h1>Login</h1>
    <form method="post"><?= $csrf ?>
        <p><label>Username</label><input name="username" required></p>
        <p><label>Password</label><input type="password" name="password" required></p>
        <button name="action" value="login">Log in</button>
    </form>
<?php endif; ?>
</body>
</html>
