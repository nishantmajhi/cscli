<?php
// Course: CSC329 Web Technology
// Unit 6: Working with PHP and MySQL - A small CRUD application (Create, Read, Update, Delete)
// A student records manager in one file: list with search, add form, edit form filled
// from the database, delete with confirmation (POST only), server-side validation,
// flash messages in the session and the Post/Redirect/Get pattern.
// Uses SQLite in the system temp folder (MySQL DSN in the comment).
// Run: from programs/: php -S localhost:8000, open http://localhost:8000/php/wt_db_crud_app.php

session_start();

// MySQL: $pdo = new PDO('mysql:host=localhost;dbname=csit;charset=utf8mb4', 'root', '', [...]);
$pdo = new PDO('sqlite:' . sys_get_temp_dir() . '/wt_crud.sqlite', null, null, [
    PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
    PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
]);
$pdo->exec("CREATE TABLE IF NOT EXISTS students (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    semester INTEGER NOT NULL,
    gpa DECIMAL(3,2) NOT NULL)");
if ((int) $pdo->query("SELECT COUNT(*) FROM students")->fetchColumn() === 0) {   // sample data on first run
    $ins = $pdo->prepare("INSERT INTO students (name, email, semester, gpa) VALUES (?, ?, ?, ?)");
    foreach ([['Anita Rai', 'anita@example.com', 5, 3.72], ['Bikash Thapa', 'bikash@example.com', 3, 3.10]] as $r) {
        $ins->execute($r);
    }
}

function e($s): string { return htmlspecialchars((string) $s, ENT_QUOTES, 'UTF-8'); }
function redirect(string $msg): never
{
    $_SESSION['flash'] = $msg;                  // shown once on the next page
    header('Location: ' . strtok($_SERVER['REQUEST_URI'], '?'));
    exit;
}
function validate(array $in): array
{
    $err = [];
    if (trim($in['name'] ?? '') === '') $err[] = 'Name is required';
    if (!filter_var($in['email'] ?? '', FILTER_VALIDATE_EMAIL)) $err[] = 'Valid email is required';
    if (filter_var($in['semester'] ?? '', FILTER_VALIDATE_INT, ['options' => ['min_range' => 1, 'max_range' => 8]]) === false) $err[] = 'Semester must be 1-8';
    $gpa = filter_var($in['gpa'] ?? '', FILTER_VALIDATE_FLOAT);
    if ($gpa === false || $gpa < 0 || $gpa > 4) $err[] = 'GPA must be between 0 and 4';
    return $err;
}

$errors = [];
$action = $_POST['action'] ?? '';
$form = ['id' => '', 'name' => '', 'email' => '', 'semester' => '', 'gpa' => ''];

// ---------- CREATE / UPDATE / DELETE (always POST: they change data) ----------
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $form = array_merge($form, array_map('trim', array_intersect_key($_POST, $form)));
    try {
        if ($action === 'create' || $action === 'update') {
            $errors = validate($form);
            if (!$errors) {
                $params = [$form['name'], $form['email'], (int) $form['semester'], (float) $form['gpa']];
                if ($action === 'create') {
                    $pdo->prepare("INSERT INTO students (name, email, semester, gpa) VALUES (?, ?, ?, ?)")->execute($params);
                    redirect("Added student #" . $pdo->lastInsertId());
                }
                $stmt = $pdo->prepare("UPDATE students SET name = ?, email = ?, semester = ?, gpa = ? WHERE id = ?");
                $stmt->execute([...$params, (int) $form['id']]);
                redirect($stmt->rowCount() ? "Updated student #{$form['id']}" : "No change saved");
            }
        } elseif ($action === 'delete') {
            $stmt = $pdo->prepare("DELETE FROM students WHERE id = ?");
            $stmt->execute([(int) ($_POST['id'] ?? 0)]);
            redirect($stmt->rowCount() ? "Deleted student #" . (int) $_POST['id'] : "Student not found");
        }
    } catch (PDOException $ex) {
        $errors[] = str_contains($ex->getMessage(), 'UNIQUE') || $ex->getCode() == 23000
            ? 'That email is already used by another student' : 'Database error';
    }
}

