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
        creditLimit = 0,
        ...personData
    } = {}) {
        // Semua field selain creditLimit (termasuk address) otomatis ikut terkirim
        super(personData);
        this.creditLimit = creditLimit;
    }
}

class Employee extends BasePerson {
    constructor({
        hireDate,
        salary,
        ...personData
    } = {}) {
        // Semua field selain hireDate & salary otomatis ikut terkirim
        super(personData);
        this.hireDate = hireDate;
        this.salary = salary;
    }
}