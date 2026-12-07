const EMPLOYMENT_STATUS = ['ACTIVE', 'ON_LEAVE', 'SUSPENDED', 'RESIGNED', 'TERMINATED'],
EMPLOYMENT_TYPE = ['PERMANENT', 'CONTRACT', 'INTERN', 'PROBATION']

let employees = [], nextId = 1, totalSalary = 0

// SELECT to_jsonb(e) - 'employee_id' AS employee_data FROM hr.employees e;
const insertEmployee = (input) => {
    const {
        email,
        job_id,
        salary,
        hire_date,
        last_name,
        created_at = new Date(),
        first_name,
        manager_id,
        updated_at = new Date(),
        phone_number,
        department_id,
        employment_type = 'PERMANENT',
        termination_date,
        employment_status = 'ACTIVE'
    } = input;
    // CONSTRAINT NOT NULL
    if (!email) throw new Error('email tidak boleh null');
    if (!job_id) throw new Error('job_id tidak boleh null');
    if (!salary) throw new Error('salary tidak boleh null');
    if (!hire_date) throw new Error('email tidak boleh null');
    if (!last_name) throw new Error('last_name tidak boleh null');
    //CONSTRAINT UNIQUE
    if (employees.some((e) => e.email === email))
    throw new Error(`email ${email} already exist`);
    // CONSTRAINT CHECK
    if (Number.parseInt(salary) < 0)
    throw new Error(`salary kurang dari 0`)
    if (!EMPLOYMENT_TYPE.includes(employment_type))
    throw new Error(`employment_type tidak valid ${employment_type}`)
    if (termination_date < hire_date)
    throw new Error(`termination_date should be more than hire_date`)
    if (!EMPLOYMENT_STATUS.includes(employment_status))
    throw new Error(`employment_status tidak valid ${employment_status}`)

    const now = new Date()
    const row = {
        employeeId: '10' + nextId++,
        email,
        job_id,
        salary,
        hire_date,
        last_name,
        created_at: now,
        first_name,
        manager_id,
        updated_at: now,
        phone_number,
        department_id,
        employment_type,
        termination_date,
        employment_status
    }
    employees.push(row);
    return row;
}

