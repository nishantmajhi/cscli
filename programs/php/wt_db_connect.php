<?php
// Course: CSC329 Web Technology
// Unit 6: Working with PHP and MySQL - Connecting to a database with PDO
// Builds a PDO connection inside try/catch, sets the error mode to exceptions, the
// default fetch mode and real prepared statements, and shows what a failed connection looks like.
// Runs here with SQLite (pdo_sqlite). For MySQL/MariaDB (XAMPP) use the MySQL DSN shown below.
// Run: php wt_db_connect.php

// MySQL connection (needs the MySQL server running and a database called csit):
//   $dsn  = 'mysql:host=localhost;port=3306;dbname=csit;charset=utf8mb4';
//   $user = 'root';
//   $pass = '';                       // XAMPP's default root password is empty
$dsn  = 'sqlite::memory:';             // an in-memory SQLite database: nothing to install
$user = null;
$pass = null;

$options = [
    PDO::ATTR_ERRMODE            => PDO::ERRMODE_EXCEPTION,  // throw PDOException on every error
    PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,        // rows as ['column' => value]
    PDO::ATTR_EMULATE_PREPARES   => false,                   // use the database's real prepared statements
];

function connect(string $dsn, ?string $user, ?string $pass, array $options): ?PDO
{
    try {
        $pdo = new PDO($dsn, $user, $pass, $options);
        echo "Connected to $dsn\n";
        return $pdo;
    } catch (PDOException $e) {
        // Never show the real error (it can contain the password/host) to site visitors:
        // log it and show a generic message instead.
        error_log("DB connection failed: " . $e->getMessage());
        echo "Could not connect to $dsn: ", $e->getMessage(), "\n";
        return null;
    }
}

$pdo = connect($dsn, $user, $pass, $options);
echo "Driver: ", $pdo->getAttribute(PDO::ATTR_DRIVER_NAME), "\n";
echo "Server version: ", $pdo->getAttribute(PDO::ATTR_SERVER_VERSION), "\n";
echo "Available PDO drivers on this PHP: ", implode(', ', PDO::getAvailableDrivers()), "\n";

// A quick query proves the connection works
$row = $pdo->query("SELECT 'Hello from the database' AS greeting, 6 * 7 AS answer")->fetch();
echo "Test query: {$row['greeting']}, answer = {$row['answer']}\n";

// An SQL error now throws an exception because of ERRMODE_EXCEPTION
try {
    $pdo->query("SELECT * FROM table_that_does_not_exist");
} catch (PDOException $e) {
    echo "\nSQL error caught: SQLSTATE ", $e->getCode(), " - ", $e->getMessage(), "\n";
}

// A connection that fails (no such MySQL server / wrong password)
echo "\nTrying a MySQL server on a closed port:\n";
if (extension_loaded('pdo_mysql')) {
    connect('mysql:host=127.0.0.1;port=1;dbname=csit', 'root', 'wrong', $options + [PDO::ATTR_TIMEOUT => 2]);
} else {
    echo "pdo_mysql is not installed here.\n";
}

// Closing: PDO closes the connection when the object is destroyed
$pdo = null;
echo "\nConnection closed (set to null).\n";
