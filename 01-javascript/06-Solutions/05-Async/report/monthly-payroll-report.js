export const printMonthlyPayrollReport = (result) => {
    console.log("\nPAYROLL SUMMARY");

    console.table({
        Period: result.period,
        TotalEmployee: result.totalEmployee,
        BasicSalary: result.totalBasicSalary,
        BusinessTrip: result.totalBusinessTrip,
        Medical: result.totalMedical,
        AttendanceDeduction: result.totalAttendanceDeduction,
        BPJS: result.totalBPJS,
        PPH: result.totalPPH,
        Payroll: result.totalPayroll,
    });
}