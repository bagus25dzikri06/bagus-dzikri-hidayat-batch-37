const dept1 = {
    deptId: 1,
    deptName: 'Admin'
},
dept2 = structuredClone(dept1),
dept3 = structuredClone(dept2)

dept2.deptId = 2
dept2.deptName = 'Marketing'
dept3.deptId = 3
dept3.deptName = 'Purchasing'

const {deptId, deptName} = dept1
console.log(`${deptId} - ${deptName}`)

const departments = [ dept1, dept2, dept3 ]

departments.forEach((e) => {
    console.log(e)
})