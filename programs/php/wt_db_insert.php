<?php
// Course: CSC329 Web Technology
// Unit 6: Working with PHP and MySQL - Inserting records and inserting multiple data
// INSERT with prepared statements (named and positional placeholders, bindValue with
// types), lastInsertId(), inserting many rows in one transaction, a multi-row VALUES
// insert, and why string concatenation is dangerous (SQL injection).
// Runs with SQLite in memory (MySQL DSN in the comment). Run: php wt_db_insert.php

// MySQL: new PDO('mysql:host=localhost;dbname=csit;charset=utf8mb4', 'root', '', $opts)
$pdo = new PDO('sqlite::memory:', null, null, [
    PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
    PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
]);
$pdo->exec("CREATE TABLE students (
    id INTEGER PRIMARY KEY AUTOINCREMENT,      -- MySQL: INT AUTO_INCREMENT PRIMARY KEY
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE,
    semester INTEGER NOT NULL,
    gpa DECIMAL(3,2))");

// ---- 1. Named placeholders ----
$stmt = $pdo->prepare("INSERT INTO students (name, email, semester, gpa) VALUES (:name, :email, :sem, :gpa)");
$stmt->execute([':name' => 'Anita Rai', ':email' => 'anita@example.com', ':sem' => 5, ':gpa' => 3.72]);
echo "Inserted Anita, new id = ", $pdo->lastInsertId(), "\n";

// ---- 2. Positional placeholders ----
$stmt = $pdo->prepare("INSERT INTO students (name, email, semester, gpa) VALUES (?, ?, ?, ?)");
$stmt->execute(['Bikash Thapa', 'bikash@example.com', 3, 3.10]);
echo "Inserted Bikash, new id = ", $pdo->lastInsertId(), "\n";

// ---- 3. bindValue / bindParam with explicit types ----
$stmt = $pdo->prepare("INSERT INTO students (name, email, semester, gpa) VALUES (:n, :e, :s, :g)");
$stmt->bindValue(':n', 'Chandra Gurung', PDO::PARAM_STR);
$stmt->bindValue(':e', null, PDO::PARAM_NULL);           // no email
$stmt->bindValue(':s', 7, PDO::PARAM_INT);
$stmt->bindValue(':g', '3.45', PDO::PARAM_STR);
$stmt->execute();
echo "Inserted Chandra (email NULL), rowCount = ", $stmt->rowCount(), "\n";

// ---- 4. Inserting multiple rows: one prepared statement, many executes, ONE transaction ----
$newStudents = [
    ['Dipa Shrestha', 'dipa@example.com', 1, 3.90],
    ['Eshan KC', 'eshan@example.com', 1, 2.85],
    ['Firoj Ansari', 'firoj@example.com', 3, 3.33],
    ['Gita Magar', 'gita@example.com', 5, 3.61],
];
$stmt = $pdo->prepare("INSERT INTO students (name, email, semester, gpa) VALUES (?, ?, ?, ?)");
$pdo->beginTransaction();             // all rows are saved together, or none
foreach ($newStudents as $row) {
    $stmt->execute($row);
}
$pdo->commit();
echo "Inserted ", count($newStudents), " rows in one transaction\n";

// If one row fails, rollBack() undoes the rows inserted before it
$bad = [['Hari Bhatta', 'hari@example.com', 2, 3.0], ['Duplicate', 'anita@example.com', 2, 3.0]];
try {
    $pdo->beginTransaction();
    foreach ($bad as $row) {
        $stmt->execute($row);
    }
    $pdo->commit();
} catch (PDOException $e) {
    $pdo->rollBack();
    echo "Batch failed (duplicate email), rolled back: Hari was NOT saved either\n";
}

// ---- 5. One multi-row INSERT statement (MySQL and SQLite 3.7.11+) ----
$rows = [['Indra Lama', 'indra@example.com', 8, 3.2], ['Jamuna Oli', 'jamuna@example.com', 8, 3.8]];
$placeholders = implode(', ', array_fill(0, count($rows), '(?, ?, ?, ?)'));
$pdo->prepare("INSERT INTO students (name, email, semester, gpa) VALUES $placeholders")
    ->execute(array_merge(...$rows));
echo "Inserted 2 rows with a single multi-row INSERT\n";

// ---- 6. Never build SQL by concatenating user input ----
$userInput = "x', 'evil@example.com', 1, 0); DELETE FROM students; --";
$unsafe = "INSERT INTO students (name, email, semester, gpa) VALUES ('$userInput', NULL, 1, 0)";
echo "\nUnsafe SQL built by concatenation would be:\n  $unsafe\n";
$pdo->prepare("INSERT INTO students (name, semester) VALUES (?, 1)")->execute([$userInput]);
echo "With a prepared statement the same text is stored safely as a plain name.\n";

// ---- Show the table ----
echo "\nAll students:\n";
printf("  %-3s %-60s %-20s %-4s %s\n", "id", "name", "email", "sem", "gpa");
foreach ($pdo->query("SELECT * FROM students ORDER BY id") as $s) {
    printf("  %-3d %-60s %-20s %-4d %s\n", $s['id'], $s['name'], $s['email'] ?? 'NULL', $s['semester'], $s['gpa'] ?? '');
}
echo "Total rows: ", $pdo->query("SELECT COUNT(*) FROM students")->fetchColumn(), "\n";
