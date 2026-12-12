<?php
// Course: CSC329 Web Technology
// Unit 6: Server Side Scripting using PHP - Date and time functions
// time(), date() format characters, mktime(), strtotime(), checkdate(), time zones,
// the DateTime/DateTimeImmutable classes, DateInterval, diff() (age calculation),
// DatePeriod (calendar of a month) and measuring execution time.
// Run: php wt_date_time.php

date_default_timezone_set('Asia/Kathmandu');      // UTC+05:45
$start = microtime(true);

$now = time();                                     // Unix timestamp: seconds since 1970-01-01 UTC
echo "time() = $now\n";
echo "Time zone: ", date_default_timezone_get(), " (offset ", date('P'), ")\n\n";

echo "date() formats:\n";
$formats = [
    'Y-m-d H:i:s' => 'ISO style date and 24-hour time',
    'd/m/Y'       => 'day/month/year',
    'D, d M Y'    => 'short day and month names',
    'l jS F Y'    => 'full names with ordinal suffix',
    'h:i A'       => '12-hour time with AM/PM',
    'N z W t L'   => 'weekday 1-7, day of year, ISO week, days in month, leap year',
];
foreach ($formats as $f => $meaning) {
    printf("  %-12s => %-32s (%s)\n", $f, date($f, $now), $meaning);
}
echo "  DATE_RFC2822 => ", date(DATE_RFC2822, $now), "\n";

echo "\nmktime and checkdate:\n";
$exam = mktime(10, 30, 0, 12, 25, 2025);           // hour, minute, second, month, day, year
echo "  mktime(10,30,0,12,25,2025) -> ", date('l, d F Y h:i A', $exam), "\n";
echo "  checkdate(2, 29, 2024) = ", var_export(checkdate(2, 29, 2024), true),
    ", checkdate(2, 29, 2025) = ", var_export(checkdate(2, 29, 2025), true), "\n";

echo "\nstrtotime understands English:\n";
foreach (['tomorrow', '+1 week', 'next monday', 'last day of next month', '2025-01-01 +45 days'] as $s) {
    printf("  %-24s => %s\n", $s, date('Y-m-d D', strtotime($s, $exam)));
}

echo "\nDateTime objects:\n";
$d = new DateTime('2025-01-31 09:00');
echo "  start          : ", $d->format('Y-m-d H:i'), "\n";
$d->modify('+1 month');
echo "  modify +1 month: ", $d->format('Y-m-d'), "  (Jan 31 + 1 month overflows into March!)\n";
$im = new DateTimeImmutable('2025-06-15');
$later = $im->add(new DateInterval('P1Y2M10DT2H'));     // period: 1 year 2 months 10 days, time 2 hours
echo "  immutable add P1Y2M10DT2H: ", $im->format('Y-m-d H:i'), " -> ", $later->format('Y-m-d H:i'), "\n";
echo "  sub 30 days: ", $im->sub(new DateInterval('P30D'))->format('Y-m-d'), "\n";

echo "\nAge and difference with diff():\n";
$dob = new DateTime('2003-08-20');
$today = new DateTime('2025-12-08');
$age = $dob->diff($today);
echo "  Born 2003-08-20, on 2025-12-08 age is {$age->y} years {$age->m} months {$age->d} days\n";
echo "  Total days: ", $age->days, "\n";
$deadline = new DateTime('2025-12-31 23:59');
$left = $today->diff($deadline);
echo "  Until deadline: ", $left->format('%a days, %h hours, %i minutes'), "\n";

echo "\nTime zones:\n";
$utc = new DateTime('2025-12-08 12:00', new DateTimeZone('UTC'));
foreach (['Asia/Kathmandu', 'Asia/Kolkata', 'Europe/London', 'America/New_York'] as $tz) {
    $copy = clone $utc;
    printf("  %-18s %s\n", $tz, $copy->setTimezone(new DateTimeZone($tz))->format('Y-m-d H:i T'));
}

echo "\nCalendar for December 2025 (DatePeriod):\n";
$first = new DateTime('2025-12-01');
$period = new DatePeriod($first, new DateInterval('P1D'), (clone $first)->modify('first day of next month'));
echo "  Su Mo Tu We Th Fr Sa\n  ", str_repeat('   ', (int) $first->format('w'));
foreach ($period as $day) {
    echo sprintf('%2d ', $day->format('j'));
    if ($day->format('w') == 6) echo "\n  ";
}
echo "\n";

echo "\nParsing a known format: ";
$p = DateTime::createFromFormat('d/m/Y H:i', '15/08/2025 14:05');
echo $p->format('Y-m-d H:i:s'), "\n";

printf("\nScript ran in %.3f ms (microtime)\n", (microtime(true) - $start) * 1000);
