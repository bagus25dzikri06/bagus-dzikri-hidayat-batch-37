import { employees } from "../data.js";

//1.declare function
const getEmployee = (id, callback) => {
    console.log(`Cari employee ${id}...`);
    setTimeout(() => { // simulasikan query database (300ms)
        const emp = employees.find((e) => e.id === id);
        callback(emp); // panggil callback setelah data ready, ini callback dalam callback
    }, 300);
}
//2. call function
/*getEmployee(3, (emp) => {
    console.log('Found:', emp.name);
});*/

const callEmp = (emp) => {
    console.log('Found',emp.name)
}

// baru kita call callback
getEmployee(3, callEmp);
console.log('Line code ini jalan duluan, tidak menunggu getEmployee');