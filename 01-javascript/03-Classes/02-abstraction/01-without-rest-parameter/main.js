class BasePerson {
    constructor({ firstName = null, lastName, email, phoneNumber = null } = {}) {
        if (!lastName) throw new TypeError('lastName wajib diisi');
        if (!email) throw new TypeError('email wajib diisi');
        this.firstName = firstName;
        this.lastName = lastName;
        this.email = email;
        this.phoneNumber = phoneNumber;
    }
}

class Customer extends BasePerson {
    constructor({
        firstName,
        lastName,
        email,
        phoneNumber,
        creditLimit = 0,
    } = {}) {
        // Harus deklarasi ulang satu per satu property milik BasePerson
        super({ firstName, lastName, email, phoneNumber });
        this.creditLimit = creditLimit;
    }
}

class Employee extends BasePerson {
    constructor({
        firstName,
        lastName,
        email,
        phoneNumber,
        hireDate,
        salary,
    } = {}) {
        // Duplikasi lagi di tiap subclass
        super({ firstName, lastName, email, phoneNumber });
        this.hireDate = hireDate;
        this.salary = salary;
    }
}