try {
    insertEmployee({"email": "steven.king@acme.us", "job_id": 4, "salary": 24000.00, "hire_date": "1987-06-17", "last_name": "King", "created_at": "2026-11-27T13:23:45.678549", "first_name": "Steven", "manager_id": null, "updated_at": "2026-11-27T13:23:45.678549", "phone_number": "515.123.4567", "department_id": 9, "employment_type": "PERMANENT", "termination_date": null, "employment_status": "ACTIVE"})
    insertEmployee({"email": "neena.kochhar@acme.us", "job_id": 5, "salary": 17000.00, "hire_date": "1989-09-21", "last_name": "Kochhar", "created_at": "2026-11-27T13:23:45.678549", "first_name": "Neena", "manager_id": 100, "updated_at": "2026-11-27T13:23:45.678549", "phone_number": "515.123.4568", "department_id": 9, "employment_type": "PERMANENT", "termination_date": null, "employment_status": "ACTIVE"})
    insertEmployee({"email": "lex.de haan@acme.us", "job_id": 5, "salary": 17000.00, "hire_date": "1993-01-13", "last_name": "De Haan", "created_at": "2026-11-27T13:23:45.678549", "first_name": "Lex", "manager_id": 100, "updated_at": "2026-11-27T13:23:45.678549", "phone_number": "515.123.4569", "department_id": 9, "employment_type": "PERMANENT", "termination_date": null, "employment_status": "ACTIVE"})
    insertEmployee({"email": "alexander.hunold@acme.us", "job_id": 9, "salary": 9000.00, "hire_date": "1990-01-03", "last_name": "Hunold", "created_at": "2026-11-27T13:23:45.678549", "first_name": "Alexander", "manager_id": 102, "updated_at": "2026-11-27T13:23:45.678549", "phone_number": "590.423.4567", "department_id": 6, "employment_type": "PERMANENT", "termination_date": null, "employment_status": "ACTIVE"})
    insertEmployee({"email": "bruce.ernst@acme.us", "job_id": 9, "salary": 6000.00, "hire_date": "1991-05-21", "last_name": "Ernst", "created_at": "2026-11-27T13:23:45.678549", "first_name": "Bruce", "manager_id": 103, "updated_at": "2026-11-27T13:23:45.678549", "phone_number": "590.423.4568", "department_id": 6, "employment_type": "PERMANENT", "termination_date": null, "employment_status": "ACTIVE"})
    insertEmployee({"email": "david.austin@acme.us", "job_id": 9, "salary": 4800.00, "hire_date": "1997-06-25", "last_name": "Austin", "created_at": "2026-11-27T13:23:45.678549", "first_name": "David", "manager_id": 103, "updated_at": "2026-11-27T13:23:45.678549", "phone_number": "590.423.4569", "department_id": 6, "employment_type": "PERMANENT", "termination_date": null, "employment_status": "ACTIVE"})
    insertEmployee({"email": "valli.pataballa@acme.us", "job_id": 9, "salary": 4800.00, "hire_date": "1998-02-05", "last_name": "Pataballa", "created_at": "2026-11-27T13:23:45.678549", "first_name": "Valli", "manager_id": 103, "updated_at": "2026-11-27T13:23:45.678549", "phone_number": "590.423.4560", "department_id": 6, "employment_type": "PERMANENT", "termination_date": null, "employment_status": "ACTIVE"})
    insertEmployee({"email": "diana.lorentz@acme.us", "job_id": 9, "salary": 4200.00, "hire_date": "1999-02-07", "last_name": "Lorentz", "created_at": "2026-11-27T13:23:45.678549", "first_name": "Diana", "manager_id": 103, "updated_at": "2026-11-27T13:23:45.678549", "phone_number": "590.423.5567", "department_id": 6, "employment_type": "PERMANENT", "termination_date": null, "employment_status": "ACTIVE"})
    insertEmployee({"email": "nancy.greenberg@acme.us", "job_id": 7, "salary": 12000.00, "hire_date": "1994-08-17", "last_name": "Greenberg", "created_at": "2026-11-27T13:23:45.678549", "first_name": "Nancy", "manager_id": 101, "updated_at": "2026-11-27T13:23:45.678549", "phone_number": "515.124.4569", "department_id": 10, "employment_type": "PERMANENT", "termination_date": null, "employment_status": "ACTIVE"})
    insertEmployee({"email": "daniel.faviet@acme.us", "job_id": 6, "salary": 9000.00, "hire_date": "1994-08-16", "last_name": "Faviet", "created_at": "2026-11-27T13:23:45.678549", "first_name": "Daniel", "manager_id": 108, "updated_at": "2026-11-27T13:23:45.678549", "phone_number": "515.124.4169", "department_id": 10, "employment_type": "PERMANENT", "termination_date": null, "employment_status": "ACTIVE"})
    insertEmployee({"email": "john.chen@acme.us", "job_id": 6, "salary": 8200.00, "hire_date": "1997-09-28", "last_name": "Chen", "created_at": "2026-11-27T13:23:45.678549", "first_name": "John", "manager_id": 108, "updated_at": "2026-11-27T13:23:45.678549", "phone_number": "515.124.4269", "department_id": 10, "employment_type": "PERMANENT", "termination_date": null, "employment_status": "ACTIVE"})
    insertEmployee({"email": "ismael.sciarra@acme.us", "job_id": 6, "salary": 7700.00, "hire_date": "1997-09-30", "last_name": "Sciarra", "created_at": "2026-11-27T13:23:45.678549", "first_name": "Ismael", "manager_id": 108, "updated_at": "2026-11-27T13:23:45.678549", "phone_number": "515.124.4369", "department_id": 10, "employment_type": "PERMANENT", "termination_date": null, "employment_status": "ACTIVE"})
    insertEmployee({"email": "jose manuel.urman@acme.us", "job_id": 6, "salary": 7800.00, "hire_date": "1998-03-07", "last_name": "Urman", "created_at": "2026-11-27T13:23:45.678549", "first_name": "Jose Manuel", "manager_id": 108, "updated_at": "2026-11-27T13:23:45.678549", "phone_number": "515.124.4469", "department_id": 10, "employment_type": "PERMANENT", "termination_date": null, "employment_status": "ACTIVE"})
    insertEmployee({"email": "luis.popp@acme.us", "job_id": 6, "salary": 6900.00, "hire_date": "1999-12-07", "last_name": "Popp", "created_at": "2026-11-27T13:23:45.678549", "first_name": "Luis", "manager_id": 108, "updated_at": "2026-11-27T13:23:45.678549", "phone_number": "515.124.4567", "department_id": 10, "employment_type": "PERMANENT", "termination_date": null, "employment_status": "ACTIVE"})
    insertEmployee({"email": "den.raphaely@acme.us", "job_id": 14, "salary": 11000.00, "hire_date": "1994-12-07", "last_name": "Raphaely", "created_at": "2026-11-27T13:23:45.678549", "first_name": "Den", "manager_id": 100, "updated_at": "2026-11-27T13:23:45.678549", "phone_number": "515.127.4561", "department_id": 3, "employment_type": "PERMANENT", "termination_date": null, "employment_status": "ACTIVE"})
    insertEmployee({"email": "alexander.khoo@acme.us", "job_id": 13, "salary": 3100.00, "hire_date": "1995-05-18", "last_name": "Khoo", "created_at": "2026-11-27T13:23:45.678549", "first_name": "Alexander", "manager_id": 114, "updated_at": "2026-11-27T13:23:45.678549", "phone_number": "515.127.4562", "department_id": 3, "employment_type": "PERMANENT", "termination_date": null, "employment_status": "ACTIVE"})
    insertEmployee({"email": "shelli.baida@acme.us", "job_id": 13, "salary": 2900.00, "hire_date": "1997-12-24", "last_name": "Baida", "created_at": "2026-11-27T13:23:45.678549", "first_name": "Shelli", "manager_id": 114, "updated_at": "2026-11-27T13:23:45.678549", "phone_number": "515.127.4563", "department_id": 3, "employment_type": "PERMANENT", "termination_date": null, "employment_status": "ACTIVE"})
    insertEmployee({"email": "sigal.tobias@acme.us", "job_id": 13, "salary": 2800.00, "hire_date": "1997-07-24", "last_name": "Tobias", "created_at": "2026-11-27T13:23:45.678549", "first_name": "Sigal", "manager_id": 114, "updated_at": "2026-11-27T13:23:45.678549", "phone_number": "515.127.4564", "department_id": 3, "employment_type": "PERMANENT", "termination_date": null, "employment_status": "ACTIVE"})
    insertEmployee({"email": "guy.himuro@acme.us", "job_id": 13, "salary": 2600.00, "hire_date": "1998-11-15", "last_name": "Himuro", "created_at": "2026-11-27T13:23:45.678549", "first_name": "Guy", "manager_id": 114, "updated_at": "2026-11-27T13:23:45.678549", "phone_number": "515.127.4565", "department_id": 3, "employment_type": "PERMANENT", "termination_date": null, "employment_status": "ACTIVE"})
    insertEmployee({"email": "karen.colmenares@acme.us", "job_id": 13, "salary": 2500.00, "hire_date": "1999-08-10", "last_name": "Colmenares", "created_at": "2026-11-27T13:23:45.678549", "first_name": "Karen", "manager_id": 114, "updated_at": "2026-11-27T13:23:45.678549", "phone_number": "515.127.4566", "department_id": 3, "employment_type": "PERMANENT", "termination_date": null, "employment_status": "ACTIVE"})
    insertEmployee({"email": "matthew.weiss@acme.us", "job_id": 19, "salary": 8000.00, "hire_date": "1996-07-18", "last_name": "Weiss", "created_at": "2026-11-27T13:23:45.678549", "first_name": "Matthew", "manager_id": 100, "updated_at": "2026-11-27T13:23:45.678549", "phone_number": "650.123.1234", "department_id": 5, "employment_type": "PERMANENT", "termination_date": null, "employment_status": "ACTIVE"})
    insertEmployee({"email": "adam.fripp@acme.us", "job_id": 19, "salary": 8200.00, "hire_date": "1997-04-10", "last_name": "Fripp", "created_at": "2026-11-27T13:23:45.678549", "first_name": "Adam", "manager_id": 100, "updated_at": "2026-11-27T13:23:45.678549", "phone_number": "650.123.2234", "department_id": 5, "employment_type": "PERMANENT", "termination_date": null, "employment_status": "ACTIVE"})
    insertEmployee({"email": "payam.kaufling@acme.us", "job_id": 19, "salary": 7900.00, "hire_date": "1995-05-01", "last_name": "Kaufling", "created_at": "2026-11-27T13:23:45.678549", "first_name": "Payam", "manager_id": 100, "updated_at": "2026-11-27T13:23:45.678549", "phone_number": "650.123.3234", "department_id": 5, "employment_type": "PERMANENT", "termination_date": null, "employment_status": "ACTIVE"})
    insertEmployee({"email": "shanta.vollman@acme.us", "job_id": 19, "salary": 6500.00, "hire_date": "1997-10-10", "last_name": "Vollman", "created_at": "2026-11-27T13:23:45.678549", "first_name": "Shanta", "manager_id": 100, "updated_at": "2026-11-27T13:23:45.678549", "phone_number": "650.123.4234", "department_id": 5, "employment_type": "PERMANENT", "termination_date": null, "employment_status": "ACTIVE"})
    insertEmployee({"email": "irene.mikkilineni@acme.us", "job_id": 18, "salary": 2700.00, "hire_date": "1998-09-28", "last_name": "Mikkilineni", "created_at": "2026-11-27T13:23:45.678549", "first_name": "Irene", "manager_id": 120, "updated_at": "2026-11-27T13:23:45.678549", "phone_number": "650.124.1224", "department_id": 5, "employment_type": "PERMANENT", "termination_date": null, "employment_status": "ACTIVE"})
    insertEmployee({"email": "john.russell@acme.us", "job_id": 15, "salary": 14000.00, "hire_date": "1996-10-01", "last_name": "Russell", "created_at": "2026-11-27T13:23:45.678549", "first_name": "John", "manager_id": 100, "updated_at": "2026-11-27T13:23:45.678549", "phone_number": null, "department_id": 8, "employment_type": "PERMANENT", "termination_date": null, "employment_status": "ACTIVE"})
    insertEmployee({"email": "karen.partners@acme.us", "job_id": 15, "salary": 13500.00, "hire_date": "1997-01-05", "last_name": "Partners", "created_at": "2026-11-27T13:23:45.678549", "first_name": "Karen", "manager_id": 100, "updated_at": "2026-11-27T13:23:45.678549", "phone_number": null, "department_id": 8, "employment_type": "PERMANENT", "termination_date": null, "employment_status": "ACTIVE"})
    insertEmployee({"email": "jonathon.taylor@acme.us", "job_id": 16, "salary": 8600.00, "hire_date": "1998-03-24", "last_name": "Taylor", "created_at": "2026-11-27T13:23:45.678549", "first_name": "Jonathon", "manager_id": 100, "updated_at": "2026-11-27T13:23:45.678549", "phone_number": null, "department_id": 8, "employment_type": "PERMANENT", "termination_date": null, "employment_status": "ACTIVE"})
    insertEmployee({"email": "jack.livingston@acme.us", "job_id": 16, "salary": 8400.00, "hire_date": "1998-04-23", "last_name": "Livingston", "created_at": "2026-11-27T13:23:45.678549", "first_name": "Jack", "manager_id": 100, "updated_at": "2026-11-27T13:23:45.678549", "phone_number": null, "department_id": 8, "employment_type": "PERMANENT", "termination_date": null, "employment_status": "ACTIVE"})
    insertEmployee({"email": "kimberely.grant@acme.us", "job_id": 16, "salary": 7000.00, "hire_date": "1999-05-24", "last_name": "Grant", "created_at": "2026-11-27T13:23:45.678549", "first_name": "Kimberely", "manager_id": 100, "updated_at": "2026-11-27T13:23:45.678549", "phone_number": null, "department_id": 8, "employment_type": "PERMANENT", "termination_date": null, "employment_status": "ACTIVE"})
    insertEmployee({"email": "charles.johnson@acme.us", "job_id": 16, "salary": 6200.00, "hire_date": "2000-01-04", "last_name": "Johnson", "created_at": "2026-11-27T13:23:45.678549", "first_name": "Charles", "manager_id": 100, "updated_at": "2026-11-27T13:23:45.678549", "phone_number": null, "department_id": 8, "employment_type": "PERMANENT", "termination_date": null, "employment_status": "ACTIVE"})
    insertEmployee({"email": "sarah.bell@acme.us", "job_id": 17, "salary": 4000.00, "hire_date": "1996-02-04", "last_name": "Bell", "created_at": "2026-11-27T13:23:45.678549", "first_name": "Sarah", "manager_id": 123, "updated_at": "2026-11-27T13:23:45.678549", "phone_number": "650.501.1876", "department_id": 5, "employment_type": "PERMANENT", "termination_date": null, "employment_status": "ACTIVE"})
    insertEmployee({"email": "britney.everett@acme.us", "job_id": 17, "salary": 3900.00, "hire_date": "1997-03-03", "last_name": "Everett", "created_at": "2026-11-27T13:23:45.678549", "first_name": "Britney", "manager_id": 123, "updated_at": "2026-11-27T13:23:45.678549", "phone_number": "650.501.2876", "department_id": 5, "employment_type": "PERMANENT", "termination_date": null, "employment_status": "ACTIVE"})
    insertEmployee({"email": "jennifer.whalen@acme.us", "job_id": 3, "salary": 4400.00, "hire_date": "1987-09-17", "last_name": "Whalen", "created_at": "2026-11-27T13:23:45.678549", "first_name": "Jennifer", "manager_id": 101, "updated_at": "2026-11-27T13:23:45.678549", "phone_number": "515.123.4444", "department_id": 1, "employment_type": "PERMANENT", "termination_date": null, "employment_status": "ACTIVE"})
    insertEmployee({"email": "michael.hartstein@acme.us", "job_id": 10, "salary": 13000.00, "hire_date": "1996-02-17", "last_name": "Hartstein", "created_at": "2026-11-27T13:23:45.678549", "first_name": "Michael", "manager_id": 100, "updated_at": "2026-11-27T13:23:45.678549", "phone_number": "515.123.5555", "department_id": 2, "employment_type": "PERMANENT", "termination_date": null, "employment_status": "ACTIVE"})
    insertEmployee({"email": "pat.fay@acme.us", "job_id": 11, "salary": 6000.00, "hire_date": "1997-08-17", "last_name": "Fay", "created_at": "2026-11-27T13:23:45.678549", "first_name": "Pat", "manager_id": 201, "updated_at": "2026-11-27T13:23:45.678549", "phone_number": "603.123.6666", "department_id": 2, "employment_type": "PERMANENT", "termination_date": null, "employment_status": "ACTIVE"})
    insertEmployee({"email": "susan.mavris@acme.us", "job_id": 8, "salary": 6500.00, "hire_date": "1994-06-07", "last_name": "Mavris", "created_at": "2026-11-27T13:23:45.678549", "first_name": "Susan", "manager_id": 101, "updated_at": "2026-11-27T13:23:45.678549", "phone_number": "515.123.7777", "department_id": 4, "employment_type": "PERMANENT", "termination_date": null, "employment_status": "ACTIVE"})
    insertEmployee({"email": "hermann.baer@acme.us", "job_id": 12, "salary": 10000.00, "hire_date": "1994-06-07", "last_name": "Baer", "created_at": "2026-11-27T13:23:45.678549", "first_name": "Hermann", "manager_id": 101, "updated_at": "2026-11-27T13:23:45.678549", "phone_number": "515.123.8888", "department_id": 7, "employment_type": "PERMANENT", "termination_date": null, "employment_status": "ACTIVE"})
    insertEmployee({"email": "shelley.higgins@acme.us", "job_id": 2, "salary": 12000.00, "hire_date": "1994-06-07", "last_name": "Higgins", "created_at": "2026-11-27T13:23:45.678549", "first_name": "Shelley", "manager_id": 101, "updated_at": "2026-11-27T13:23:45.678549", "phone_number": "515.123.8080", "department_id": 11, "employment_type": "PERMANENT", "termination_date": null, "employment_status": "ACTIVE"})
    insertEmployee({"email": "william.gietz@acme.us", "job_id": 1, "salary": 8300.00, "hire_date": "1994-06-07", "last_name": "Gietz", "created_at": "2026-11-27T13:23:45.678549", "first_name": "William", "manager_id": 205, "updated_at": "2026-11-27T13:23:45.678549", "phone_number": "515.123.8181", "department_id": 11, "employment_type": "PERMANENT", "termination_date": null, "employment_status": "ACTIVE"})
} catch (err) {
    console.log(err.message)
}
console.log(employees)
console.log('-'.repeat(50))

