// Course: CSC381 E-Commerce
// Unit 3: Electronic Payment System - Online credit card transactions: checking card details
// The checks a checkout page runs in the browser before sending card data to a payment
// gateway: Luhn (mod 10) checksum, card brand from the number prefix (IIN), length,
// expiry date, CVV length, and masking for display. Uses only published TEST numbers.
// Real card data must go straight to a PCI-DSS compliant gateway, never to your own server.
// Run: node ec_card_validation.js   (the same functions work in a browser <script>)

"use strict";

/** Luhn algorithm: double every second digit from the right, subtract 9 if > 9, sum % 10 === 0. */
function luhnValid(number) {
    const digits = number.replace(/\D/g, "");
    let sum = 0;
    for (let i = 0; i < digits.length; i++) {
        let d = Number(digits[digits.length - 1 - i]);
        if (i % 2 === 1) {
            d *= 2;
            if (d > 9) d -= 9;
        }
        sum += d;
    }
    return digits.length > 0 && sum % 10 === 0;
}

/** Compute the check digit that makes a partial number Luhn-valid. */
function luhnCheckDigit(partial) {
    for (let c = 0; c <= 9; c++) {
        if (luhnValid(partial + c)) return c;
    }
    return null;
}

// Brand rules: prefix pattern and allowed lengths (Issuer Identification Number ranges)
const BRANDS = [
    { name: "Visa", pattern: /^4/, lengths: [13, 16, 19], cvv: 3 },
    { name: "Mastercard", pattern: /^(5[1-5]|2(2[2-9]|[3-6]\d|7[01]|720))/, lengths: [16], cvv: 3 },
    { name: "American Express", pattern: /^3[47]/, lengths: [15], cvv: 4 },
    { name: "UnionPay", pattern: /^62/, lengths: [16, 17, 18, 19], cvv: 3 },
    { name: "Discover", pattern: /^(6011|65|64[4-9])/, lengths: [16, 19], cvv: 3 },
];

function detectBrand(number) {
    const digits = number.replace(/\D/g, "");
    return BRANDS.find(b => b.pattern.test(digits)) || null;
}

function expiryValid(mmYY, now = new Date(2026, 11, 8)) {   // fixed "today" so the output is repeatable
    const m = /^(0[1-9]|1[0-2])\/(\d{2})$/.exec(mmYY);
    if (!m) return { ok: false, reason: "use MM/YY" };
    const month = Number(m[1]);
    const year = 2000 + Number(m[2]);
    const endOfMonth = new Date(year, month, 0, 23, 59, 59);  // the card works until the last day of that month
    if (endOfMonth < now) return { ok: false, reason: "card expired" };
    if (year > now.getFullYear() + 20) return { ok: false, reason: "too far in the future" };
    return { ok: true };
}

function mask(number) {
    const d = number.replace(/\D/g, "");
    return d.slice(0, -4).replace(/\d/g, "*").replace(/(.{4})/g, "$1 ") + d.slice(-4);
}

function validateCard({ number, expiry, cvv, name }) {
    const errors = [];
    const digits = number.replace(/[\s-]/g, "");
    if (!/^\d+$/.test(digits)) errors.push("number must contain digits only");
    const brand = detectBrand(digits);
    if (!brand) errors.push("unknown card brand");
    else if (!brand.lengths.includes(digits.length)) errors.push(`${brand.name} numbers have ${brand.lengths.join(" or ")} digits`);
    if (!luhnValid(digits)) errors.push("checksum (Luhn) failed - probably a typing mistake");
    const exp = expiryValid(expiry);
    if (!exp.ok) errors.push("expiry: " + exp.reason);
    const cvvLen = brand ? brand.cvv : 3;
    if (!new RegExp(`^\\d{${cvvLen}}$`).test(cvv)) errors.push(`CVV must be ${cvvLen} digits`);
    if (!/^[A-Za-z .'-]{2,}$/.test(name.trim())) errors.push("name on card is required");
    return { valid: errors.length === 0, brand: brand ? brand.name : "?", masked: mask(digits), errors };
}

// ---- Step-by-step Luhn for one number ----
const sample = "4539578763621486";
console.log(`Luhn steps for ${sample}:`);
const steps = [...sample].reverse().map((ch, i) => {
    let d = Number(ch);
    if (i % 2 === 1) { d *= 2; if (d > 9) d -= 9; }
    return d;
});
console.log("  digits right-to-left after doubling every 2nd:", steps.join(" "));
console.log("  sum =", steps.reduce((a, b) => a + b, 0), "-> valid:", luhnValid(sample));
console.log("  check digit for 453957876362148_ =", luhnCheckDigit("453957876362148"));

// ---- Test cards (published test numbers, not real accounts) ----
const tests = [
    { number: "4111 1111 1111 1111", expiry: "12/28", cvv: "123", name: "Sita Rai" },
    { number: "5555-5555-5555-4444", expiry: "01/27", cvv: "456", name: "Ram Thapa" },
    { number: "3782 822463 10005", expiry: "06/29", cvv: "1234", name: "Hari KC" },
    { number: "2223 0031 2200 3222", expiry: "11/26", cvv: "321", name: "Gita Magar" },
    { number: "4111 1111 1111 1112", expiry: "12/28", cvv: "123", name: "Typo Person" },
    { number: "3782 822463 10005", expiry: "06/29", cvv: "123", name: "Short CVV" },
    { number: "4111 1111 1111 1111", expiry: "13/30", cvv: "12", name: "" },
];
console.log("\nCard checks:");
for (const t of tests) {
    const r = validateCard(t);
    console.log(`  ${r.masked.padEnd(24)} ${r.brand.padEnd(17)} ${r.valid ? "OK" : "INVALID: " + r.errors.join("; ")}`);
}
console.log("\nNote: passing these checks only means the number is well-formed;");
console.log("only the issuing bank (via the gateway) can authorize a payment.");

if (typeof module !== "undefined") module.exports = { luhnValid, detectBrand, expiryValid, validateCard, mask };
