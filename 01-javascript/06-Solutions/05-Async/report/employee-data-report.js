export const printEmployeeDataReport = (result) => {
    console.log("\nEMPLOYEE DATA SUMMARY");

    console.table({
        EmployeeID: result.employeeId,
        EmployeeName: result.employeeName,
        Department: result.department,
        EmployeeManager: result.employeeManager,
        BasicSalary: result.basicSalary,
        BusinessTrip: result.businessTrip,
        MedicalReimbursement: result.medicalReimbursement,
        PPh21: result.PPh21,
        TakeHomePay: result.takeHomePay
    });
}