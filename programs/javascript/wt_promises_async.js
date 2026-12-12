// Course: CSC329 Web Technology
// Unit 4/5: JavaScript and AJAX - Asynchronous JavaScript: callbacks, promises, async/await
// The event loop order (sync code, microtasks, timers), callback "pyramid", creating and
// chaining promises, error handling with catch/try-catch, Promise.all/allSettled/race/any,
// sequential vs parallel awaits, and a timeout wrapper - the basis of fetch()/AJAX code.
// Run: node wt_promises_async.js

// A fake network call: resolves with data after `ms` milliseconds, or rejects
function fakeRequest(name, ms, fail = false) {
    return new Promise((resolve, reject) => {
        setTimeout(() => {
            if (fail) reject(new Error(`${name} failed`));
            else resolve(`${name} data`);
        }, ms);
    });
}

async function main() {
    // ---- 1. Event loop order ----
    console.log("1. Event loop order:");
    const order = [];
    setTimeout(() => order.push("timeout (macrotask)"), 0);
    Promise.resolve().then(() => order.push("promise.then (microtask)"));
    order.push("synchronous code");
    await new Promise(r => setTimeout(r, 5));
    console.log("   " + order.join("  ->  "));

    // ---- 2. Callbacks: each step nested inside the previous one ----
    console.log("\n2. Callback style (nested):");
    await new Promise(done => {
        setTimeout(() => {
            console.log("   got user");
            setTimeout(() => {
                console.log("   got orders of user");
                setTimeout(() => {
                    console.log("   got order details  <- 'callback hell' grows to the right");
                    done();
                }, 10);
            }, 10);
        }, 10);
    });

    // ---- 3. The same with a promise chain ----
    console.log("\n3. Promise chain with then/catch/finally:");
    await fakeRequest("user", 10)
        .then(user => { console.log("   " + user); return fakeRequest("orders", 10); })
        .then(orders => { console.log("   " + orders); return fakeRequest("details", 10, true); })
        .then(details => console.log("   never printed: " + details))
        .catch(err => console.log("   caught: " + err.message))
        .finally(() => console.log("   finally: hide the loading spinner"));

    // ---- 4. async/await reads like synchronous code ----
    console.log("\n4. async/await with try/catch:");
    try {
        const user = await fakeRequest("user", 10);
        const orders = await fakeRequest("orders", 10);
        console.log(`   ${user}, ${orders}`);
        await fakeRequest("payment", 10, true);
    } catch (err) {
        console.log("   caught: " + err.message);
    }

    // ---- 5. Sequential vs parallel ----
    console.log("\n5. Sequential vs parallel:");
    let t = Date.now();
    await fakeRequest("a", 100);
    await fakeRequest("b", 100);
    console.log(`   sequential awaits: ~${Math.round((Date.now() - t) / 100) * 100} ms`);
    t = Date.now();
    const both = await Promise.all([fakeRequest("a", 100), fakeRequest("b", 100)]);
    console.log(`   Promise.all:       ~${Math.round((Date.now() - t) / 100) * 100} ms ->`, both);

    // ---- 6. Combinators ----
    console.log("\n6. Promise combinators:");
    const tasks = () => [fakeRequest("fast", 20), fakeRequest("broken", 30, true), fakeRequest("slow", 60)];
    try {
        await Promise.all(tasks());
    } catch (e) {
        console.log("   all        -> rejects on the first failure: " + e.message);
    }
    const settled = await Promise.allSettled(tasks());
    console.log("   allSettled -> " + settled.map(s => s.status === "fulfilled" ? s.value : "rejected(" + s.reason.message + ")").join(", "));
    console.log("   race       -> " + await Promise.race(tasks()));
    console.log("   any        -> " + await Promise.any([fakeRequest("x", 50, true), fakeRequest("y", 40)]));

    // ---- 7. A timeout wrapper, as used around fetch() ----
    console.log("\n7. Timeout wrapper:");
    function withTimeout(promise, ms) {
        const timer = new Promise((_, reject) => setTimeout(() => reject(new Error(`timed out after ${ms} ms`)), ms));
        return Promise.race([promise, timer]);
    }
    try {
        console.log("   " + await withTimeout(fakeRequest("quick", 20), 100));
        console.log("   " + await withTimeout(fakeRequest("sluggish", 300), 100));
    } catch (e) {
        console.log("   " + e.message);
    }

    // ---- 8. Turning a callback API into a promise ----
    console.log("\n8. Promisify a callback function:");
    function oldStyleAdd(a, b, callback) {            // Node-style callback(err, result)
        setTimeout(() => (typeof a !== "number" ? callback(new Error("not a number")) : callback(null, a + b)), 10);
    }
    const addAsync = (a, b) => new Promise((res, rej) => oldStyleAdd(a, b, (err, r) => (err ? rej(err) : res(r))));
    console.log("   addAsync(2, 3) = " + await addAsync(2, 3));
    await addAsync("x", 3).catch(e => console.log("   addAsync('x', 3) rejected: " + e.message));

    // ---- 9. fetch() works the same way (browser and Node 18+) ----
    console.log("\n9. fetch pattern (not executed offline):");
    console.log("   const res = await fetch(url); if (!res.ok) throw new Error(res.status); const data = await res.json();");
}

main().then(() => console.log("\nDone."));
