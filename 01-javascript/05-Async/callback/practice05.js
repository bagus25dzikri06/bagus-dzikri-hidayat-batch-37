import {employees,departments} from '../data.js'

const getEmployee = (id, cb) => {
    setTimeout(() => {
        const emp = employees.find((e) => e.id === id);
        emp ? cb(null, emp) : cb(new Error(`Karyawan ${id} tidak ditemukan`));
    }, 300);
}

const getDepartment = (id, cb) => {
    setTimeout(() => {
        const dept = departments.find((d) => d.id === id);
        dept ? cb(null, dept) : cb(new Error(`Departemen ${id} tidak ditemukan`));
    }, 300);
}

const calculateSalary = (emp, cb) => {
    setTimeout(() => {
        const deduction = emp.salary * 0.05; // potongan 5% 
        cb(null, emp.salary - deduction);
    }, 300);
}

// kita rakit disini:
getEmployee(3, (err, emp) => {
    if (err) return console.error('Gagal ambil karyawan:', err.message);
    getDepartment(emp.departmentId, (err, dept) => {
        if (err) return console.error('Gagal ambil departemen:', err.message);
        getEmployee(emp.managerId, (err, manager) => {
        if (err) return console.error('Gagal ambil manager:', err.message);
            calculateSalary(emp, (err, net) => {
            if (err) return console.error('Gagal hitung gaji:', err.message);
                console.log(`${emp.name} | ${dept.name} | Manager: ${manager.name} | Net: ${net}`);
            });
        });
    });
});