import {employees} from '../data.js'

const getEmployee = (id, callback) => {
    console.log(`Cari employee ${id}...`);
    setTimeout(() => { // simulasikan query database (300ms)
        const emp = employees.find((e) => e.id === id);
        if (!emp){
            return callback(new Error(`EmployeeId ${id} not found`))
        }
        callback(null,emp);
    }, 300);
}

/*getEmployee(99,(err,emp)=>{
    if (err){
        console.error('Failed',err.message);
        return;
    }
    console.log('Found it',emp.name``)
})*/

const handleEmployee = (err, emp) => {
    if (err) {
        console.error('Failed', err.message);
        return;
    }
    console.log('Found it', emp.name);
}

getEmployee(99, handleEmployee)