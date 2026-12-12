<?php
// Course: CSC329 Web Technology
// Unit 6: Working with PHP and MySQL - Creating a database and tables
// CREATE DATABASE (MySQL), CREATE TABLE with primary key, auto increment, NOT NULL,
// UNIQUE, DEFAULT, CHECK and FOREIGN KEY constraints, ALTER TABLE, listing the
// tables and columns, and DROP TABLE, all run with PDO::exec().
// Runs with SQLite in memory; the MySQL version of each statement is in the comments.
// Run: php wt_db_create_table.php

$pdo = new PDO('sqlite::memory:', null, null, [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION]);
// MySQL: $pdo = new PDO('mysql:host=localhost;charset=utf8mb4', 'root', '', [...]);
//        $pdo->exec("CREATE DATABASE IF NOT EXISTS csit CHARACTER SET utf8mb4");
//        $pdo->exec("USE csit");
$pdo->exec("PRAGMA foreign_keys = ON");     // SQLite only: enforce foreign keys

// MySQL: id INT AUTO_INCREMENT PRIMARY KEY, ... ) ENGINE=InnoDB
$pdo->exec("
    CREATE TABLE IF NOT EXISTS departments (
        id   INTEGER PRIMARY KEY AUTOINCREMENT,
        name VARCHAR(50) NOT NULL UNIQUE
    )");
echo "Table 'departments' created\n";

$pdo->exec("
    CREATE TABLE IF NOT EXISTS students (
        id         INTEGER PRIMARY KEY AUTOINCREMENT,
        roll_no    VARCHAR(10)  NOT NULL UNIQUE,
        name       VARCHAR(100) NOT NULL,
        email      VARCHAR(100) UNIQUE,
        semester   INTEGER NOT NULL DEFAULT 1 CHECK (semester BETWEEN 1 AND 8),
        gpa        DECIMAL(3,2),
        dept_id    INTEGER,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (dept_id) REFERENCES departments(id) ON DELETE SET NULL
    )");
echo "Table 'students' created\n";

// ALTER TABLE: add a column (MySQL: ALTER TABLE students ADD phone VARCHAR(15) AFTER email)
$pdo->exec("ALTER TABLE students ADD COLUMN phone VARCHAR(15)");
echo "Column 'phone' added with ALTER TABLE\n";

// An index speeds up searches on a column
$pdo->exec("CREATE INDEX idx_students_name ON students(name)");
echo "Index on students(name) created\n";

// List tables. MySQL: SHOW TABLES;
echo "\nTables: ";
$tables = $pdo->query("SELECT name FROM sqlite_master WHERE type = 'table' AND name NOT LIKE 'sqlite_%'")
              ->fetchAll(PDO::FETCH_COLUMN);
echo implode(", ", $tables), "\n";

// Describe a table. MySQL: DESCRIBE students;  (or SHOW COLUMNS FROM students)
echo "\nStructure of 'students':\n";
printf("  %-12s %-14s %-8s %-10s %s\n", "Column", "Type", "NotNull", "Default", "PK");
foreach ($pdo->query("PRAGMA table_info(students)") as $col) {
    printf("  %-12s %-14s %-8s %-10s %s\n", $col['name'], $col['type'], $col['notnull'] ? 'yes' : 'no',
        $col['dflt_value'] ?? '', $col['pk'] ? 'yes' : '');
}

// Constraints are enforced by the database
echo "\nTesting constraints:\n";
$pdo->exec("INSERT INTO departments (name) VALUES ('Computer Science')");
$tests = [
    "valid row"          => "INSERT INTO students (roll_no, name, semester, dept_id) VALUES ('CS01', 'Anita', 5, 1)",
    "duplicate roll_no"  => "INSERT INTO students (roll_no, name) VALUES ('CS01', 'Bikash')",
    "missing name"       => "INSERT INTO students (roll_no) VALUES ('CS02')",
    "semester 9 (CHECK)" => "INSERT INTO students (roll_no, name, semester) VALUES ('CS03', 'Chandra', 9)",
    "unknown dept (FK)"  => "INSERT INTO students (roll_no, name, dept_id) VALUES ('CS04', 'Dipa', 99)",
];
foreach ($tests as $label => $sql) {
    try {
        $pdo->exec($sql);
        echo "  $label: inserted\n";
    } catch (PDOException $e) {
        echo "  $label: rejected (", $e->errorInfo[2] ?? $e->getMessage(), ")\n";
    }
}

// DROP TABLE removes the table and all its data
$pdo->exec("CREATE TABLE temp_table (x INTEGER)");
$pdo->exec("DROP TABLE IF EXISTS temp_table");
echo "\ntemp_table created and dropped. Tables now: ",
    implode(", ", $pdo->query("SELECT name FROM sqlite_master WHERE type='table' AND name NOT LIKE 'sqlite_%'")->fetchAll(PDO::FETCH_COLUMN)), "\n";
