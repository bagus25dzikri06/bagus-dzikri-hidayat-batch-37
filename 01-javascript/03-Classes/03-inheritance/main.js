import Employee from "./employee.js";
import Manager from "./manager.js";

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

const mgr1 = new Manager({
    firstName: 'Rina',
    lastName: 'Wijaya',
    email: 'rina@code.id',
    hireDate: new Date('2022-02-01'),
    jobId: 10,
    departmentId: 10,
    salary: 250000
});

mgr1.addTeams(emp1,emp2,emp3)
console.log(mgr1.toString());
console.log(mgr1.toJSON())