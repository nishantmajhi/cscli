// Course: CSC329 Web Technology
// Unit 4: Client Side Scripting with JavaScript - The RegExp object
// Creating regular expressions (literal and constructor), flags g/i/m, test(),
// exec(), match(), matchAll(), replace() with groups, split(), and common
// validation patterns (email, phone, password, date, URL, Nepali vehicle number).
// Run: node wt_regexp.js

const literal = /web/i;                     // literal syntax with the i (ignore case) flag
const built = new RegExp("web", "i");       // constructor: useful when the pattern is built at runtime
console.log("literal.test('Web Tech'):", literal.test("Web Tech"), "| constructor:", built.test("WEB"));

// ---- Metacharacter cheat sheet ----
//  .  any char     \d digit   \w word char   \s space   ^ start   $ end
//  *  0+   +  1+   ?  0 or 1  {n,m} n to m   [abc] set  [^abc] not in set
//  (...) group    (?:...) non-capturing group   a|b  alternation   \b word boundary

const text = "Call 9841234567 or 9801112233. Office: 01-4412345. Email info@csit.edu.np or admin@example.com";

console.log("\nmatch with g flag (all mobile numbers):", text.match(/\b9[78]\d{8}\b/g));
console.log("all emails:", text.match(/[\w.+-]+@[\w-]+(\.[\w-]+)+/g));

// exec() with groups, looping over matches
const datePattern = /(\d{4})-(\d{2})-(\d{2})/g;
const log = "Exams on 2026-12-20 and 2027-01-05, results on 2027-03-01.";
let m;
console.log("\nexec() loop with capture groups:");
while ((m = datePattern.exec(log)) !== null) {
    console.log(`  found ${m[0]} at index ${m.index}: year=${m[1]} month=${m[2]} day=${m[3]}`);
}

// Named groups with matchAll
for (const r of "Ram:85, Sita:92, Hari:78".matchAll(/(?<name>\w+):(?<score>\d+)/g)) {
    console.log(`  named groups -> ${r.groups.name} scored ${r.groups.score}`);
}

// replace() with back-references and a function
console.log("\nreformat dates to DD/MM/YYYY:", log.replace(/(\d{4})-(\d{2})-(\d{2})/g, "$3/$2/$1"));
console.log("mask phone numbers:", text.replace(/\b(9[78]\d{2})\d{4}(\d{2})\b/g, "$1****$2"));
console.log("capitalise words:", "web technology lab".replace(/\b\w/g, c => c.toUpperCase()));
console.log("collapse spaces:", JSON.stringify("too    many   spaces".replace(/\s+/g, " ")));
console.log("split on comma/semicolon:", "a, b;c ,d".split(/\s*[,;]\s*/));

// Multiline flag: ^ and $ match at every line
const lines = "apple\nbanana\navocado";
console.log("lines starting with 'a' (m flag):", lines.match(/^a\w*/gm));

// ---- Validation patterns ----
const validators = {
    email:    /^[\w.+-]+@[A-Za-z\d-]+(\.[A-Za-z\d-]+)*\.[A-Za-z]{2,}$/,
    mobileNP: /^(98|97|96)\d{8}$/,
    password: /^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[^\w\s]).{8,}$/,   // look-aheads
    dateISO:  /^\d{4}-(0[1-9]|1[0-2])-(0[1-9]|[12]\d|3[01])$/,
    url:      /^https?:\/\/[\w-]+(\.[\w-]+)+(\/[^\s]*)?$/,
    vehicle:  /^(Ba|Ga|Ko|Lu|Me|Na|Sa)\s?\d{1,2}\s?(Pa|Cha|Kha|Ja)\s?\d{1,4}$/,
    username: /^[a-z][a-z0-9_]{3,15}$/
};
const samples = {
    email: ["student@tu.edu.np", "bad@", "a.b+c@mail.co"],
    mobileNP: ["9841234567", "1234567890", "984123456"],
    password: ["Secret@123", "password", "Short1!"],
    dateISO: ["2026-12-05", "2026-13-01", "2026-02-31"],
    url: ["https://example.com/path?q=1", "ftp://x.com", "http://localhost"],
    vehicle: ["Ba 2 Pa 1234", "Ga1Cha99", "Xy 3 Pa 1"],
    username: ["ram_123", "1ram", "ab"]
};
console.log("\nValidation results:");
for (const [kind, list] of Object.entries(samples)) {
    for (const value of list) {
        console.log(`  ${kind.padEnd(9)} ${value.padEnd(30)} ${validators[kind].test(value) ? "valid" : "INVALID"}`);
    }
}
console.log("(Note: 2026-02-31 passes the pattern; regex checks format, not calendar validity.)");

// lastIndex gotcha with the g flag and test()
const g = /a/g;
console.log("\n/a/g.test('a') twice:", g.test("a"), g.test("a"), "<- second is false because lastIndex moved");
