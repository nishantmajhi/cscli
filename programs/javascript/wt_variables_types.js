// Course: CSC329 Web Technology
// Unit 4: Client Side Scripting with JavaScript - Variables and data types
// var vs let vs const, block scope, hoisting, the primitive types and objects,
// typeof, type conversion and coercion, and truthy/falsy values.
// Run: node wt_variables_types.js

// ---- Declaring variables ----
var a = 10;          // function-scoped, can be redeclared (old style)
let b = 20;          // block-scoped, can be reassigned
const C = 30;        // block-scoped, cannot be reassigned
b = 25;
console.log("a =", a, " b =", b, " C =", C);

{
    let inner = "only inside this block";
    var leaks = "var ignores block scope";
}
console.log("typeof inner:", typeof inner, "| leaks:", leaks);

// Hoisting: var declarations are moved to the top (value undefined); let/const are not usable early
console.log("hoisted var before assignment:", hoisted);
var hoisted = 5;

// const prevents reassignment, not mutation of the object
const person = { name: "Ram" };
person.name = "Shyam";
console.log("const object mutated:", person.name);

// ---- Data types ----
const values = [
    42, 3.14, "hello", true, undefined, null, 10n, Symbol("id"),
    { x: 1 }, [1, 2, 3], function () {}, new Date(0)
];
console.log("\nValue                typeof");
for (const v of values) {
    const shown = typeof v === "symbol" ? v.toString() : typeof v === "bigint" ? v + "n" : JSON.stringify(v) ?? String(v);
    console.log(String(shown).padEnd(20), typeof v);
}
console.log("Array.isArray([1,2]):", Array.isArray([1, 2]), "| typeof null is 'object' (a historic bug)");

// ---- Number specifics ----
console.log("\n0.1 + 0.2 =", 0.1 + 0.2, "-> toFixed(2):", (0.1 + 0.2).toFixed(2));
console.log("1 / 0 =", 1 / 0, "| 'abc' * 2 =", "abc" * 2, "| isNaN('abc'*2):", isNaN("abc" * 2));
console.log("Number.MAX_SAFE_INTEGER =", Number.MAX_SAFE_INTEGER);

// ---- Explicit conversion ----
console.log("\nNumber('42') =", Number("42"), "| parseInt('42px') =", parseInt("42px"),
    "| parseFloat('3.5kg') =", parseFloat("3.5kg"));
console.log("String(123) =", JSON.stringify(String(123)), "| (255).toString(2) =", (255).toString(2),
    "| (255).toString(16) =", (255).toString(16));
console.log("Boolean('') =", Boolean(""), "| Boolean('0') =", Boolean("0"));

// ---- Implicit coercion ----
console.log("\n'5' + 3 =", "5" + 3, "(string concatenation)");
console.log("'5' - 3 =", "5" - 3, "(numeric subtraction)");
console.log("'5' == 5 :", "5" == 5, "| '5' === 5 :", "5" === 5, "(always prefer ===)");
console.log("null == undefined:", null == undefined, "| null === undefined:", null === undefined);

// ---- Truthy and falsy ----
const falsy = [["false", false], ["0", 0], ["-0", -0], ["0n", 0n], ['""', ""], ["null", null], ["undefined", undefined], ["NaN", NaN]];
console.log("\nFalsy values:", falsy.map(([k, v]) => `${k} -> ${Boolean(v)}`).join(", "));
console.log("Everything else is truthy, e.g. [] ->", Boolean([]), ", {} ->", Boolean({}), ", 'false' ->", Boolean("false"));

// ---- Template literals ----
const nameVar = "Sita", marks = 87;
console.log(`\nTemplate literal: ${nameVar} scored ${marks} (${marks >= 80 ? "distinction" : "pass"})`);
