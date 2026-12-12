<?php
// Course: CSC329 Web Technology
// Unit 6: Working with PHP and MySQL - Selecting records
// query() vs prepare()/execute(), fetch() in a loop, fetchAll(), fetchColumn(), fetch
// modes (ASSOC, NUM, OBJ, CLASS, KEY_PAIR, GROUP), WHERE with parameters, LIKE search,
// ORDER BY/LIMIT, aggregates with GROUP BY, a JOIN, and printing the rows as an HTML table.
// Runs with SQLite in memory (MySQL DSN in the comment). Run: php wt_db_select.php

// MySQL: new PDO('mysql:host=localhost;dbname=csit;charset=utf8mb4', 'root', '', $opts)
$pdo = new PDO('sqlite::memory:', null, null, [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION]);
$pdo->exec("CREATE TABLE departments (id INTEGER PRIMARY KEY, name TEXT)");
$pdo->exec("CREATE TABLE students (id INTEGER PRIMARY KEY, name TEXT, semester INT, gpa REAL, dept_id INT)");
$pdo->exec("INSERT INTO departments VALUES (1, 'CSIT'), (2, 'BCA')");
$ins = $pdo->prepare("INSERT INTO students (name, semester, gpa, dept_id) VALUES (?, ?, ?, ?)");
foreach ([['Anita Rai', 5, 3.72, 1], ['Bikash Thapa', 3, 3.10, 1], ['Chandra Gurung', 5, 3.45, 2],
          ['Dipa Shrestha', 1, 3.90, 1], ['Eshan KC', 3, 2.85, 2], ['Gita Magar', 5, 3.61, 1]] as $r) {
    $ins->execute($r);
}

// ---- 1. query() + fetch() loop (no user input, so no need to prepare) ----
echo "1. All students (fetch in a while loop, FETCH_ASSOC):\n";
$stmt = $pdo->query("SELECT id, name, semester, gpa FROM students");
while ($row = $stmt->fetch(PDO::FETCH_ASSOC)) {
    echo "   #{$row['id']} {$row['name']} (sem {$row['semester']}, GPA {$row['gpa']})\n";
}

// ---- 2. Prepared SELECT with a WHERE parameter ----
$semester = 5;                                    // imagine this came from $_GET['semester']
$stmt = $pdo->prepare("SELECT name, gpa FROM students WHERE semester = :sem AND gpa >= :min ORDER BY gpa DESC");
$stmt->execute([':sem' => $semester, ':min' => 3.5]);
$rows = $stmt->fetchAll(PDO::FETCH_ASSOC);
echo "\n2. Semester $semester with GPA >= 3.5 (fetchAll): ", count($rows), " rows\n";
foreach ($rows as $r) {
    echo "   {$r['name']} {$r['gpa']}\n";
}

// ---- 3. LIKE search ----
$search = 'ra';
$stmt = $pdo->prepare("SELECT name FROM students WHERE name LIKE ?");
$stmt->execute(['%' . $search . '%']);
echo "\n3. Names containing '$search': ", implode(', ', $stmt->fetchAll(PDO::FETCH_COLUMN)), "\n";

// ---- 4. A single value ----
echo "\n4. fetchColumn: number of students = ", $pdo->query("SELECT COUNT(*) FROM students")->fetchColumn(), "\n";

// ---- 5. Other fetch modes ----
$first = $pdo->query("SELECT name, gpa FROM students ORDER BY gpa DESC LIMIT 1");
$num = $first->fetch(PDO::FETCH_NUM);
echo "\n5. FETCH_NUM top student: [0] = $num[0], [1] = $num[1]\n";
$obj = $pdo->query("SELECT name, gpa FROM students WHERE id = 2")->fetch(PDO::FETCH_OBJ);
echo "   FETCH_OBJ: \$obj->name = {$obj->name}\n";

class Student
{
    public $name;
    public $gpa;
    public function grade(): string { return $this->gpa >= 3.6 ? 'Distinction' : 'Pass'; }
}
$list = $pdo->query("SELECT name, gpa FROM students LIMIT 3")->fetchAll(PDO::FETCH_CLASS, 'Student');
echo "   FETCH_CLASS: ", implode(', ', array_map(fn($s) => "$s->name = " . $s->grade(), $list)), "\n";
$pairs = $pdo->query("SELECT id, name FROM students LIMIT 3")->fetchAll(PDO::FETCH_KEY_PAIR);
echo "   FETCH_KEY_PAIR: ", json_encode($pairs), "\n";
$groups = $pdo->query("SELECT semester, name FROM students ORDER BY semester")->fetchAll(PDO::FETCH_GROUP | PDO::FETCH_COLUMN);
echo "   FETCH_GROUP by semester: ", json_encode($groups), "\n";

// ---- 6. ORDER BY + LIMIT/OFFSET ----
echo "\n6. Top 3 by GPA: ";
echo implode(', ', $pdo->query("SELECT name FROM students ORDER BY gpa DESC LIMIT 3")->fetchAll(PDO::FETCH_COLUMN)), "\n";

// ---- 7. Aggregates and GROUP BY / HAVING ----
echo "\n7. Per semester:\n";
$sql = "SELECT semester, COUNT(*) AS n, ROUND(AVG(gpa), 2) AS avg_gpa, MAX(gpa) AS best
        FROM students GROUP BY semester HAVING COUNT(*) >= 1 ORDER BY semester";
foreach ($pdo->query($sql, PDO::FETCH_ASSOC) as $r) {
    echo "   semester {$r['semester']}: {$r['n']} students, average {$r['avg_gpa']}, best {$r['best']}\n";
}

// ---- 8. JOIN ----
echo "\n8. Students with department (INNER JOIN):\n";
$sql = "SELECT s.name, d.name AS dept FROM students s JOIN departments d ON s.dept_id = d.id ORDER BY d.name, s.name";
foreach ($pdo->query($sql, PDO::FETCH_ASSOC) as $r) {
    echo "   {$r['dept']}: {$r['name']}\n";
}

// ---- 9. Output as an HTML table (what a web page would echo) ----
echo "\n9. HTML table:\n";
$rows = $pdo->query("SELECT id, name, gpa FROM students ORDER BY name", PDO::FETCH_ASSOC)->fetchAll();
echo "<table border=\"1\">\n  <tr><th>ID</th><th>Name</th><th>GPA</th></tr>\n";
foreach ($rows as $r) {
    echo "  <tr><td>{$r['id']}</td><td>", htmlspecialchars($r['name']), "</td><td>{$r['gpa']}</td></tr>\n";
}
echo "</table>\n";
