export const printMonthlySalarySlipReport = (result) => {
    console.log("\nSALARY SLIP");

    console.table({
        BasicSalary: result.basicSalary,
        Alpha: result.alpha,
        AttendanceDeduction: result.attendanceDeduction,
        StatusPTKP: result.statusPTKP,
        NPWP: result.kepemilikanNPWP,
        PTKPTahunan: result.PTKPTahunan
    });
}