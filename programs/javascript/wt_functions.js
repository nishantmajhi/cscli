// Course: CSC329 Web Technology
// Unit 4: Client Side Scripting with JavaScript - Functions
// Declarations vs expressions vs arrow functions, parameters (default, rest),
// return values, recursion, callbacks, higher-order functions, IIFE and the arguments object.
// Run: node wt_functions.js

// 1. Function declaration (hoisted: can be called before it is defined)
console.log("square(6) called before its definition =", square(6));
function square(n) {
    return n * n;
}

// 2. Function expression (stored in a variable, not hoisted)
const cube = function (n) { return n * n * n; };
console.log("cube(3) =", cube(3));

// 3. Arrow functions
const add = (a, b) => a + b;              // implicit return
const greet = name => `Hello, ${name}!`;  // one parameter: no parentheses needed
const makePoint = (x, y) => ({ x, y });   // returning an object literal needs ( )
console.log("add(2, 3) =", add(2, 3), "|", greet("Hari"), "|", makePoint(1, 2));

// 4. Default and rest parameters
function interest(principal, rate = 10, years = 1) {
    return (principal * rate * years) / 100;
}
console.log("interest(10000) =", interest(10000), "| interest(10000, 12, 3) =", interest(10000, 12, 3));

function sumAll(...nums) {                // rest: collects remaining arguments in an array
    return nums.reduce((s, n) => s + n, 0);
}
console.log("sumAll(1,2,3,4,5) =", sumAll(1, 2, 3, 4, 5));

// The old 'arguments' object (not available in arrow functions)
function countArgs() { return arguments.length; }
console.log("countArgs('a','b','c') =", countArgs("a", "b", "c"));

// 5. Returning multiple values via an array / object and destructuring
function minMax(arr) { return [Math.min(...arr), Math.max(...arr)]; }
const [lo, hi] = minMax([4, 9, 1, 7]);
console.log(`minMax([4,9,1,7]) -> min ${lo}, max ${hi}`);

// 6. Recursion
function factorial(n) { return n <= 1 ? 1 : n * factorial(n - 1); }
function gcd(a, b) { return b === 0 ? a : gcd(b, a % b); }
function power(base, exp) { return exp === 0 ? 1 : base * power(base, exp - 1); }
function hanoi(n, from, to, via, moves = []) {
    if (n === 0) return moves;
    hanoi(n - 1, from, via, to, moves);
    moves.push(`${from}->${to}`);
    hanoi(n - 1, via, to, from, moves);
    return moves;
}
console.log("\nfactorial(10) =", factorial(10), "| gcd(48, 18) =", gcd(48, 18), "| power(2, 10) =", power(2, 10));
console.log("Tower of Hanoi, 3 discs:", hanoi(3, "A", "C", "B").join(" "));

// 7. Callbacks and higher-order functions (functions as values)
function calculate(a, b, operation) { return operation(a, b); }
console.log("\ncalculate(8, 2, multiply) =", calculate(8, 2, (p, q) => p * q));
console.log("calculate(8, 2, divide)   =", calculate(8, 2, (p, q) => p / q));

function multiplier(factor) {             // a function that RETURNS a function
    return n => n * factor;
}
const double = multiplier(2), triple = multiplier(3);
console.log("double(7) =", double(7), "| triple(7) =", triple(7));

// 8. IIFE: Immediately Invoked Function Expression (runs once, private scope)
(function () {
    const secret = "IIFE scope";
    console.log("Inside an IIFE:", secret);
})();

// 9. Functions are objects
console.log("square.name =", square.name, "| add.length (parameter count) =", add.length);
