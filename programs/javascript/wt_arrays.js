// Course: CSC329 Web Technology
// Unit 4: Client Side Scripting with JavaScript - Arrays
// Creating arrays, accessing, adding/removing (push, pop, shift, unshift, splice),
// searching, slicing, joining, sorting (numbers, strings, objects), and the
// iteration methods forEach, map, filter, reduce, find, some, every; 2D arrays.
// Run: node wt_arrays.js

const fruits = ["Apple", "Mango", "Banana"];
const nums = new Array(5, 3, 8, 1);
console.log("fruits:", fruits, "length", fruits.length, "| first:", fruits[0], "| last:", fruits.at(-1));
console.log("nums from new Array(5,3,8,1):", nums);

// ---- adding and removing ----
fruits.push("Orange");        // end
fruits.unshift("Grapes");     // beginning
console.log("\nafter push + unshift:", fruits);
console.log("pop() removed:", fruits.pop(), "| shift() removed:", fruits.shift(), "->", fruits);
fruits.splice(1, 1, "Litchi", "Guava");   // at index 1 remove 1, insert two
console.log("splice(1, 1, 'Litchi', 'Guava'):", fruits);

// ---- searching ----
console.log("\nindexOf('Banana'):", fruits.indexOf("Banana"), "| includes('Kiwi'):", fruits.includes("Kiwi"));

// ---- copying and combining ----
console.log("slice(1, 3):", fruits.slice(1, 3), "(original unchanged)");
console.log("concat:", fruits.concat(["Kiwi"]), "| join(' | '):", fruits.join(" | "));
console.log("'a,b,c'.split(','):", "a,b,c".split(","), "| reverse a copy:", [...fruits].reverse());

// ---- sorting ----
const marks = [45, 9, 100, 23, 78];
console.log("\ndefault sort compares as strings:", [...marks].sort());
console.log("numeric ascending:", [...marks].sort((a, b) => a - b));
console.log("numeric descending:", [...marks].sort((a, b) => b - a));

const students = [
    { name: "Sita", marks: 88 }, { name: "Ram", marks: 72 },
    { name: "Gita", marks: 95 }, { name: "Hari", marks: 60 }
];
students.sort((a, b) => b.marks - a.marks);
console.log("objects sorted by marks:", students.map(s => `${s.name}(${s.marks})`).join(", "));
console.log("names sorted alphabetically:", students.map(s => s.name).sort((a, b) => a.localeCompare(b)));

// ---- iteration methods ----
console.log("\nforEach:");
marks.forEach((m, i) => console.log(`  marks[${i}] = ${m}`));
console.log("map (x2):", marks.map(m => m * 2));
console.log("filter (>= 40):", marks.filter(m => m >= 40));
console.log("reduce (sum):", marks.reduce((sum, m) => sum + m, 0));
console.log("average:", (marks.reduce((s, m) => s + m, 0) / marks.length).toFixed(2));
console.log("find (first > 50):", marks.find(m => m > 50), "| findIndex:", marks.findIndex(m => m > 50));
console.log("some (> 90)?", marks.some(m => m > 90), "| every (> 5)?", marks.every(m => m > 5));
console.log("max via Math.max(...marks):", Math.max(...marks));

// ---- destructuring and spread ----
const [first, second, ...rest] = marks;
console.log("\ndestructuring: first =", first, "second =", second, "rest =", rest);
console.log("Array.from({length: 5}, (_, i) => i * i):", Array.from({ length: 5 }, (_, i) => i * i));
console.log("unique values with Set:", [...new Set([1, 2, 2, 3, 3, 3])]);
console.log("flat:", [1, [2, [3, [4]]]].flat(Infinity));

// ---- two-dimensional array: matrix multiplication ----
const A = [[1, 2], [3, 4]], B = [[5, 6], [7, 8]];
const C = A.map((row, i) => B[0].map((_, j) => row.reduce((s, _, k) => s + A[i][k] * B[k][j], 0)));
console.log("\nMatrix A x B:");
C.forEach(row => console.log("  " + row.join("\t")));
