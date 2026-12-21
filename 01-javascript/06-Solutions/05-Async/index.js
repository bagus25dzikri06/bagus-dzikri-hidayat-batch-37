import { generatePayrollSummary } from "./services/payroll.service.js";
import { printMonthlyPayrollReport } from "./report/monthly-payroll-report.js";
import { generateEmployeeData } from "./services/employee-data.service.js";
import { printEmployeeDataReport } from "./report/employee-data-report.js";
import { generateEmployeeSalarySlip } from "./services/salary-slip.service.js";
import { printMonthlySalarySlipReport } from "./report/monthly-salary-slip-report.js";

(async () => {
    try {
        const result = await generatePayrollSummary("2026-11");
        
        printMonthlyPayrollReport(result);

    } catch (error) {
        console.error(error.message);
    }
})();

(async () => {
    try {
        const result = await generateEmployeeData(2);
        
        printEmployeeDataReport(result);

    } catch (error) {
        console.error(error.message);
    }
})();

(async () => {
    try {
        const result = await generateEmployeeSalarySlip(2);
        
        printMonthlySalarySlipReport(result);

    } catch (error) {
        console.error(error.message);
    }
})();