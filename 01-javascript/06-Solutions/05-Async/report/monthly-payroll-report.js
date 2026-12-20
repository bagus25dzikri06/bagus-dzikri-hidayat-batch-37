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
        Payroll: result.totalPayroll
    });

    console.log("\nDETAIL PAYROLL EMPLOYEE");

    console.table(
        result.results.map(r => ({
            Employee: r.employeeName,
            Salary: r.basicSalary,
            BusinessTrip: r.trip,
            Medical: r.medical,
            AttendanceDeduction: r.attendanceDeduction,
            BPJS: r.BPJS,
            PPH: r.PPH,
            TakeHomePay: r.netSalary
        }))
    );
}