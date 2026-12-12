// Course: CSC329 Web Technology
// Unit 4: Client Side Scripting with JavaScript - functions and loops
// Iterative factorial: reads n from standard input with Node's readline module,
// multiplies n x (n-1) x ... x 2 in a for loop and prints the result.
// Numbers are doubles, so results are exact only up to 18! (use BigInt beyond).
// Run: node factorial.js
function factorial(n) {
    let product = 1;
    for (let i = n; i > 1; i--) {
        product *= i;
    }
    return product;
}

const readline = require("readline").createInterface({
    input: process.stdin,
    output: process.stdout
});

readline.question("Enter a number: ", (answer) => {
    const num = parseInt(answer, 10);

    if (num < 0) {
        console.log("Factorial of negative number can't be calculated!");
    } else {
        console.log("Factorial of " + num + " = " + factorial(num));
    }

    readline.close();
});
