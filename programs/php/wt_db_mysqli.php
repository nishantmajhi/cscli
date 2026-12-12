<?php
// Course: CSC329 Web Technology
// Unit 6: Working with PHP and MySQL - the mysqli extension (procedural and object style)
// The other wt_db_*.php programs use PDO; many textbooks use mysqli. This shows connect,
// create table, insert (prepared, bind_param), select (get_result / fetch_assoc),
// update, delete and close in both styles. Needs a running MySQL/MariaDB server (XAMPP):
// edit the four settings below. Run: php wt_db_mysqli.php

const DB_HOST = 'localhost';
const DB_USER = 'root';
const DB_PASS = '';                // XAMPP default
const DB_NAME = 'csit_lab';

mysqli_report(MYSQLI_REPORT_ERROR | MYSQLI_REPORT_STRICT);   // throw mysqli_sql_exception on errors

try {
    // ================= Procedural style =================
    $conn = mysqli_connect(DB_HOST, DB_USER, DB_PASS);
    echo "Connected (procedural) to MySQL ", mysqli_get_server_info($conn), "\n";
    mysqli_query($conn, "CREATE DATABASE IF NOT EXISTS " . DB_NAME);
    mysqli_select_db($conn, DB_NAME);
    mysqli_set_charset($conn, 'utf8mb4');
    mysqli_query($conn, "CREATE TABLE IF NOT EXISTS books (
        id INT AUTO_INCREMENT PRIMARY KEY,
        title VARCHAR(100) NOT NULL,
        price DECIMAL(8,2) NOT NULL)");

    // Prepared INSERT: "sd" = one string, one double (i = integer, b = blob)
    $stmt = mysqli_prepare($conn, "INSERT INTO books (title, price) VALUES (?, ?)");
    foreach ([['Web Technology', 650.0], ['Learning PHP', 1200.5], ['MySQL Basics', 480.0]] as [$title, $price]) {
        mysqli_stmt_bind_param($stmt, "sd", $title, $price);
        mysqli_stmt_execute($stmt);
    }
    echo "Inserted 3 books, last id = ", mysqli_insert_id($conn), "\n";
    mysqli_stmt_close($stmt);

    $result = mysqli_query($conn, "SELECT id, title, price FROM books ORDER BY id");
    echo "Rows: ", mysqli_num_rows($result), "\n";
    while ($row = mysqli_fetch_assoc($result)) {
        echo "  {$row['id']}. {$row['title']} - Rs. {$row['price']}\n";
    }
    mysqli_free_result($result);
    mysqli_close($conn);

    // ================= Object-oriented style =================
    $db = new mysqli(DB_HOST, DB_USER, DB_PASS, DB_NAME);
    $db->set_charset('utf8mb4');
    echo "\nConnected (object style)\n";

    $max = 1000.0;
    $stmt = $db->prepare("SELECT title, price FROM books WHERE price < ? ORDER BY price");
    $stmt->bind_param("d", $max);
    $stmt->execute();
    $res = $stmt->get_result();                 // needs the mysqlnd driver (standard in XAMPP)
    foreach ($res->fetch_all(MYSQLI_ASSOC) as $b) {
        echo "  under Rs. $max: {$b['title']} ({$b['price']})\n";
    }

    $stmt = $db->prepare("UPDATE books SET price = price * 0.9 WHERE title = ?");
    $title = 'Learning PHP';
    $stmt->bind_param("s", $title);
    $stmt->execute();
    echo "UPDATE: ", $stmt->affected_rows, " row(s) discounted\n";

    $stmt = $db->prepare("DELETE FROM books WHERE price < ?");
    $limit = 500.0;
    $stmt->bind_param("d", $limit);
    $stmt->execute();
    echo "DELETE: ", $stmt->affected_rows, " row(s) removed\n";

    $db->query("DROP TABLE books");             // clean up the demo table
    $db->close();
    echo "Demo table dropped, connection closed.\n";
} catch (mysqli_sql_exception $e) {
    echo "MySQL error: ", $e->getMessage(), "\n";
    echo "Start MySQL (e.g. from the XAMPP control panel) and check DB_HOST/DB_USER/DB_PASS.\n";
}
