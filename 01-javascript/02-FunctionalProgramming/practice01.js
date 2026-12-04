const GENDER = ['M', 'F'],
MARITAL_STATUS = ['MARRIED', 'DIVORCE', 'SINGLE']

let customers = [], nextId = 1

const insertCustomer = (input) => {
    const {
        firstName = null,
        lastName,
        email,
        phoneNumber = null,
        creditLimit,
        dateOfBirth,
        gender = 'M',
        maritalStatus = 'MARRIED',
        createdAt = new Date(),
        updatedAt = new Date() 
    } = input;
    // CONSTRAINT NOT NULL
    if (!lastName) throw new Error('last_name tidak boleh null');
    if (!email) throw new Error('email tidak boleh null');
    //CONSTRAINT UNIQUE
    if (customers.some((e) => e.email === email))
    throw new Error(`email ${email} already exist`);
    //CONSTRAINT CHECK
    if (typeof creditLimit != 'number' || creditLimit <= 0)
    throw new Error('credit limit harus > 0 dan bertipe number')
    if (creditLimit >= 1000000000)
    throw new Error(`credit limit melebih NUMERIC(8,2) (numeric overflow)`)
    if (!GENDER.includes(gender))
    throw new Error(`gender tidak valid ${gender}, hanya [F=female] atau
    [M=male]`)
    if (!MARITAL_STATUS.includes(maritalStatus))
    throw new Error(`marital_status tidak valid ${maritalStatus}`)
    const age = new Date().getFullYear() - dateOfBirth.getFullYear()
    if (age < 17)
    throw new Error('customer under age not allowed')
    const now = new Date();
    const row = {
        customerId: nextId++,
        firstName,
        lastName,
        email,
        phoneNumber,
        creditLimit,
        dateOfBirth,
        gender,
        maritalStatus,
        createdAt: now,
        updatedAt: now
    }
    customers.push(row);
    return row;
}

try {
    insertCustomer({
        firstName: 'kang',
        lastName: 'dian',
        email: 'dian@code.id',
        phoneNumber: null,
        creditLimit: 1_000_000,
        dateOfBirth: new Date('1994-10-25'),
        gender: 'M',
        maritalStatus: 'MARRIED'
    });
    insertCustomer({
        firstName: 'rini',
        lastName: 'marlina',
        email: 'rini@code.id',
        phoneNumber: null,
        creditLimit: 100_000,
        dateOfBirth: new Date('1994-02-14'),
        gender: 'F',
        maritalStatus: 'MARRIED'
    });
    insertCustomer({
        firstName: null,
        lastName: 'widy',
        email: 'widy@code.id',
        phoneNumber: null,
        creditLimit: 100_000_000,
        dateOfBirth: new Date('1999-09-27'),
        gender: 'F',
        maritalStatus: 'SINGLE'
    });
} catch (err) {
    console.log(err.message)
}
console.log(customers)
console.log('-'.repeat(50))

//gunakan map untuk memilih attributes 
const cust1 = customers.map((e)=> ({
 fullName: `${e.firstName ?? ''} ${e.lastName}`.trim(),
 email: e.email,
 creditLimit: e.creditLimit
}))
console.log(cust1)
console.log('-'.repeat(50))

const creditLimit = customers.filter((e) => e.creditLimit > 10000 &&
e.gender==='F')
console.log(creditLimit)
console.log('-'.repeat(50))

const phoneNull = customers.filter((e)=> e.phoneNumber === null)
console.log(phoneNull)
console.log('-'.repeat(50))

const searchFirstName= (nama)=> customers.filter((e)=>
e.firstName?.toLowerCase().includes(nama.toLowerCase()));
console.log(searchFirstName('rini').map((e)=> e.firstName));
console.log(searchFirstName('rini'));
console.log(searchFirstName('dian').map((e)=> e.firstName));
console.log(searchFirstName('dian'));
console.log('-'.repeat(50))

const searchLastName= (nama)=> customers.filter((e)=>
e.lastName?.toLowerCase().startsWith(nama.toLowerCase()));
console.log(searchLastName('marlina'));
console.log('-'.repeat(50))

const searchIdem= (nama)=> customers.filter((e)=> e.lastName===nama);
console.log(searchIdem('marlina'))
console.log('-'.repeat(50))

const customerSortBy = customers.toSorted((a,b) => b.creditLimit -
a.creditLimit || a|| a.last_name.localeCompare(b.last_name));
console.table(customerSortBy,['lastName','creditLimit'])
console.log('-'.repeat(50))

const maxCredit = Math.max(...customers.map((e)=> e.creditLimit));
console.log(maxCredit)
console.log('-'.repeat(50))