// 1. SELECT first_name || ' ' || last_name AS full_name, email, salary FROM employees;
const emp1 = employees.map((e)=> ({
 full_name: `${e.first_name ?? ''} ${e.last_name}`.trim(),
 email: e.email,
 salary: e.salary
}))
console.log(emp1)
console.log('-'.repeat(50))

// 2. SELECT * FROM employees WHERE salary > 120000;
const salary = employees.filter((e) => e.salary > 120000)
console.log(salary)
console.log('-'.repeat(50))

// 3. SELECT * FROM employees
// WHERE department_id = 2 AND employment_status = 'ACTIVE' AND salary BETWEEN 140000 AND 160000;
const activeEmployees = employees.filter((e) => e.department_id === 2
&& e.employment_status === 'ACTIVE'
&& e.salary > 140000
&& e.salary < 160000)
console.log(activeEmployees)
console.log('-'.repeat(50))

// 4. SELECT * FROM employees WHERE manager_id IS NULL;
const nonManagerEmployees = employees.filter((e) => e.manager_id === null)
console.log(nonManagerEmployees)
console.log('-'.repeat(50))

// 5. SELECT * FROM employees ORDER BY salary DESC, last_name ASC;
const employeeSortBy = employees.toSorted((a,b) => b.salary -
a.salary || a|| a.last_name.localeCompare(b.last_name));
console.table(employeeSortBy,['last_name','salary'])
console.log('-'.repeat(50))

// 6. SELECT * FROM employees ORDER BY employee_id LIMIT 3 OFFSET 3;
const paginatedEmployeeResult = (limit, offset) => {
    return employees.slice(offset, offset + limit)
}
console.log(paginatedEmployeeResult(3, 3))
console.log('-'.repeat(50))

// 7. SELECT MAX(salary) FROM employees;
// SELECT * FROM employees WHERE salary = (SELECT MAX(salary) FROM employees);
const maxSalary = Math.max(...employees.map((e)=> e.salary));
const empWithMaxSalary = employees.filter((e) => e.salary === maxSalary);
console.log(empWithMaxSalary)
console.log('-'.repeat(50))

// 8. SELECT COUNT(*), SUM(salary), AVG(salary) FROM employees WHERE employment_status = 'ACTIVE';
const totalActiveEmployee = employees.filter((e) => e.employment_status === 'ACTIVE').length
employees.forEach((e) => {
    if (e.employment_status === 'ACTIVE') {
        totalSalary += e.salary
    }
})
const emp2 = {
    total_active_employees: totalActiveEmployee,
    total_salary: totalSalary,
    average_salary: totalSalary / totalActiveEmployee
} 
console.log(emp2)
console.log('-'.repeat(50))