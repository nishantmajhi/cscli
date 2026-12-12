// Course: CSC329 Web Technology
// Unit 4: Client Side Scripting with JavaScript - Objects, properties, constructors, user-defined objects
// Object literals, dot vs bracket access, adding/deleting properties, methods and
// 'this', constructor functions with 'new', prototypes, Object.keys/values/entries,
// copying objects, getters/setters, and Object.freeze.
// Run: node wt_objects_constructors.js

// ---- 1. Object literal ----
const student = {
    name: "Asha",
    roll: 12,
    "home town": "Pokhara",            // a key with a space needs quotes
    subjects: ["Web Tech", "Compiler"],
    address: { city: "Pokhara", ward: 8 },
    introduce() {                       // a method; 'this' is the object it is called on
        return `I am ${this.name}, roll ${this.roll}.`;
    }
};
console.log(student.introduce());
console.log("dot access:", student.name, "| bracket access:", student["home town"], "| nested:", student.address.city);
const key = "roll";
console.log("dynamic key student[key]:", student[key]);

student.email = "asha@example.com";    // add a property
delete student["home town"];           // remove a property
console.log("keys after add/delete:", Object.keys(student));
console.log("has 'email'?", "email" in student, "| hasOwnProperty('roll'):", student.hasOwnProperty("roll"));

// ---- 2. Constructor function: a template for many objects ----
function Book(title, author, price) {
    this.title = title;                // 'new' creates an empty object and binds it to 'this'
    this.author = author;
    this.price = price;
}
// Methods go on the prototype so all Book objects share ONE copy
Book.prototype.discount = function (percent) {
    return this.price - (this.price * percent) / 100;
};
Book.prototype.toString = function () {
    return `"${this.title}" by ${this.author}, Rs. ${this.price}`;
};

const b1 = new Book("Web Design", "Duckett", 1500);
const b2 = new Book("Learning PHP", "Nixon", 2000);
console.log("\n" + b1.toString());
console.log(b2.toString(), "-> after 10% discount:", b2.discount(10));
console.log("b1 instanceof Book:", b1 instanceof Book, "| shared method:", b1.discount === b2.discount);
console.log("Object.getPrototypeOf(b1) === Book.prototype:", Object.getPrototypeOf(b1) === Book.prototype);

// Prototype-based inheritance (the pre-ES6 way)
function EBook(title, author, price, sizeMB) {
    Book.call(this, title, author, price);   // call parent constructor
    this.sizeMB = sizeMB;
}
EBook.prototype = Object.create(Book.prototype);
EBook.prototype.constructor = EBook;
EBook.prototype.toString = function () {
    return Book.prototype.toString.call(this) + ` [ebook, ${this.sizeMB} MB]`;
};
const e1 = new EBook("JS Guide", "Flanagan", 900, 12);
console.log(e1.toString(), "| instanceof Book:", e1 instanceof Book);

// ---- 3. Iterating over properties ----
const marks = { web: 78, compiler: 66, multimedia: 81 };
console.log("\nObject.keys:", Object.keys(marks));
console.log("Object.values:", Object.values(marks));
for (const [subject, m] of Object.entries(marks)) console.log(`  ${subject.padEnd(11)} ${m}`);

// ---- 4. Copying ----
const shallow = { ...student };                       // spread copy (nested objects shared)
const deep = structuredClone({ a: 1, inner: { b: 2 } });
shallow.address.city = "Changed";
console.log("\nshallow copy shares nested objects -> student.address.city:", student.address.city);
console.log("structuredClone deep copy:", JSON.stringify(deep));
console.log("Object.assign merge:", Object.assign({}, { x: 1 }, { y: 2 }, { x: 3 }));

// ---- 5. Destructuring, shorthand and computed properties ----
const { name, roll: rollNo, phone = "N/A" } = student;
console.log("\ndestructured:", name, rollNo, phone);
const field = "color";
const product = { name, [field]: "red", ["price" + "NPR"]: 500 };
console.log("shorthand + computed keys:", product);

// ---- 6. Getters and setters ----
const account = {
    _balance: 0,
    get balance() { return `Rs. ${this._balance}`; },
    set balance(v) {
        if (v < 0) throw new Error("Balance cannot be negative");
        this._balance = v;
    }
};
account.balance = 5000;
console.log("\ngetter:", account.balance);
try { account.balance = -10; } catch (err) { console.log("setter rejected:", err.message); }

// ---- 7. Freezing ----
const config = Object.freeze({ site: "CSIT Shop" });
config.site = "changed";          // silently ignored (error in strict mode)
console.log("frozen object unchanged:", config.site, "| isFrozen:", Object.isFrozen(config));
