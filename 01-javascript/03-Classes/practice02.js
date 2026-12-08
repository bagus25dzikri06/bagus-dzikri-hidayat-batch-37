export default class Employee { 
    static STATUS = ['ACTIVE','ON_LEAVE'];
    static TYPES = ['PERMANENT', 'CONTRACT', 'INTERN', 'PROBATION'];
    static MAX_SALARY = 1000000;

    static #nextId = 1
    #salary = 0

    constructor({
        employeeId,
        firstName,lastName,email,phoneNumber=null,
        hireDate,jobId,salary,
        managerId=null,departmentId=null,
        employmentStatus = 'ACTIVE',
        employmentType='PERMANENT',
        terminationDate = null
    } = {} ){

        if (!lastName) throw new TypeError('LastName wajib diisi');
        if (!Employee.STATUS.includes(employmentStatus)) 
            throw new TypeError(`Employment status tidak valid: ${employmentStatus}`);
        if (employeeId === null) {
            employeeId = Employee.#nextId++
        } else {
            Employee.#nextId = employeeId++
        }

        this.salary = salary;

        this.employeeId = employeeId;
        this.firstName = firstName;
        this.lastName= lastName;
        this.email = email;
        this.phoneNumber = phoneNumber;
        this.hireDate = hireDate;
        this.jobId = jobId;
        this.managerId = managerId;
        this.departmentId=departmentId;
        this.employmentStatus=employmentStatus;
        this.employmentType=employmentType;
        this.terminationDate = terminationDate;    
    }

    fullName(){
        return `${this.firstName} ${this.lastName}`.trim();
    }

    get salary() {
        return this.#salary
    }
    set salary(value) {
        if (value >= Employee.MAX_SALARY) {
            throw new TypeError('Salary melebihi NUMERIC(8,2)')
        }
        this.#salary = Math.round(value * 100) / 100
    }

    toJson() {
        return {
            employeeId: this.employeeId,
            salary: this.salary
        }
    }
}

export class Manager extends Employee {
    #teams = []

    //Cara pertama
    /*constructor({employeeId, firstName, lastName, salary, bonus} = {}) {
        super(employeeId, firstName, lastName, salary)
        this.bonus = bonus
    }*/

    //Cara kedua
    constructor(props = {}){
        super(props);
        this.bonus = this.bonus
    }

    addMemberTeam(emp) {
        if (!(emp instanceof Employee)) {
            throw new TypeError('Bawahan harus berupa Employee')
        }
        if (this.employeeId === emp.employeeId) {
            throw new TypeError('Employee tidak bisa menjadi Manager untuk timnya sendiri')
        }

        emp.managerId === this.employeeId
        this.#teams.push(emp)
    }

    get teams() {
        return [...this.#teams]
    }

    toJson() {
        return {
            teams: this.#teams
        }
    }
}

export class Department {
    constructor({departmentId, departmentName, employees = []} = {}) {
        this.departmentId = departmentId
        this.departmentName = departmentName

        this.employees = employees.map(
            employee => employee instanceof Employee 
            ? employee
            :new Employee(employee)
        )
    }
}