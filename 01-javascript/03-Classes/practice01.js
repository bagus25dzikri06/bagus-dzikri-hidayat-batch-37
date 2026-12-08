let employees = [],
emp1 = {
    firstName: 'King',
    lastName: 'Henry',
    hireDate: '12-12-12',
    salary: -5
}

employees.push(emp1)
console.log(employees)

class Employee {
    constructor(firstName, lastName, salary) {
        this.firstName = firstName
        this.lastName = lastName
        this.salary = salary
    }

    fullName() {
        return `${this.firstName} ${this.lastName}`.trim()
    }
}
const emp2 = new Employee(
    'Kang', 'Dian', 1000
)
console.log(emp2.fullName())

console.log(typeof Employee)
console.log(emp2 instanceof Employee)
console.log(typeof emp2)