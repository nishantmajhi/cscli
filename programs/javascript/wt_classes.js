// Course: CSC329 Web Technology
// Unit 4: Client Side Scripting with JavaScript - User-defined objects with ES6 classes
// class syntax, constructor, methods, getters/setters, static members, private
// fields (#), inheritance with extends/super, method overriding and polymorphism.
// Run: node wt_classes.js

class Shape {
    static count = 0;                         // static: belongs to the class, not objects
    #id;                                      // private field: only accessible inside the class

    constructor(name) {
        if (new.target === Shape) throw new Error("Shape is abstract; create a subclass");
        this.name = name;
        this.#id = ++Shape.count;
    }
    area() { return 0; }                      // overridden by subclasses
    perimeter() { return 0; }
    get id() { return this.#id; }             // read-only accessor
    describe() {
        return `#${this.id} ${this.name.padEnd(10)} area = ${this.area().toFixed(2).padStart(7)}` +
               `  perimeter = ${this.perimeter().toFixed(2).padStart(6)}`;
    }
    static compareByArea(a, b) { return a.area() - b.area(); }
}

class Circle extends Shape {
    constructor(r) {
        super("Circle");                      // must call the parent constructor first
        this.r = r;
    }
    area() { return Math.PI * this.r ** 2; }
    perimeter() { return 2 * Math.PI * this.r; }
}

class Rectangle extends Shape {
    constructor(w, h, name = "Rectangle") {
        super(name);
        this.w = w;
        this.h = h;
    }
    area() { return this.w * this.h; }
    perimeter() { return 2 * (this.w + this.h); }
}

class Square extends Rectangle {
    constructor(side) { super(side, side, "Square"); }
    describe() { return super.describe() + "  (a special rectangle)"; }   // extend parent method
}

class Triangle extends Shape {
    constructor(a, b, c) {
        super("Triangle");
        if (a + b <= c || a + c <= b || b + c <= a) throw new RangeError("Invalid triangle sides");
        Object.assign(this, { a, b, c });
    }
    perimeter() { return this.a + this.b + this.c; }
    area() {                                  // Heron's formula
        const s = this.perimeter() / 2;
        return Math.sqrt(s * (s - this.a) * (s - this.b) * (s - this.c));
    }
}

// Polymorphism: same method call, different behaviour per class
const shapes = [new Circle(3), new Rectangle(4, 6), new Square(5), new Triangle(3, 4, 5)];
console.log("All shapes:");
shapes.forEach(s => console.log("  " + s.describe()));

console.log("\nSorted by area (static method as comparator):");
[...shapes].sort(Shape.compareByArea).forEach(s => console.log("  " + s.name));
console.log("Shapes created (static count):", Shape.count);

try { new Shape("generic"); } catch (e) { console.log("\nnew Shape():", e.message); }
try { new Triangle(1, 2, 10); } catch (e) { console.log("new Triangle(1,2,10):", e.name, "-", e.message); }

const sq = shapes[2];
console.log("\nsq instanceof Square/Rectangle/Shape:", sq instanceof Square, sq instanceof Rectangle, sq instanceof Shape);
console.log("sq.id via getter:", sq.id, "| private field is hidden: Object.keys(sq) =", Object.keys(sq));

// A class with getter/setter validation
class BankAccount {
    #balance = 0;
    constructor(owner) { this.owner = owner; this.history = []; }
    deposit(amt) {
        if (amt <= 0) throw new Error("Deposit must be positive");
        this.#balance += amt;
        this.history.push(`+${amt}`);
        return this;                          // return this to allow chaining
    }
    withdraw(amt) {
        if (amt > this.#balance) throw new Error(`Insufficient funds (balance ${this.#balance})`);
        this.#balance -= amt;
        this.history.push(`-${amt}`);
        return this;
    }
    get balance() { return this.#balance; }
}
const acc = new BankAccount("Ram").deposit(5000).withdraw(1200).deposit(300);
console.log(`\n${acc.owner}'s balance: ${acc.balance}, history: ${acc.history.join(" ")}`);
try { acc.withdraw(10000); } catch (e) { console.log("withdraw(10000):", e.message); }
