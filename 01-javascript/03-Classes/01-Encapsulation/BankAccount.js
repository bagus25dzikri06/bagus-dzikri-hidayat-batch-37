export default class BankAccount {
    #accountNumber
    #ownerName
    #balance = 0
    
    constructor(
        accountNumber,
        ownerName,
        balance
    ) {
        this.#accountNumber = accountNumber;
        this.#ownerName = ownerName;
        this.balance = balance;
    }

    deposit(amount) {
        if (amount <= 0) {
            throw new RangeError('jumlah uang yang akan ditabung harus lebih dari 0');
        } else {
            this.#balance = this.balance + amount
            this.balance = this.#balance
        }
    }

    withdraw(amount) {
        if (amount <= 0) {
            throw new RangeError('jumlah uang yang akan diambil harus lebih dari 0');
        } else {
            this.#balance -= amount
            if (this.#balance <= 0) {
                throw new RangeError('Saldo tidak mencukupi.');
            } else {
                return this.#balance
            }
        }
    }

    toString() {
        return `#${this.#accountNumber} ${this.#ownerName} (${this.#balance})`;
    }

    toJSON() {
        return {
            accountNumber: this.#accountNumber,
            ownerName: this.#ownerName,
            balance: this.#balance
        };
    }
}