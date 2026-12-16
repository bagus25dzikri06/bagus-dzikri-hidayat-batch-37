const employees = [
    { id: 1, name: 'Tom Hanks', departmentId: 3, managerId: null, salary: 21000000 },
    { id: 2, name: 'Winona Ryder', departmentId: 2, managerId: 1, salary: 15850000 },
    { id: 3, name: 'Revalina', departmentId: 4, managerId: 1, salary: 9500000 },
    { id: 4, name: 'Pretty Zinta', departmentId: 5, managerId: 2, salary: 11800000 },
];

const departments = [
    { id: 2, name: 'Engineering' },
    { id: 3, name: 'Sales' },
    { id: 4, name: 'Marketing' },
    { id: 5, name: 'Operations' },
];

// Rekening bank: karyawan id 4 sengaja TIDAK punya rekening
const bankAccounts = [
    { employeeId: 1, bank: 'BCA', accountNo: '1234567890' },
    { employeeId: 2, bank: 'Mandiri', accountNo: '2345678901' },
    { employeeId: 3, bank: 'BNI', accountNo: '3456789012' },
];

// Helper: tunggu sekian milisecond untuk simulasikan query DB / request jaringan yang lambat
const sleep = (ms) => new Promise((resolve) => setTimeout(resolve, ms));
export { employees, departments, bankAccounts, sleep };