const a = {
    firstName: 'Elen',
    salary: 10000
}, b = a
b.salary = 50000

console.log(a.salary)
console.log(a === b)

for (let i = 0; i < 5; i++) {
    console.log(i)
}

const ori = {
    firstName: 'Elen',
    salary: 10000,
    hireDate: new Date('2026-02-06')
}, copy1 = {...ori}
copy1.salary = 5000
copy1.hireDate.setFullYear(2020)

console.log(ori)
console.log(copy1)

const copy2 = structuredClone(ori)
copy2.firstName = 'Asep'
copy2.salary = 7000
copy2.hireDate.setFullYear(2023)

console.log(copy2)

const copy3 = structuredClone(copy2)
copy3.firstName = 'Budi'
copy3.salary = 10000
copy3.hireDate.setFullYear(2026, 10, 3)

console.log(copy3)