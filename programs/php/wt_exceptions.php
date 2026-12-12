<?php
// Course: CSC329 Web Technology
// Unit 6: Server Side Scripting using PHP - Error and exception handling
// try/catch/finally, throwing exceptions, custom exception classes, catching several
// types, rethrowing with a previous exception, Error vs Exception (Throwable),
// converting warnings to exceptions with set_error_handler, and a global handler.
// Run: php wt_exceptions.php

class InsufficientBalanceException extends Exception
{
    public function __construct(private float $needed, private float $balance)
    {
        parent::__construct(sprintf("Need Rs. %.2f but balance is Rs. %.2f", $needed, $balance), 1001);
    }
    public function shortfall(): float { return $this->needed - $this->balance; }
}

function withdraw(float $balance, float $amount): float
{
    if ($amount <= 0) {
        throw new InvalidArgumentException("Amount must be positive, got $amount");
    }
    if ($amount > $balance) {
        throw new InsufficientBalanceException($amount, $balance);
    }
    return $balance - $amount;
}

echo "---- try / catch / finally with several exception types ----\n";
foreach ([500, -20, 5000] as $amount) {
    try {
        $left = withdraw(1000, $amount);
        echo "Withdrew $amount, left $left\n";
    } catch (InsufficientBalanceException $e) {          // most specific first
        echo "Custom exception (code {$e->getCode()}): {$e->getMessage()}; short by {$e->shortfall()}\n";
    } catch (InvalidArgumentException | TypeError $e) {   // multi-catch
        echo get_class($e), ": ", $e->getMessage(), "\n";
    } finally {
        echo "  finally always runs (amount $amount)\n";
    }
}

echo "\n---- Errors are Throwable too (PHP 7+) ----\n";
try {
    echo intdiv(10, 0);
} catch (DivisionByZeroError $e) {
    echo "DivisionByZeroError: ", $e->getMessage(), "\n";
}
try {
    $obj = null;
    $obj->method();
} catch (Error $e) {
    echo "Error: ", $e->getMessage(), "\n";
}
try {
    strlen();                      // wrong number of arguments
} catch (ArgumentCountError $e) {
    echo "ArgumentCountError: ", $e->getMessage(), "\n";
}

echo "\n---- Rethrowing with the original as 'previous' ----\n";
function loadConfig(string $file): array
{
    try {
        if (!file_exists($file)) {
            throw new RuntimeException("File not found: $file");
        }
        return parse_ini_file($file);
    } catch (RuntimeException $e) {
        throw new LogicException("Could not load configuration", 0, $e);
    }
}
try {
    loadConfig("missing.ini");
} catch (LogicException $e) {
    echo $e->getMessage(), " <- caused by: ", $e->getPrevious()->getMessage(), "\n";
    echo "Thrown in ", basename($e->getFile()), " line ", $e->getLine(), "\n";
}

echo "\n---- Turning warnings into exceptions ----\n";
set_error_handler(function (int $no, string $msg, string $file, int $line): bool {
    throw new ErrorException($msg, 0, $no, $file, $line);
});
try {
    $content = file_get_contents("no_such_file.txt");   // normally just a warning
} catch (ErrorException $e) {
    echo "Caught warning as ErrorException: ", $e->getMessage(), "\n";
}
restore_error_handler();

echo "\n---- Validating user input with exceptions ----\n";
function parseAge(string $input): int
{
    $age = filter_var($input, FILTER_VALIDATE_INT);
    if ($age === false) throw new UnexpectedValueException("'$input' is not a number");
    if ($age < 0 || $age > 150) throw new RangeException("$age is out of range");
    return $age;
}
foreach (["25", "abc", "200"] as $in) {
    try {
        $age = parseAge($in);          // if this throws, nothing below it in the try block runs
        echo "Age: $age\n";
    } catch (UnexpectedValueException | RangeException $e) {
        echo get_class($e), ": ", $e->getMessage(), "\n";
    }
}

// ---- Last line of defence: an uncaught exception goes to this handler ----
set_exception_handler(function (Throwable $e) {
    echo "\nUncaught ", get_class($e), " handled globally: ", $e->getMessage(), "\n";
    echo "(a real site would log it and show a friendly error page)\n";
});
throw new Exception("Something nobody caught");
