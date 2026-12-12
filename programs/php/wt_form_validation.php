<?php
// Course: CSC329 Web Technology
// Unit 6: Server Side Scripting using PHP - Form validation and sanitising
// Server-side validation (never trust the browser): required fields, trim, filter_var for
// email/URL/integer ranges, regex for name/phone/password, sticky values after an error,
// per-field error messages, htmlspecialchars on output, and the Post/Redirect/Get pattern.
// Run: from programs/: php -S localhost:8000, open http://localhost:8000/php/wt_form_validation.php

session_start();

function e(?string $s): string
{
    return htmlspecialchars($s ?? '', ENT_QUOTES, 'UTF-8');
}

// Sanitise: remove surrounding spaces and invisible control characters
function clean(string $key): string
{
    $value = trim((string) ($_POST[$key] ?? ''));
    return preg_replace('/[\x00-\x1F\x7F]/u', '', $value);
}

$errors = [];
$data = ['name' => '', 'email' => '', 'phone' => '', 'age' => '', 'website' => '', 'password' => '', 'course' => ''];

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    foreach (array_keys($data) as $field) {
        $data[$field] = clean($field);
    }

    if ($data['name'] === '') {
        $errors['name'] = 'Name is required.';
    } elseif (!preg_match('/^[A-Za-z][A-Za-z .\'-]{1,49}$/', $data['name'])) {
        $errors['name'] = 'Name may contain only letters, spaces, dots, apostrophes and hyphens (2-50 chars).';
    }

    if (!filter_var($data['email'], FILTER_VALIDATE_EMAIL)) {
        $errors['email'] = 'Enter a valid email address.';
    }

    // Nepali mobile number: 98XXXXXXXX or 97XXXXXXXX (10 digits)
    if (!preg_match('/^9[78]\d{8}$/', $data['phone'])) {
        $errors['phone'] = 'Mobile number must be 10 digits starting with 98 or 97.';
    }

    $age = filter_var($data['age'], FILTER_VALIDATE_INT, ['options' => ['min_range' => 16, 'max_range' => 60]]);
    if ($age === false) {
        $errors['age'] = 'Age must be a whole number from 16 to 60.';
    }

    if ($data['website'] !== '' && !filter_var($data['website'], FILTER_VALIDATE_URL)) {
        $errors['website'] = 'Website must be a full URL such as https://example.com (or leave it empty).';
    }

    // At least 8 chars with a lower case letter, an upper case letter, a digit and a symbol
    if (!preg_match('/^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[^A-Za-z\d]).{8,}$/', $data['password'])) {
        $errors['password'] = 'Password needs 8+ characters with upper, lower, digit and symbol.';
    }

    // A select must be checked against the allowed list: the browser can send anything
    $allowed = ['BSc CSIT', 'BCA', 'BIT'];
    if (!in_array($data['course'], $allowed, true)) {
        $errors['course'] = 'Choose a course from the list.';
    }

    if (!$errors) {
        // Success: store what we need, then redirect (Post/Redirect/Get) so a page
        // reload does not submit the form again.
        $_SESSION['registered'] = ['name' => $data['name'], 'email' => $data['email'], 'course' => $data['course']];
        header('Location: ' . strtok($_SERVER['REQUEST_URI'], '?') . '?done=1', true, 303);
        exit;
    }
}

$done = isset($_GET['done']) ? ($_SESSION['registered'] ?? null) : null;
$err = fn(string $f): string => isset($errors[$f]) ? '<span class="err">' . e($errors[$f]) . '</span>' : '';
?>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Server-side Form Validation</title>
    <style>
        body { font-family: sans-serif; margin: 20px; }
        label { display: inline-block; width: 110px; }
        .err { color: #c00; font-size: 0.9em; margin-left: 6px; }
        .ok { background: #e6ffe6; padding: 10px; }
        p { margin: 8px 0; }
    </style>
</head>
<body>
<h1>Student Registration</h1>
<?php if ($done): ?>
    <div class="ok">Registered <?= e($done['name']) ?> (<?= e($done['email']) ?>) for <?= e($done['course']) ?>.</div>
<?php endif; ?>
<?php if ($errors): ?>
    <p class="err">Please correct <?= count($errors) ?> error(s) below.</p>
<?php endif; ?>

<!-- novalidate turns off the browser's HTML5 checks so the PHP checks can be seen -->
<form method="post" action="" novalidate>
    <p><label>Name</label><input name="name" value="<?= e($data['name']) ?>"><?= $err('name') ?></p>
    <p><label>Email</label><input name="email" value="<?= e($data['email']) ?>"><?= $err('email') ?></p>
    <p><label>Mobile</label><input name="phone" value="<?= e($data['phone']) ?>"><?= $err('phone') ?></p>
    <p><label>Age</label><input name="age" value="<?= e($data['age']) ?>" size="4"><?= $err('age') ?></p>
    <p><label>Website</label><input name="website" value="<?= e($data['website']) ?>"><?= $err('website') ?></p>
    <p><label>Password</label><input type="password" name="password"><?= $err('password') ?></p>
    <p><label>Course</label>
        <select name="course">
            <option value="">-- choose --</option>
            <?php foreach (['BSc CSIT', 'BCA', 'BIT'] as $c): ?>
                <option <?= $data['course'] === $c ? 'selected' : '' ?>><?= e($c) ?></option>
            <?php endforeach; ?>
        </select><?= $err('course') ?></p>
    <button type="submit">Register</button>
</form>
</body>
</html>
