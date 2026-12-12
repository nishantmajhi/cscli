<?php
// Course: CSC329 Web Technology
// Unit 6: Server Side Scripting using PHP - File upload with $_FILES
// A form with enctype="multipart/form-data"; the script checks the upload error code,
// size, extension and real MIME type, makes a safe unique file name and moves the file
// with move_uploaded_file() into an uploads folder in the system temp directory.
// Run: from programs/: php -S localhost:8000, open http://localhost:8000/php/wt_file_upload.php

const MAX_BYTES = 2 * 1024 * 1024;            // 2 MiB (php.ini upload_max_filesize must allow it)
const ALLOWED = [                             // extension => MIME types we accept
    'jpg' => ['image/jpeg'], 'jpeg' => ['image/jpeg'], 'png' => ['image/png'],
    'pdf' => ['application/pdf'], 'txt' => ['text/plain'],
];
$uploadDir = sys_get_temp_dir() . DIRECTORY_SEPARATOR . 'wt_uploads';
if (!is_dir($uploadDir)) {
    mkdir($uploadDir, 0755, true);
}

function e(string $s): string { return htmlspecialchars($s, ENT_QUOTES, 'UTF-8'); }

$message = '';
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $f = $_FILES['document'] ?? null;
    // $_FILES['document'] has: name, type (sent by the browser, untrusted), tmp_name, error, size
    if ($f === null || $f['error'] === UPLOAD_ERR_NO_FILE) {
        $message = 'Please choose a file.';
    } elseif ($f['error'] !== UPLOAD_ERR_OK) {
        $codes = [UPLOAD_ERR_INI_SIZE => 'larger than upload_max_filesize', UPLOAD_ERR_FORM_SIZE => 'larger than MAX_FILE_SIZE',
                  UPLOAD_ERR_PARTIAL => 'only partially uploaded', UPLOAD_ERR_NO_TMP_DIR => 'no temp folder',
                  UPLOAD_ERR_CANT_WRITE => 'cannot write to disk', UPLOAD_ERR_EXTENSION => 'stopped by an extension'];
        $message = 'Upload failed: ' . ($codes[$f['error']] ?? 'error ' . $f['error']);
    } elseif ($f['size'] > MAX_BYTES) {
        $message = 'File too large (max 2 MiB).';
    } else {
        $ext = strtolower(pathinfo($f['name'], PATHINFO_EXTENSION));
        // Check the real content type, not the one the browser claims
        $mime = function_exists('finfo_open')
            ? finfo_file(finfo_open(FILEINFO_MIME_TYPE), $f['tmp_name'])
            : (string) $f['type'];
        if (!isset(ALLOWED[$ext]) || !in_array($mime, ALLOWED[$ext], true)) {
            $message = "Type not allowed (.$ext, $mime). Allowed: " . implode(', ', array_keys(ALLOWED));
        } else {
            // Never use the client's file name directly: make a safe, unique one
            $base = preg_replace('/[^A-Za-z0-9_-]/', '_', pathinfo($f['name'], PATHINFO_FILENAME));
            $target = $uploadDir . DIRECTORY_SEPARATOR . date('Ymd_His') . '_' . bin2hex(random_bytes(4)) . '_' . $base . '.' . $ext;
            if (move_uploaded_file($f['tmp_name'], $target)) {
                $message = 'Uploaded ' . $f['name'] . ' (' . number_format($f['size']) . " bytes, $mime) as " . basename($target);
            } else {
                $message = 'move_uploaded_file() failed.';
            }
        }
    }
}
$files = array_diff(scandir($uploadDir), ['.', '..']);
?>
<!DOCTYPE html>
<html lang="en">
<head><meta charset="UTF-8"><title>File Upload</title></head>
<body>
<h1>Upload a file</h1>
<!-- enctype="multipart/form-data" is REQUIRED for file uploads, with method="post" -->
<form method="post" enctype="multipart/form-data" action="">
    <input type="hidden" name="MAX_FILE_SIZE" value="<?= MAX_BYTES ?>">
    <input type="file" name="document" accept=".jpg,.jpeg,.png,.pdf,.txt">
    <button type="submit">Upload</button>
</form>
<?php if ($message): ?><p><strong><?= e($message) ?></strong></p><?php endif; ?>
<h2>Files in <?= e($uploadDir) ?></h2>
<ul>
<?php foreach ($files as $name): ?>
    <li><?= e($name) ?> (<?= number_format(filesize($uploadDir . DIRECTORY_SEPARATOR . $name)) ?> bytes)</li>
<?php endforeach; ?>
</ul>
</body>
</html>
