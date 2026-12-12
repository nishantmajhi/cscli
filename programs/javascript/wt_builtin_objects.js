// Course: CSC329 Web Technology
// Unit 4: Client Side Scripting with JavaScript - Built-in objects: String, Number, Boolean, Date, Math
// The most used properties and methods of each built-in object, with labelled output.
// (Window, Form and DOM objects need a browser; see ../html/wt_dom_manipulation.html.)
// Run: node wt_builtin_objects.js

// ---- String ----
const s = "  Web Technology with JavaScript  ";
const t = s.trim();
console.log("STRING");
console.log("  trim():", JSON.stringify(t), "| length:", t.length);
console.log("  toUpperCase():", t.toUpperCase());
console.log("  charAt(4):", t.charAt(4), "| charCodeAt(0):", t.charCodeAt(0), "| String.fromCharCode(65):", String.fromCharCode(65));
console.log("  indexOf('Java'):", t.indexOf("Java"), "| lastIndexOf('o'):", t.lastIndexOf("o"), "| includes('with'):", t.includes("with"));
console.log("  slice(0, 3):", t.slice(0, 3), "| substring(4, 14):", t.substring(4, 14), "| slice(-10):", t.slice(-10));
console.log("  replace('Web','Internet'):", t.replace("Web", "Internet"));
console.log("  replaceAll('a','A'):", t.replaceAll("a", "A"));
console.log("  split(' '):", t.split(" "));
console.log("  startsWith('Web'):", t.startsWith("Web"), "| endsWith('Script'):", t.endsWith("Script"));
console.log("  padStart(5,'0') on '42':", "42".padStart(5, "0"), "| repeat(3):", "ab".repeat(3));
console.log("  reverse a string:", [...t].reverse().join(""));
const vowels = (t.match(/[aeiou]/gi) || []).length;
console.log("  vowels in text:", vowels, "| words:", t.split(/\s+/).length);

// ---- Number ----
console.log("\nNUMBER");
const n = 1234.5678;
console.log("  toFixed(2):", n.toFixed(2), "| toPrecision(3):", n.toPrecision(3), "| toExponential(2):", n.toExponential(2));
console.log("  toLocaleString('en-IN'):", (12345678.9).toLocaleString("en-IN"));
console.log("  Number.isInteger(5.0):", Number.isInteger(5.0), "| Number.isNaN(NaN):", Number.isNaN(NaN));
console.log("  Number.parseFloat('3.14abc'):", Number.parseFloat("3.14abc"), "| Number.MAX_VALUE:", Number.MAX_VALUE);
console.log("  Number.EPSILON:", Number.EPSILON, "| 0.1+0.2 close to 0.3?", Math.abs(0.1 + 0.2 - 0.3) < Number.EPSILON);

// ---- Boolean ----
console.log("\nBOOLEAN");
const objBool = new Boolean(false);        // an OBJECT wrapper: always truthy!
console.log("  Boolean(0):", Boolean(0), "| Boolean('hi'):", Boolean("hi"));
console.log("  new Boolean(false) in if():", objBool ? "truthy (avoid wrapper objects)" : "falsy");
console.log("  true.toString():", true.toString(), "| typeof new Boolean(true):", typeof new Boolean(true));

// ---- Date ----
console.log("\nDATE");
const d = new Date(2026, 11, 5, 14, 30, 0);       // months are 0-based: 11 = December
const days = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"];
console.log("  date:", d.toDateString(), "| time:", d.toTimeString().slice(0, 8));
console.log("  getFullYear:", d.getFullYear(), "| getMonth (0-based):", d.getMonth(), "| getDate:", d.getDate(),
    "| getDay:", days[d.getDay()]);
console.log("  toISOString:", new Date(Date.UTC(2026, 11, 5)).toISOString());
const exam = new Date(2027, 0, 15);
const diffDays = Math.round((exam - new Date(2026, 11, 5)) / (1000 * 60 * 60 * 24));   // midnight to midnight
console.log("  days from 5 Dec 2026 to 15 Jan 2027:", diffDays);
const later = new Date(d);
later.setDate(later.getDate() + 30);
console.log("  30 days later:", later.toDateString());
function age(dob, today) {
    let a = today.getFullYear() - dob.getFullYear();
    const m = today.getMonth() - dob.getMonth();
    if (m < 0 || (m === 0 && today.getDate() < dob.getDate())) a--;
    return a;
}
console.log("  age of someone born 2004-08-20 on that date:", age(new Date(2004, 7, 20), d));

// ---- Math ----
console.log("\nMATH");
console.log("  Math.PI:", Math.PI, "| Math.E:", Math.E);
console.log("  round(4.5):", Math.round(4.5), "| floor(4.9):", Math.floor(4.9), "| ceil(4.1):", Math.ceil(4.1), "| trunc(-4.7):", Math.trunc(-4.7));
console.log("  abs(-7):", Math.abs(-7), "| pow(2,8):", Math.pow(2, 8), "| sqrt(144):", Math.sqrt(144), "| cbrt(27):", Math.cbrt(27));
console.log("  max(3,9,2):", Math.max(3, 9, 2), "| min(3,9,2):", Math.min(3, 9, 2));
console.log("  sin(PI/2):", Math.sin(Math.PI / 2), "| log10(1000):", Math.log10(1000), "| hypot(3,4):", Math.hypot(3, 4));
const dice = () => Math.floor(Math.random() * 6) + 1;    // random integer 1..6
const rolls = Array.from({ length: 10 }, dice);
console.log("  10 dice rolls (random each run):", rolls.join(" "));
const otp = String(Math.floor(100000 + Math.random() * 900000));
console.log("  random 6-digit OTP:", otp, "| length ok:", otp.length === 6);
