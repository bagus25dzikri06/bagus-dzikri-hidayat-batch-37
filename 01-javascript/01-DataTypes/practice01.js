const firstName = 'Elen',
salary = 15000000,
isActive = true,
managerId = null
let phoneNumber = '081378171'
salaryA = 10000,
salaryB = salaryA,
salaryB = 150000

console.log(`Salary A: ${salaryA}`)
console.log(`Salary B: ${salaryB}`)

console.log(null === undefined)
console.log(null == undefined)
console.log('' === null)
console.log(0 === null)
console.log(Boolean('true'), Boolean('benar'), Boolean(0), Boolean(undefined))

console.log(0.1 + 0.2)
console.log(0.1 + 0.2 === 0.3)
console.log(Math.round((0.1 + 0.2) * 100) / 100)

const a = 0.1 + 0.2, b = 0.3
console.log(Math.abs(a - b) < Number.EPSILON)