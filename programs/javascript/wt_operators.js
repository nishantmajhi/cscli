// Course: CSC329 Web Technology
// Unit 4: Client Side Scripting with JavaScript - Operators and expressions
// Arithmetic, assignment, comparison, logical, bitwise, string, ternary,
// typeof/instanceof/in, optional chaining, nullish coalescing, spread and precedence.
// Run: node wt_operators.js

let x = 17, y = 5;
console.log("Arithmetic:");
console.log(`  ${x} + ${y} = ${x + y}`);
console.log(`  ${x} - ${y} = ${x - y}`);
console.log(`  ${x} * ${y} = ${x * y}`);
console.log(`  ${x} / ${y} = ${x / y}`);
console.log(`  ${x} % ${y} = ${x % y}   (remainder)`);
console.log(`  ${x} ** 2 = ${x ** 2}   (exponent)`);

let i = 5;
console.log("\nIncrement/decrement: i=5; i++ gives", i++, "then i is", i, "; ++i gives", ++i);

let z = 10;
z += 5; z -= 3; z *= 2; z /= 4; z %= 4;
console.log("Assignment: z=10; z+=5; z-=3; z*=2; z/=4; z%=4 ->", z);

console.log("\nComparison:");
console.log("  5 == '5' :", 5 == "5", " | 5 === '5' :", 5 === "5");
console.log("  5 != '5' :", 5 != "5", " | 5 !== '5' :", 5 !== "5");
console.log("  'apple' < 'banana' :", "apple" < "banana", "(dictionary order)");

console.log("\nLogical:");
const t = true, f = false;
console.log("  true && false =", t && f, "| true || false =", t || f, "| !true =", !t);
console.log("  short-circuit: 0 || 'default' =", 0 || "default", "| 'a' && 'b' =", "a" && "b");
console.log("  nullish: 0 ?? 'default' =", 0 ?? "default", "| null ?? 'default' =", null ?? "default");

console.log("\nBitwise (5 = 0101, 3 = 0011):");
console.log("  5 & 3 =", 5 & 3, "| 5 | 3 =", 5 | 3, "| 5 ^ 3 =", 5 ^ 3, "| ~5 =", ~5,
    "| 5 << 1 =", 5 << 1, "| 5 >> 1 =", 5 >> 1, "| -5 >>> 28 =", -5 >>> 28);

console.log("\nString operator: 'Web' + ' ' + 'Tech' =", "Web" + " " + "Tech");

const age = 20;
console.log("Ternary: age 20 is", age >= 18 ? "an adult" : "a minor");

class Animal {}
const dog = new Animal();
const obj = { name: "Ram", address: { city: "Kathmandu" } };
console.log("\ntypeof 42 =", typeof 42, "| dog instanceof Animal =", dog instanceof Animal,
    "| 'name' in obj =", "name" in obj);
console.log("Optional chaining: obj.address?.city =", obj.address?.city,
    "| obj.phone?.number =", obj.phone?.number);
delete obj.address;
console.log("After delete obj.address:", JSON.stringify(obj));

const arr1 = [1, 2], arr2 = [3, 4];
console.log("Spread: [...arr1, ...arr2] =", [...arr1, ...arr2], "| Math.max(...arr2) =", Math.max(...arr2));
console.log("Comma operator: (1, 2, 3) =", (1, 2, 3));

console.log("\nPrecedence: 2 + 3 * 4 =", 2 + 3 * 4, "| (2 + 3) * 4 =", (2 + 3) * 4,
    "| 2 ** 3 ** 2 =", 2 ** 3 ** 2, "(right-associative)");
