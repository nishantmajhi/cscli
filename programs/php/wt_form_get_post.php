<?php
// Course: CSC329 Web Technology
// Unit 6: Server Side Scripting using PHP - PHP forms, accessing form elements, GET vs POST
// One page with two forms: a GET search form (data in the URL) and a POST form whose
// text, radio, checkbox group (name="skills[]"), select multiple, textarea and two submit
// buttons are read from $_GET/$_POST. Every value is escaped before it is printed.
// Run: from programs/: php -S localhost:8000, open http://localhost:8000/php/wt_form_get_post.php

// Helper: escape output so user input can never inject HTML/JavaScript (XSS)
function e(string $s): string
{
    return htmlspecialchars($s, ENT_QUOTES, 'UTF-8');
}

$method = $_SERVER['REQUEST_METHOD'] ?? 'GET';
?>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>PHP Forms: GET and POST</title>
    <style>
        body { font-family: sans-serif; margin: 20px; }
        form { border: 1px solid #ccc; padding: 10px; margin-bottom: 15px; max-width: 520px; }
        .result { background: #eef7ee; padding: 8px; }
    </style>
</head>
<body>
<h1>Form handling</h1>

<!-- GET: values are appended to the URL (?q=...&type=...). Good for searches, bookmarkable. -->
<form method="get" action="">
    <h2>Search (GET)</h2>
    <input type="text" name="q" value="<?= e($_GET['q'] ?? '') ?>" placeholder="keyword">
    <select name="type">
        <option value="all">All</option>
        <option value="books" <?= ($_GET['type'] ?? '') === 'books' ? 'selected' : '' ?>>Books</option>
    </select>
    <button type="submit">Search</button>
</form>
<?php if (isset($_GET['q'])): ?>
    <p class="result">GET received: q = "<?= e($_GET['q']) ?>", type = <?= e($_GET['type'] ?? 'all') ?>.
       Look at the address bar.</p>
<?php endif; ?>

<!-- POST: values travel in the request body. Use it for data that changes something or is private. -->
<form method="post" action="">
    <h2>Application (POST)</h2>
    <p>Name: <input type="text" name="fullname" required></p>
    <p>Gender:
        <label><input type="radio" name="gender" value="Male"> Male</label>
        <label><input type="radio" name="gender" value="Female"> Female</label>
        <label><input type="radio" name="gender" value="Other"> Other</label></p>
    <p>Skills (checkbox group, name="skills[]" makes PHP build an array):
        <label><input type="checkbox" name="skills[]" value="HTML"> HTML</label>
        <label><input type="checkbox" name="skills[]" value="CSS"> CSS</label>
        <label><input type="checkbox" name="skills[]" value="PHP"> PHP</label></p>
    <p>Preferred cities (hold Ctrl):<br>
        <select name="cities[]" multiple size="3">
            <option>Kathmandu</option><option>Pokhara</option><option>Biratnagar</option>
        </select></p>
    <p>About you:<br><textarea name="about" rows="3" cols="40"></textarea></p>
    <input type="hidden" name="form_id" value="application">
    <!-- Two submit buttons: only the one that was clicked is sent -->
    <button type="submit" name="action" value="save">Save</button>
    <button type="submit" name="action" value="preview">Preview</button>
</form>

<?php if ($method === 'POST' && ($_POST['form_id'] ?? '') === 'application'): ?>
    <div class="result">
        <h3>POST received (button: <?= e($_POST['action'] ?? 'none') ?>)</h3>
        <p>Name: <?= e(trim($_POST['fullname'] ?? '')) ?></p>
        <p>Gender: <?= e($_POST['gender'] ?? 'not selected') ?></p>
        <p>Skills: <?= isset($_POST['skills']) ? e(implode(', ', (array) $_POST['skills'])) : 'none' ?></p>
        <p>Cities: <?= isset($_POST['cities']) ? e(implode(', ', (array) $_POST['cities'])) : 'none' ?></p>
        <p>About: <?= nl2br(e($_POST['about'] ?? '')) ?></p>
        <p>Raw $_POST (print_r):</p>
        <pre><?= e(print_r($_POST, true)) ?></pre>
    </div>
<?php endif; ?>
</body>
</html>
