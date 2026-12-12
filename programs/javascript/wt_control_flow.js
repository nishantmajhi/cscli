// Course: CSC329 Web Technology
// Unit 4: Client Side Scripting with JavaScript - Statements, flow controls and looping
// if / else if / else, switch (with fall-through), for, while, do-while,
// for...in, for...of, break, continue and labelled loops, using small classic programs.
// Run: node wt_control_flow.js

// ---- if / else if / else : grading ----
function grade(marks) {
    if (marks >= 90) return "A+";
    else if (marks >= 80) return "A";
    else if (marks >= 70) return "B+";
    else if (marks >= 60) return "B";
    else if (marks >= 40) return "C";
    else return "F";
}
for (const m of [95, 82, 71, 64, 45, 30]) console.log(`Marks ${m} -> grade ${grade(m)}`);

// ---- switch ----
function dayName(n) {
    switch (n) {
        case 0: return "Sunday";
        case 1: return "Monday";
        case 2: return "Tuesday";
        case 3: return "Wednesday";
        case 4: return "Thursday";
        case 5: return "Friday";
        case 6: return "Saturday";
        default: return "Invalid day";
    }
}
console.log("\nDay 3 is", dayName(3), "| day 9 is", dayName(9));

// fall-through: several cases share one block
function season(month) {
    let s;
    switch (month) {
        case "Dec": case "Jan": case "Feb": s = "Winter"; break;
        case "Mar": case "Apr": case "May": s = "Spring"; break;
        case "Jun": case "Jul": case "Aug": s = "Summer/Monsoon"; break;
        default: s = "Autumn";
    }
    return s;
}
console.log("Jan ->", season("Jan"), "| Jul ->", season("Jul"), "| Oct ->", season("Oct"));

// ---- for loop: multiplication table ----
console.log("\nMultiplication table of 7:");
for (let i = 1; i <= 10; i++) console.log(`  7 x ${String(i).padStart(2)} = ${7 * i}`);

// ---- while loop: reverse digits and check palindrome ----
let n = 12321, rev = 0, temp = n;
while (temp > 0) {
    rev = rev * 10 + (temp % 10);
    temp = Math.floor(temp / 10);
}
console.log(`\n${n} reversed is ${rev}; palindrome? ${n === rev}`);

// ---- do-while: runs at least once ----
let count = 10;
do {
    console.log("do-while body runs once even though count (10) < 5 is false");
    count++;
} while (count < 5);

// ---- nested loops: pattern ----
console.log("\nPyramid pattern:");
for (let row = 1; row <= 4; row++) {
    console.log(" ".repeat(4 - row) + "*".repeat(2 * row - 1));
}

// ---- break and continue: primes below 30 ----
const primes = [];
for (let k = 2; k < 30; k++) {
    let isPrime = true;
    for (let d = 2; d * d <= k; d++) {
        if (k % d === 0) { isPrime = false; break; }   // stop checking
    }
    if (!isPrime) continue;                              // skip to next k
    primes.push(k);
}
console.log("\nPrimes below 30:", primes.join(" "));

// ---- labelled break out of nested loops ----
outer:
for (let i = 1; i <= 3; i++) {
    for (let j = 1; j <= 3; j++) {
        if (i * j === 4) { console.log(`Found i*j = 4 at i=${i}, j=${j}; breaking outer loop`); break outer; }
    }
}

// ---- for...in (keys of an object) and for...of (values of an iterable) ----
const student = { name: "Asha", roll: 7, faculty: "CSIT" };
console.log("\nfor...in over an object:");
for (const key in student) console.log(`  ${key}: ${student[key]}`);
console.log("for...of over a string:", [..."WEB"].map(ch => `[${ch}]`).join(""));
let total = 0;
for (const v of [10, 20, 30]) total += v;
console.log("for...of sum of [10,20,30] =", total);

// ---- Fibonacci series ----
const fib = [0, 1];
while (fib.length < 12) fib.push(fib[fib.length - 1] + fib[fib.length - 2]);
console.log("First 12 Fibonacci numbers:", fib.join(", "));
