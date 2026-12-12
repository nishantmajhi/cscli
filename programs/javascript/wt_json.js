// Course: CSC329 Web Technology
// Unit 4: Client Side Scripting with JavaScript - Introduction to JSON
// JSON syntax and data types, JSON.stringify (with indentation, replacer, toJSON)
// and JSON.parse (with a reviver for dates), invalid JSON handling, deep copy,
// and processing a JSON API-style response.
// Run: node wt_json.js

// JSON text is a STRING. Keys must be double-quoted; values: string, number,
// boolean, null, array, object. No functions, undefined, comments or trailing commas.
const jsonText = `{
    "college": "Amrit Campus",
    "established": 1956,
    "public": true,
    "principal": null,
    "programs": ["BSc CSIT", "BIT"],
    "students": [
        { "name": "Asha",   "semester": 5, "marks": { "web": 78, "compiler": 70 } },
        { "name": "Bikash", "semester": 5, "marks": { "web": 91, "compiler": 64 } },
        { "name": "Chandra","semester": 3, "marks": { "web": 55, "compiler": 80 } }
    ]
}`;

// ---- JSON.parse: text -> JavaScript value ----
const data = JSON.parse(jsonText);
console.log("College:", data.college, "| established:", data.established, "| programs:", data.programs.join(", "));
console.log("Second student's web marks:", data.students[1].marks.web);

console.log("\nFifth-semester students sorted by web marks:");
data.students
    .filter(s => s.semester === 5)
    .sort((a, b) => b.marks.web - a.marks.web)
    .forEach(s => console.log(`  ${s.name.padEnd(8)} web=${s.marks.web} compiler=${s.marks.compiler}`));

// ---- JSON.stringify: JavaScript value -> text ----
const product = { id: 101, name: "Keyboard", price: 1500, tags: ["usb", "rgb"], inStock: true,
                  secret: "hide me", discount: undefined, onSale() { return false; } };
console.log("\ncompact:", JSON.stringify(product), "(undefined and functions are dropped)");
console.log("pretty (indent 2):\n" + JSON.stringify({ id: product.id, tags: product.tags }, null, 2));
console.log("replacer array (only id,name):", JSON.stringify(product, ["id", "name"]));
console.log("replacer function (hide secret):",
    JSON.stringify(product, (key, value) => (key === "secret" ? undefined : value)));

// toJSON controls how an object is serialised
class Money {
    constructor(amount) { this.amount = amount; }
    toJSON() { return `NPR ${this.amount.toFixed(2)}`; }
}
console.log("toJSON:", JSON.stringify({ total: new Money(2500) }));

// ---- Dates become strings; a reviver turns them back ----
const order = { id: 7, placed: new Date(Date.UTC(2026, 11, 5, 10, 0, 0)) };
const sent = JSON.stringify(order);
console.log("\nserialised date:", sent);
const plain = JSON.parse(sent);
const revived = JSON.parse(sent, (k, v) => (k === "placed" ? new Date(v) : v));
console.log("without reviver typeof placed:", typeof plain.placed, "| with reviver instanceof Date:", revived.placed instanceof Date);

// ---- Invalid JSON ----
for (const bad of ["{'single': 'quotes'}", '{"a": 1,}', "{name: \"no quotes on key\"}", "undefined"]) {
    try { JSON.parse(bad); } catch (e) { console.log(`invalid: ${bad.padEnd(28)} -> ${e.name}`); }
}

// ---- Deep copy trick ----
const copy = JSON.parse(JSON.stringify(data.students[0]));
copy.marks.web = 0;
console.log("\ndeep copy is independent: original web =", data.students[0].marks.web, "| copy web =", copy.marks.web);

// ---- JSON vs JavaScript object literal ----
console.log("\nJSON.stringify of special values:", JSON.stringify([NaN, Infinity, null, "text", 1e3]));
