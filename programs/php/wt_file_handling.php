<?php
// Course: CSC329 Web Technology
// Unit 6: Server Side Scripting using PHP - File handling
// fopen modes, fwrite/fgets/feof/fclose, file_put_contents/file_get_contents, file(),
// appending, CSV with fputcsv/fgetcsv, file locking, file info functions, directories,
// copy/rename/unlink. All files are made in a scratch folder in the system temp directory.
// Run: php wt_file_handling.php

$dir = sys_get_temp_dir() . DIRECTORY_SEPARATOR . 'wt_file_demo_' . getmypid();
mkdir($dir);
$txt = "$dir/notes.txt";
echo "Working in: $dir\n\n";

// ---- 1. fopen / fwrite / fclose ----
// Modes: r (read), w (write, truncate), a (append), x (create new only), r+ / w+ / a+ (read and write)
$fh = fopen($txt, 'w') or die("Cannot open $txt");
fwrite($fh, "Line 1: HTML\n");
fwrite($fh, "Line 2: CSS\n");
fclose($fh);

// ---- 2. Append ----
$fh = fopen($txt, 'a');
fwrite($fh, "Line 3: JavaScript\n");
fclose($fh);
file_put_contents($txt, "Line 4: PHP\n", FILE_APPEND | LOCK_EX);   // one-call append with a lock

// ---- 3. Read line by line ----
echo "Reading with fgets():\n";
$fh = fopen($txt, 'r');
$n = 0;
while (($line = fgets($fh)) !== false) {
    $n++;
    echo "  [$n] ", rtrim($line), "\n";
}
echo "  feof = ", var_export(feof($fh), true), "\n";
fclose($fh);

// ---- 4. Read everything at once ----
echo "\nfile_get_contents(): ", strlen(file_get_contents($txt)), " bytes\n";
$lines = file($txt, FILE_IGNORE_NEW_LINES);
echo "file() gives an array of ", count($lines), " lines; last = '", end($lines), "'\n";

// ---- 5. Reading characters and moving the file pointer ----
$fh = fopen($txt, 'r');
fseek($fh, 8);
echo "After fseek(8): fread 4 bytes = '", fread($fh, 4), "', ftell = ", ftell($fh), "\n";
echo "fgetc = ", json_encode(fgetc($fh)), " (one character: the newline)\n";
fclose($fh);

// ---- 6. CSV files ----
$csv = "$dir/students.csv";
$rows = [["roll", "name", "marks"], [1, "Anita", 82], [2, "Bikash, Jr.", 67], [3, "Chandra", 91]];
$fh = fopen($csv, 'w');
foreach ($rows as $r) {
    fputcsv($fh, $r);               // quotes fields that contain commas
}
fclose($fh);
echo "\nCSV file content:\n", file_get_contents($csv);
$fh = fopen($csv, 'r');
$header = fgetcsv($fh);
$total = 0;
$count = 0;
while (($r = fgetcsv($fh)) !== false) {
    $rec = array_combine($header, $r);
    $total += (int) $rec['marks'];
    $count++;
}
fclose($fh);
printf("Average marks from CSV: %.2f\n", $total / $count);

// ---- 7. Exclusive lock while updating a counter file ----
$counter = "$dir/counter.txt";
for ($i = 0; $i < 3; $i++) {
    $fh = fopen($counter, 'c+');    // c+: open for read/write, create if missing, do not truncate
    flock($fh, LOCK_EX);            // other processes wait here
    $value = (int) stream_get_contents($fh);
    ftruncate($fh, 0);
    rewind($fh);
    fwrite($fh, (string) ($value + 1));
    flock($fh, LOCK_UN);
    fclose($fh);
}
echo "\nCounter file after 3 locked increments: ", file_get_contents($counter), "\n";

// ---- 8. File information ----
echo "\nfile_exists: ", var_export(file_exists($txt), true),
    ", is_file: ", var_export(is_file($txt), true),
    ", is_dir: ", var_export(is_dir($dir), true), "\n";
echo "filesize: ", filesize($txt), " bytes, readable: ", var_export(is_readable($txt), true),
    ", modified: ", date("Y-m-d H:i:s", filemtime($txt)), "\n";
$info = pathinfo($csv);
echo "pathinfo: basename={$info['basename']} filename={$info['filename']} extension={$info['extension']}\n";

// ---- 9. Copy, rename, list, delete ----
copy($txt, "$dir/notes_backup.txt");
rename("$dir/notes_backup.txt", "$dir/notes_old.txt");
echo "\nDirectory listing (scandir): ", implode(", ", array_diff(scandir($dir), ['.', '..'])), "\n";
echo "glob('*.txt'): ", implode(", ", array_map('basename', glob("$dir/*.txt"))), "\n";

foreach (glob("$dir/*") as $f) {
    unlink($f);                     // delete each file
}
rmdir($dir);                        // a directory must be empty before rmdir
echo "Cleaned up; directory exists now: ", var_export(is_dir($dir), true), "\n";
