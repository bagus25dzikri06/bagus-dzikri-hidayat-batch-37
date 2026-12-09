export default class BasePerson {
    constructor({
        firstName = null,
        lastName,
        email,
        phoneNumber = null,
    } = {}) {
        if (new.target === BasePerson) {
            throw new TypeError('BasePerson adalah abstract class dan tidak bisa diinstansiasi langsung');
        }
        if (!lastName) {
            throw new TypeError('lastName wajib diisi (NOT NULL)');
        }
        if (!email) {
            throw new TypeError('email wajib diisi (NOT NULL)');
        }

        this.firstName = firstName;
        this.lastName = lastName;
        this.email = email;
        this.phoneNumber = phoneNumber;

        const now = new Date();
        this.created_at = now;
        this.updated_at = now;
    }

    get fullName() {
        return `${this.firstName ?? ''} ${this.lastName}`.trim();
    }

    toJSON() {
        throw new Error('Method toJSON() wajib diimplementasikan oleh subclass');
    }
}