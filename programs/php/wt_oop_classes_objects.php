<?php
// Course: CSC329 Web Technology
// Unit 6: Server Side Scripting using PHP - Creating classes and objects
// Class, properties, methods, $this, constructor (with promotion) and destructor,
// public/protected/private, static members, class constants, inheritance with
// parent::, method overriding, abstract classes, interfaces, traits, magic methods
// (__toString, __get, __call), cloning and instanceof.
// Run: php wt_oop_classes_objects.php

// ---- A simple class ----
class Student
{
    public string $name;
    private array $marks = [];                 // only accessible inside this class
    public static int $count = 0;              // shared by all objects
    const PASS_MARK = 40;                      // class constant

    public function __construct(string $name)
    {
        $this->name = $name;                   // $this refers to the current object
        self::$count++;
    }

    public function addMark(string $subject, int $mark): static
    {
        if ($mark < 0 || $mark > 100) {
            throw new InvalidArgumentException("Mark must be 0-100");
        }
        $this->marks[$subject] = $mark;
        return $this;                          // returning $this allows method chaining
    }

    public function average(): float
    {
        return $this->marks ? array_sum($this->marks) / count($this->marks) : 0;
    }

    public function hasPassed(): bool
    {
        return min($this->marks) >= self::PASS_MARK;
    }

    public function __destruct()
    {
        echo "  (destructor: {$this->name} object destroyed)\n";
    }
}

echo "---- Class and objects ----\n";
$s1 = new Student("Anita");
$s1->addMark("Web", 85)->addMark("DBMS", 72);
$s2 = new Student("Bikash");
$s2->addMark("Web", 35)->addMark("DBMS", 60);
foreach ([$s1, $s2] as $s) {
    printf("%s: average %.1f, %s\n", $s->name, $s->average(), $s->hasPassed() ? "passed" : "failed");
}
echo "Student::\$count = ", Student::$count, ", Student::PASS_MARK = ", Student::PASS_MARK, "\n";
unset($s2, $s);      // $s (loop variable) also pointed to Bikash: the destructor runs when the LAST reference goes

// ---- Abstract class, inheritance, overriding ----
abstract class Shape
{
    // Constructor property promotion (PHP 8): declares and assigns the property
    public function __construct(protected string $label) {}

    abstract public function area(): float;    // child classes MUST implement this

    public function describe(): string
    {
        return sprintf("%s with area %.2f", $this->label, $this->area());
    }
}

class Rectangle extends Shape
{
    public function __construct(private float $w, private float $h)
    {
        parent::__construct("Rectangle");      // call the parent constructor
    }
    public function area(): float { return $this->w * $this->h; }
}

class Square extends Rectangle
{
    public function __construct(float $side)
    {
        parent::__construct($side, $side);
        $this->label = "Square";               // protected: visible in child classes
    }
}

class Circle extends Shape
{
    public function __construct(private float $r) { parent::__construct("Circle"); }
    public function area(): float { return M_PI * $this->r ** 2; }
    public function describe(): string         // overriding, then extending the parent's version
    {
        return parent::describe() . " (radius {$this->r})";
    }
}

echo "\n---- Inheritance and polymorphism ----\n";
$shapes = [new Rectangle(4, 5), new Square(3), new Circle(2)];
foreach ($shapes as $shape) {
    echo $shape->describe(), "\n";             // same call, different behaviour
}
echo "Square instanceof Rectangle: ", var_export($shapes[1] instanceof Rectangle, true), "\n";

// ---- Interfaces and traits ----
interface Payable
{
    public function pay(float $amount): string;
}

trait Logger                                   // a trait is code copied into classes
{
    private array $log = [];
    public function log(string $msg): void { $this->log[] = date('H:i:s') . " $msg"; }
    public function getLog(): array { return $this->log; }
}

class EsewaWallet implements Payable
{
    use Logger;
    public function __construct(private float $balance) {}
    public function pay(float $amount): string
    {
        if ($amount > $this->balance) {
            $this->log("declined $amount");
            return "Declined: insufficient balance";
        }
        $this->balance -= $amount;
        $this->log("paid $amount");
        return "Paid Rs. $amount, balance Rs. {$this->balance}";
    }
}

echo "\n---- Interface and trait ----\n";
$w = new EsewaWallet(1000);
echo $w->pay(300), "\n", $w->pay(900), "\n";
echo "Log entries: ", count($w->getLog()), "; implements Payable: ", var_export($w instanceof Payable, true), "\n";

// ---- Magic methods ----
class Product
{
    private array $data = [];
    public function __construct(private string $name, private float $price) {}
    public function __toString(): string { return "{$this->name} (Rs. {$this->price})"; }
    public function __get(string $prop) { return $this->data[$prop] ?? "no '$prop'"; }
    public function __set(string $prop, $value): void { $this->data[$prop] = $value; }
    public function __call(string $method, array $args) { return "called undefined $method(" . implode(", ", $args) . ")"; }
    public static function __callStatic(string $m, array $a) { return "static $m()"; }
}

echo "\n---- Magic methods ----\n";
$p = new Product("Keyboard", 1500);
echo "__toString: $p\n";
$p->color = "black";                           // goes to __set
echo "__get color: {$p->color}, missing: {$p->weight}\n";
echo "__call: ", $p->discount(10), "\n";
echo "__callStatic: ", Product::findAll(), "\n";

// ---- Objects are handles: assignment shares, clone copies ----
echo "\n---- Assignment vs clone ----\n";
$a = new stdClass();
$a->v = 1;
$b = $a;           // same object
$c = clone $a;     // shallow copy
$b->v = 2;
echo "a->v = {$a->v}, b->v = {$b->v}, c->v = {$c->v}\n";
echo "get_class(\$p) = ", get_class($p), ", method_exists = ", var_export(method_exists($p, '__toString'), true), "\n";
echo "\nEnd of script:\n";
