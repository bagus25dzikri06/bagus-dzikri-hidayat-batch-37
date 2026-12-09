import Employee from "./Employee.js";
import Manager from "./Manager.js";

const emp1 = new Employee({
    firstName: "Kang",
    lastName: "Dian",
    email: "dian@code.id",
    salary: 100_000,
    hireDate: new Date("2026-12-01"),
    jobId: 1,
    departmentId: 10,
    employmentStatus: "ACTIVE",
    employmentType: "PERMANENT",
}), emp2 = new Employee({
    firstName: "Giezka",
    lastName: "Wulandari",
    email: "giezka@code.id",
    phoneNumber: "081234567890",
    salary: 125_000.5,
    hireDate: new Date("2023-03-15"),
    jobId: 2,
    managerId: 1,
    departmentId: 10,
    employmentStatus: "ACTIVE",
    employmentType: "PERMANENT",
}), emp3 = new Employee({
    firstName: "Eka",
    lastName: "Nugroho",
    email: "eka@code.id",
    salary: 75_000,
    hireDate: new Date("2025-07-01"),
    jobId: 3,
    managerId: 1,
    departmentId: 20,
    employmentStatus: "ON_LEAVE",
    employmentType: "INTERN",
}), emp4 = new Employee({
    firstName: "Nadia",
    lastName: "Kusuma",
    email: "nadia@code.id",
    salary: 90_000,
    hireDate: new Date("2022-01-10"),
    jobId: 2,
    managerId: 1,
    departmentId: 20,
    employmentStatus: "RESIGNED",
    employmentType: "PERMANENT",
    terminationDate: new Date("2025-11-30"),
}), emp5 = new Employee({
    firstName: "Dimas",
    lastName: "Saputra",
    email: "dimas@code.id",
    salary: 80_000,
    hireDate: new Date("2026-08-01"),
    jobId: 4,
    managerId: 2,
    departmentId: 30,
    employmentStatus: "ACTIVE",
    employmentType: "PROBATION",
});

const rosemary = new Manager({
    lastName: 'Ryan',
    firstName: 'Rosemary',
    email: 'rosemary.ryan@example.com',
    salary: 81000,
    hireDate: new Date("2024-03-15"),
    jobId: 4,
    employmentStatus: 'ACTIVE',
    bonus: 30000
}), vanessa = new Employee({
    lastName: 'Simmmons',
    firstName: 'Vanessa',
    email: 'vanessa.simmmons@example.com',
    salary: 61000,
    hireDate: new Date("2025-01-07"),
    jobId: 3,
    employmentStatus: 'ACTIVE'
})

const employees = [emp1, emp2, emp3, emp4, emp5];
console.log(employees.map((emp) => emp.toJSON()));

rosemary.addTeams(vanessa)

console.log(rosemary.toString())
console.log(rosemary.toJSON())