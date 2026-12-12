<?php
// Course: CSC329 Web Technology
// Unit 6: Server Side Scripting using PHP - Sessions
// session_start(), storing and reading $_SESSION values, a simple login/logout that
// protects a page, session_regenerate_id() after login, a page-view counter,
// and destroying a session completely (data + cookie).
// Run: from programs/: php -S localhost:8000, open http://localhost:8000/php/wt_sessions.php
// Demo login: user "student", password "csit123" (hard-coded for the demo only).

session_start();                       // must be called before any output

const DEMO_USER = 'student';
const DEMO_PASS = 'csit123';

$action = $_POST['action'] ?? $_GET['action'] ?? '';
$error = '';

if ($action === 'login') {
    $user = trim($_POST['user'] ?? '');
    $pass = $_POST['pass'] ?? '';
    // A real site would look the user up in a database and use password_verify()
    // (see wt_db_login_registration.php). Here the password is hashed at runtime.
    if ($user === DEMO_USER && password_verify($pass, password_hash(DEMO_PASS, PASSWORD_DEFAULT))) {
        session_regenerate_id(true);   // new session id after login: prevents session fixation
        $_SESSION['user'] = $user;
        $_SESSION['login_time'] = time();
        $_SESSION['cart'] = [];
    } else {
        $error = 'Invalid username or password.';
    }
} elseif ($action === 'add' && isset($_SESSION['user'])) {
    $_SESSION['cart'][] = 'Item ' . (count($_SESSION['cart']) + 1);
} elseif ($action === 'logout') {
    $_SESSION = [];                                    // 1. clear the data
    if (ini_get('session.use_cookies')) {              // 2. delete the session cookie
        $p = session_get_cookie_params();
        setcookie(session_name(), '', time() - 42000, $p['path'], $p['domain'], $p['secure'], $p['httponly']);
    }
    session_destroy();                                 // 3. destroy the server-side file
    session_start();                                   // start a fresh, empty session for this page
}

$_SESSION['views'] = ($_SESSION['views'] ?? 0) + 1;
$loggedIn = isset($_SESSION['user']);
?>
<!DOCTYPE html>
<html lang="en">
<head><meta charset="UTF-8"><title>PHP Sessions</title></head>
<body>
<h1>Sessions</h1>
<p>Session name/id: <?= session_name() ?> = <code><?= htmlspecialchars(session_id()) ?></code>
   (stored in a cookie; the data itself stays on the server in <?= htmlspecialchars(session_save_path() ?: sys_get_temp_dir()) ?>)</p>
<p>Page views in this session: <?= $_SESSION['views'] ?></p>

<?php if ($loggedIn): ?>
    <h2>Members area</h2>
    <p>Welcome, <strong><?= htmlspecialchars($_SESSION['user']) ?></strong>.
       Logged in <?= time() - $_SESSION['login_time'] ?> seconds ago.</p>
    <p>Cart kept in the session: <?= $_SESSION['cart'] ? htmlspecialchars(implode(', ', $_SESSION['cart'])) : 'empty' ?></p>
    <form method="post"><button name="action" value="add">Add an item to the cart</button>
        <button name="action" value="logout">Log out</button></form>
<?php else: ?>
    <h2>Log in</h2>
    <?php if ($error): ?><p style="color:red"><?= $error ?></p><?php endif; ?>
    <form method="post">
        <input name="user" placeholder="student">
        <input type="password" name="pass" placeholder="csit123">
        <button name="action" value="login">Log in</button>
    </form>
<?php endif; ?>

<h2>$_SESSION</h2>
<pre><?= htmlspecialchars(print_r($_SESSION, true)) ?></pre>
</body>
</html>