// ---------- READ one row for the edit form ----------
if (isset($_GET['edit']) && $_SERVER['REQUEST_METHOD'] === 'GET') {
    $stmt = $pdo->prepare("SELECT * FROM students WHERE id = ?");
    $stmt->execute([(int) $_GET['edit']]);
    $form = $stmt->fetch() ?: $form;
}
$editing = $form['id'] !== '';

// ---------- READ the list, with optional search ----------
$q = trim($_GET['q'] ?? '');
$stmt = $pdo->prepare("SELECT * FROM students WHERE name LIKE :q OR email LIKE :q2 ORDER BY id");
$stmt->execute([':q' => "%$q%", ':q2' => "%$q%"]);
$students = $stmt->fetchAll();
$flash = $_SESSION['flash'] ?? '';
unset($_SESSION['flash']);
?>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Student CRUD</title>
    <style>
        body { font-family: sans-serif; margin: 20px; max-width: 800px; }
        table { border-collapse: collapse; width: 100%; } th, td { border: 1px solid #bbb; padding: 5px; }
        th { background: #eee; } .flash { background: #dfd; padding: 6px; } .err { color: #b00; }
        form.inline { display: inline; } fieldset { margin-top: 15px; }
    </style>
</head>
<body>
<h1>Student Records</h1>
<?php if ($flash): ?><p class="flash"><?= e($flash) ?></p><?php endif; ?>

<form method="get">
    <input name="q" value="<?= e($q) ?>" placeholder="Search name or email"> <button>Search</button>
    <?php if ($q !== ''): ?><a href="?">Clear</a><?php endif; ?>
</form>

<table>
    <tr><th>ID</th><th>Name</th><th>Email</th><th>Sem</th><th>GPA</th><th>Actions</th></tr>
    <?php foreach ($students as $s): ?>
        <tr>
            <td><?= e($s['id']) ?></td><td><?= e($s['name']) ?></td><td><?= e($s['email']) ?></td>
            <td><?= e($s['semester']) ?></td><td><?= e(number_format((float) $s['gpa'], 2)) ?></td>
            <td>
                <a href="?edit=<?= e($s['id']) ?>">Edit</a>
                <form class="inline" method="post" onsubmit="return confirm('Delete <?= e($s['name']) ?>?')">
                    <input type="hidden" name="id" value="<?= e($s['id']) ?>">
                    <button name="action" value="delete">Delete</button>
                </form>
            </td>
        </tr>
    <?php endforeach; ?>
    <?php if (!$students): ?><tr><td colspan="6">No students found.</td></tr><?php endif; ?>
</table>

<fieldset>
    <legend><?= $editing ? 'Edit student #' . e($form['id']) : 'Add a student' ?></legend>
    <?php foreach ($errors as $er): ?><p class="err"><?= e($er) ?></p><?php endforeach; ?>
    <form method="post">
        <input type="hidden" name="id" value="<?= e($form['id']) ?>">
        <p>Name <input name="name" value="<?= e($form['name']) ?>" required>
           Email <input type="email" name="email" value="<?= e($form['email']) ?>" required></p>
        <p>Semester <input type="number" name="semester" min="1" max="8" value="<?= e($form['semester']) ?>" required>
           GPA <input type="number" name="gpa" step="0.01" min="0" max="4" value="<?= e($form['gpa']) ?>" required></p>
        <button name="action" value="<?= $editing ? 'update' : 'create' ?>"><?= $editing ? 'Save changes' : 'Add student' ?></button>
        <?php if ($editing): ?><a href="?">Cancel</a><?php endif; ?>
    </form>
</fieldset>
</body>
</html>
