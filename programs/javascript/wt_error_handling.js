// Course: CSC329 Web Technology
// Unit 4: Client Side Scripting with JavaScript - Error handling
// try / catch / finally, the built-in error types, throwing your own errors,
// custom Error subclasses, rethrowing, input validation and errors in async code.
// Run: node wt_error_handling.js

// ---- 1. Built-in error types ----
const experiments = [
    ["ReferenceError", () => undefinedVariable + 1],
    ["TypeError", () => null.length],
    ["RangeError", () => new Array(-1)],
    ["SyntaxError", () => JSON.parse("{bad json}")],
    ["URIError", () => decodeURIComponent("%")],
    ["(no error)", () => "all good"]
];
for (const [label, fn] of experiments) {
    try {
        const r = fn();
        console.log(`${label.padEnd(15)} -> returned ${r}`);
    } catch (err) {
        console.log(`${label.padEnd(15)} -> caught ${err.name}: ${err.message}`);
    }
}

// ---- 2. finally always runs ----
function divide(a, b) {
    try {
        if (typeof a !== "number" || typeof b !== "number") throw new TypeError("Arguments must be numbers");
        if (b === 0) throw new Error("Division by zero");
        return a / b;
    } catch (e) {
        console.log("  caught:", e.message);
        return null;
    } finally {
        console.log(`  finally: divide(${a}, ${b}) finished`);
    }
}
console.log("\ndivide(10, 2) =", divide(10, 2));
console.log("divide(10, 0) =", divide(10, 0));
console.log("divide('10', 2) =", divide("10", 2));

// ---- 3. Custom error classes ----
class ValidationError extends Error {
    constructor(field, message) {
        super(message);
        this.name = "ValidationError";
        this.field = field;
    }
}
class InsufficientStockError extends Error {
    constructor(item, available) {
        super(`Only ${available} '${item}' left in stock`);
        this.name = "InsufficientStockError";
    }
}

const stock = { pen: 10, book: 2 };
function placeOrder(order) {
    if (!order.email || !/^\S+@\S+\.\S+$/.test(order.email)) throw new ValidationError("email", "Invalid email");
    if (!Number.isInteger(order.qty) || order.qty <= 0) throw new ValidationError("qty", "Quantity must be a positive integer");
    if (!(order.item in stock)) throw new Error(`Unknown item '${order.item}'`);
    if (stock[order.item] < order.qty) throw new InsufficientStockError(order.item, stock[order.item]);
    stock[order.item] -= order.qty;
    return `Order OK: ${order.qty} x ${order.item}`;
}

const orders = [
    { email: "a@b.com", item: "pen", qty: 3 },
    { email: "bad-email", item: "pen", qty: 1 },
    { email: "a@b.com", item: "book", qty: 5 },
    { email: "a@b.com", item: "pen", qty: 0 },
    { email: "a@b.com", item: "laptop", qty: 1 }
];
console.log("\nProcessing orders:");
for (const o of orders) {
    try {
        console.log("  " + placeOrder(o));
    } catch (e) {
        if (e instanceof ValidationError) console.log(`  Validation failed on '${e.field}': ${e.message}`);
        else if (e instanceof InsufficientStockError) console.log(`  ${e.name}: ${e.message}`);
        else console.log(`  Unexpected ${e.name}: ${e.message}`);
    }
}

// ---- 4. Rethrowing what you cannot handle, and error.cause ----
function loadConfig(text) {
    try {
        return JSON.parse(text);
    } catch (e) {
        throw new Error("Config file is corrupt", { cause: e });
    }
}
try { loadConfig("{oops"); } catch (e) { console.log("\n" + e.message, "<- cause:", e.cause.name); }

// ---- 5. Errors in asynchronous code ----
function fetchUser(id) {
    return new Promise((resolve, reject) =>
        setTimeout(() => (id > 0 ? resolve({ id, name: "User" + id }) : reject(new Error("Invalid user id"))), 50));
}
(async () => {
    try {
        console.log("\nasync ok:", (await fetchUser(7)).name);
        await fetchUser(-1);
    } catch (e) {
        console.log("async caught with try/catch around await:", e.message);
    }
    fetchUser(0).catch(e => console.log("promise .catch():", e.message));
})();
