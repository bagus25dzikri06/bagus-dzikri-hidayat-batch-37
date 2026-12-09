import { STATUS, TYPES, MAX_SALARY } from './enum.js';

export default class Employee {
    static #nextId = 1;
    static resetSequence(n = 1) {
        if (!Number.isInteger(n) || n < 1) {
            throw new RangeError('Sequence awal harus bilangan bulat >= 1');
        }
        Employee.#nextId = n;
    }

    #salary;

    constructor({
        employeeId,
        firstName = null,
        lastName,
        email,
        phoneNumber = null,
        hireDate,
        jobId,
        salary,
        managerId = null,
        departmentId = null,
        employmentStatus = 'ACTIVE',
        employmentType = 'PERMANENT',
        terminationDate = null,
    } = {}) {
        // Validasi NOT NULL
        if (!lastName) throw new TypeError('lastName wajib diisi (NOT NULL)');
        if (!email) throw new TypeError('email wajib diisi (NOT NULL)');
        if (!(hireDate instanceof Date) || Number.isNaN(hireDate.getTime()))
        {
            throw new TypeError('hireDate wajib berupa Date yang valid (NOT NULL)');
        }
        if (jobId == null) throw new TypeError('jobId wajib diisi (NOT NULL)');

        // Validasi ENUM & tanggal berhenti
        if (!STATUS.includes(employmentStatus)) {
            throw new RangeError(`employmentStatus tidak valid: ${employmentStatus}`);
        }
        if (!TYPES.includes(employmentType)) {
            throw new RangeError(`employmentType tidak valid: ${employmentType}`);
        }
        if (terminationDate !== null) {
            if (!(terminationDate instanceof Date) || Number.isNaN(terminationDate.getTime())) {
                throw new TypeError('terminationDate harus berupa Date yang valid atau null');
            }
            if (terminationDate < hireDate) {
                throw new RangeError('terminationDate harus >= hireDate');
            }
        }

        // Validasi & set salary via setter
        this.salary = salary;

        // Generate / sinkronkan sequence ID
        if (employeeId == null) {
            employeeId = Employee.#nextId++;
        } else {
            Employee.#nextId = Math.max(Employee.#nextId, employeeId + 1);
        }

        this.employeeId = employeeId;
        this.firstName = firstName;
        this.lastName = lastName;
        this.email = email;
        this.phoneNumber = phoneNumber;
        this.hireDate = hireDate;
        this.jobId = jobId;
        this.managerId = managerId;
        this.departmentId = departmentId;
        this.employmentStatus = employmentStatus;
        this.employmentType = employmentType;
        this.terminationDate = terminationDate;

        const now = new Date();
        this.created_at = now;
        this.updated_at = now;
    }

    get salary() {
        return this.#salary;
    }

    set salary(value) {
        if (typeof value !== 'number' || Number.isNaN(value) || value <= 0) {
            throw new RangeError('salary harus angka > 0 (CHECK ck_employees_salary)');
        }
        if (value >= MAX_SALARY) {
            throw new RangeError('salary melebihi NUMERIC(8,2) (numeric field overflow)');
        }
        this.#salary = Math.round(value * 100) / 100;
        this.updated_at = new Date();
    }

    get fullName() {
        return `${this.firstName ?? ''} ${this.lastName}`.trim();
    }

    isActive() {
        return this.employmentStatus === 'ACTIVE';
    }

    isPayable() {
        return this.employmentStatus === 'ACTIVE' || this.employmentStatus === 'ON_LEAVE';
    }

    changeStatus(status) {
        if (!STATUS.includes(status)) {
            throw new RangeError(`employmentStatus tidak valid: ${status}`);
        }
        this.employmentStatus = status;
        this.updated_at = new Date();
    }

    masaKerja(asOf = new Date()) {
        const end = this.terminationDate ?? asOf;
        let years = end.getUTCFullYear() - this.hireDate.getUTCFullYear();
        const belumUlangTahunKerja =
            end.getUTCMonth() < this.hireDate.getUTCMonth() ||
            (end.getUTCMonth() === this.hireDate.getUTCMonth() &&
            end.getUTCDate() < this.hireDate.getUTCDate());
        if (belumUlangTahunKerja) years--;
        return years;
    }
    
    toString() {
        return `#${this.employeeId} ${this.fullName} (${this.salary})`;
    }

    toJSON() {
        return {
            employeeId: this.employeeId,
            firstName: this.firstName,
            lastName: this.lastName,
            email: this.email,
            phoneNumber: this.phoneNumber,
            hireDate: this.hireDate,
            masaKerja: this.masaKerja(),
            jobId: this.jobId,
            salary: this.salary,
            managerId: this.managerId,
            departmentId: this.departmentId,
            employmentStatus: this.employmentStatus,
            employmentType: this.employmentType,
            terminationDate: this.terminationDate,
            created_at: this.created_at,
            updated_at: this.updated_at,
        };
    }
}