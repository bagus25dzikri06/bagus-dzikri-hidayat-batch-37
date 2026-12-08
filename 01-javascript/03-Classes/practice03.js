import Employee from "./practice02.js"
import { Manager, Department } from "./practice02.js"

const emp3 = new Employee({
    employeeId: 101,
    lastName: 'Erin',
    firstName: 'Kang',
    salary: 2000,
    employmentStatus: 'ACTIVE'
}),
empEmpty = new Employee({
    lastName: 'Nadya',
    salary: 3000
})

emp3.salary = 500000

console.log(emp3)
console.log(emp3.toJson())
console.log(empEmpty)

const eka = new Manager({
    lastName: 'Nugraha',
    firstName: 'Eka',
    salary: 300,
    employmentStatus: 'ACTIVE'
})

eka.addMemberTeam(emp3)

console.log(eka.fullName())
console.log(eka.toJson())

const department = new Department({
    departmentId: 1,
    departmentName: 'IT',
    employees: [emp3, eka]
})

console.log(department)