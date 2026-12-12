// Course: CSC329 Web Technology
// Unit 4: Client Side Scripting with JavaScript - Functions: scope and closures
// Global, function and block scope, the scope chain, closures that remember
// variables (counter, private data, function factories), the classic loop-with-var
// bug, the module pattern, memoization and 'this' binding (call/apply/bind).
// Run: node wt_closures_scope.js

// ---- Scope chain ----
const globalVar = "global";
function outer() {
    const outerVar = "outer";
    function inner() {
        const innerVar = "inner";
        // inner can see its own, outer's and global variables
        return [innerVar, outerVar, globalVar].join(" -> ");
    }
    return inner();
}
console.log("Scope chain:", outer());

// ---- A closure: inner function keeps access to variables of a finished outer call ----
function makeCounter(start = 0) {
    let count = start;                 // private: no outside code can touch it directly
    return {
        increment: () => ++count,
        decrement: () => --count,
        value: () => count
    };
}
const c1 = makeCounter(), c2 = makeCounter(100);
c1.increment(); c1.increment(); c2.decrement();
console.log("\nTwo independent counters: c1 =", c1.value(), "| c2 =", c2.value(), "| c1.count =", c1.count);

// ---- Function factory ----
function makeGreeter(greeting) {
    return name => `${greeting}, ${name}!`;
}
const namaste = makeGreeter("Namaste"), hello = makeGreeter("Hello");
console.log(namaste("Sita"), "|", hello("John"));

// ---- Loop pitfall: var is shared, let creates a fresh binding per iteration ----
const withVar = [], withLet = [];
for (var i = 0; i < 3; i++) withVar.push(() => i);
for (let j = 0; j < 3; j++) withLet.push(() => j);
console.log("\nclosures in a loop with var:", withVar.map(f => f()), "(all see the final i)");
console.log("closures in a loop with let:", withLet.map(f => f()));

// ---- Module pattern (IIFE + closure) ----
const cart = (function () {
    const items = [];                  // hidden state
    function total() { return items.reduce((s, it) => s + it.price * it.qty, 0); }
    return {
        add(name, price, qty = 1) { items.push({ name, price, qty }); return this; },
        count: () => items.length,
        total
    };
})();
cart.add("Pen", 20, 5).add("Notebook", 120, 2);
console.log("\nModule pattern cart:", cart.count(), "items, total Rs.", cart.total(), "| items hidden:", cart.items);

// ---- Memoization: closure caches results ----
function memoize(fn) {
    const cache = new Map();
    return n => {
        if (!cache.has(n)) cache.set(n, fn(n));
        return cache.get(n);
    };
}
let calls = 0;
const fib = memoize(n => { calls++; return n < 2 ? n : fib(n - 1) + fib(n - 2); });
console.log("\nfib(50) with memoization =", fib(50), "computed in", calls, "calls");

// ---- once(): a function that can run only one time ----
function once(fn) {
    let done = false, result;
    return (...args) => { if (!done) { done = true; result = fn(...args); } return result; };
}
const init = once(() => { console.log("  initialising... (printed once)"); return "ready"; });
console.log("once:", init(), init(), init());

// ---- 'this' and call / apply / bind ----
const person = { name: "Ram", hi(greet, mark) { return `${greet}, I am ${this.name}${mark}`; } };
const other = { name: "Shyam" };
console.log("\nmethod call:", person.hi("Hi", "."));
console.log("call  :", person.hi.call(other, "Hello", "!"));
console.log("apply :", person.hi.apply(other, ["Hey", "?"]));
const bound = person.hi.bind(other, "Namaste");
console.log("bind  :", bound("!!"));
const lost = person.hi;
console.log("detached method: this is lost (globalThis, or undefined in strict mode), so this.name is undefined:",
    (() => { try { return lost("Hi", ""); } catch (e) { return "TypeError"; } })());
