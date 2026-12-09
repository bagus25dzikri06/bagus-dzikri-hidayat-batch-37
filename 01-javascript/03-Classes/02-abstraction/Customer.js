import BasePerson from "./BasePerson";

export default class Customer extends BasePerson {
    static #nextId = 1;
    #customerId;
    #creditLimit;

    static resetSequence(n = 1) {
        if (!Number.isInteger(n) || n < 1) {
            throw new RangeError('Sequence awal harus bilangan bulat >= 1');
        }
        Customer.#nextId = n;
    }

    constructor({
        customerId,
        creditLimit = 0,
        ...personData
    } = {}) {
        super(personData);
        if (customerId == null) {
            customerId = Customer.#nextId++;
        } else {
            Customer.#nextId = Math.max(Customer.#nextId, customerId + 1);
        }
        this.#customerId = customerId;
        this.creditLimit = creditLimit;
    }

    get customerId() {
        return this.#customerId;
    }

    get creditLimit() {
        return this.#creditLimit;
    }

    set creditLimit(value) {
        if (typeof value !== 'number' || Number.isNaN(value) || value < 0) {
            throw new RangeError('creditLimit harus berupa angka >= 0');
        }
        this.#creditLimit = Math.round(value * 100) / 100;
        this.updated_at = new Date();
    }

    hasCreditLimit() {
        return this.#creditLimit > 0;
    }

    toString() {
        return `#${this.#customerId} [Customer] ${this.fullName} (limit: ${this.#creditLimit})`;
    }

    toJSON() {
        return {
            customerId: this.#customerId,
            firstName: this.firstName,
            lastName: this.lastName,
            email: this.email,
            phoneNumber: this.phoneNumber,
            creditLimit: this.#creditLimit,
            hasCreditLimit: this.hasCreditLimit(),
            created_at: this.created_at,
            updated_at: this.updated_at,
        };
    }
}