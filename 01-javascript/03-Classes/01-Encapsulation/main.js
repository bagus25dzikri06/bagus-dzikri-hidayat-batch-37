import BankAccount from "./BankAccount.js";

const acc = new BankAccount("ACC-1001", "Kang Dian", 1000000);
acc.deposit(500000);
console.log(acc.balance);
console.log(JSON.stringify(acc.toJSON()));

try {
    acc.withdraw(2000000);
} catch (err) {
    console.log("ERROR:", err.message);
}