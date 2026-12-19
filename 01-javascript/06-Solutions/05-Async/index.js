import { generatePayroll } from "./services/payroll.service.js";
import { printMonthlyPayrollReport } from "./report/monthly-payroll-report.js";

(async () => {
    try {
        const result = await generatePayroll("2026-11");
        
        printMonthlyPayrollReport(result);

    } catch (error) {
        console.error(error.message);
    }
})();