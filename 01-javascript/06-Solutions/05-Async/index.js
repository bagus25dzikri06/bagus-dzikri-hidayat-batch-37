import { generatePayrollSummary } from "./services/payroll.service.js";
import { printMonthlyPayrollReport } from "./report/monthly-payroll-report.js";

(async () => {
    try {
        const result = await generatePayrollSummary("2026-11");
        
        printMonthlyPayrollReport(result);

    } catch (error) {
        console.error(error.message);
    }
})();