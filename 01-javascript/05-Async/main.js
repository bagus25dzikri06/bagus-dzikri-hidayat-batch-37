import { 
    employees, 
    attendances,
    businessTrips,
    medicalClaims,
    medicalPolicy,
    taxProfiles,
    taxBrackets
} from "./data.js";

let workPeriodData = [],
totalBasicSalary = 0,
totalBusinessTrip = 0,
totalMedical = 0,
totalAttendanceDeduction = 0,
totalBPJS = 0,
totalPPH = 0

attendances.forEach((attendance) => {
    workPeriodData.push(attendance.period)
    employees.forEach((employee) => {
        if (employee.id === attendance.employeeId) {
            totalBasicSalary += employee.salary
            totalAttendanceDeduction += ((attendance.alpha / attendance.hariKerja) * employee.salary)
            totalBPJS += (medicalPolicy.bpjsKesehatanRate * employee.salary)
            if (totalBPJS < medicalPolicy.bpjsKesehatanMaxBase) {
                return totalBPJS
            } else {
                totalBPJS = medicalPolicy.bpjsKesehatanMaxBase
            }
        }
    })
    businessTrips.forEach((trip) => {
        if (
            attendance.period.split('-')[0] === trip.startDate.split ('-')[0]
            &&
            attendance.period.split('-')[1] === trip.startDate.split ('-')[1]
            &&
            trip.status === 'COMPLETED'
        ) {
            const countDays = (startDate, endDate) => {
                const start = new Date(startDate);
                const end = new Date(endDate);

                // Strip time and local timezone offsets by converting to UTC midnight
                const utcStart = Date.UTC(start.getFullYear(), start.getMonth(), start.getDate());
                const utcEnd = Date.UTC(end.getFullYear(), end.getMonth(), end.getDate());

                return Math.round((utcEnd - utcStart) / (1000 * 60 * 60 * 24));
            };

            totalBusinessTrip += (
                (countDays(trip.startDate, trip.endDate) * trip.dailyAllowance)
                + trip.transportCost
                + trip.accommodationCost
            )
        }
    })
    medicalClaims.forEach((medClaim) => {
        if (
            medClaim.employeeId === attendance.employeeId
            &&
            medClaim.status === 'APPROVED'
        ) {
            if (medClaim.type === 'RAWAT_JALAN') {
                if (medClaim.amount < medicalPolicy.caps.RAWAT_JALAN) {
                    totalMedical += medClaim.amount
                } else {
                    totalMedical += medicalPolicy.caps.RAWAT_JALAN
                }
            } else if (medClaim.type === 'RAWAT_INAP') {
                if (medClaim.amount < medicalPolicy.caps.RAWAT_INAP) {
                    totalMedical += medClaim.amount
                } else {
                    totalMedical += medicalPolicy.caps.RAWAT_INAP
                }
            } else {
                if (medClaim.amount < medicalPolicy.caps.KACAMATA) {
                    totalMedical += medClaim.amount
                } else {
                    totalMedical += medicalPolicy.caps.KACAMATA
                }
            }
        }
    })
})

employees.forEach((employee) => {
    taxProfiles.forEach((e) => {
        if (employee.id === e.employeeId) {
            totalPPH += (employee.salary * 12)
            if (totalPPH <= taxBrackets[3].upTo) {
                totalPPH -= (totalPPH * taxBrackets[3].rate)
            } else if (totalPPH <= taxBrackets[2].upTo) {
                totalPPH -= (totalPPH * taxBrackets[2].rate)
            } else if (totalPPH <= taxBrackets[1].upTo) {
                totalPPH -= (totalPPH * taxBrackets[1].rate)
            } else if (totalPPH <= taxBrackets[0].upTo) {
                totalPPH -= (totalPPH * taxBrackets[0].rate)
            } else {
                totalPPH -= (totalPPH * taxBrackets[4].rate)
            } 

            if (totalPPH <= taxBrackets[3].upTo) {
                totalPPH -= (
                    (taxBrackets[0].upTo * taxBrackets[0].rate)
                    +
                    (taxBrackets[1].upTo * taxBrackets[1].rate)
                    +
                    (taxBrackets[2].upTo * taxBrackets[2].rate)
                    +
                    ((totalPPH - taxBrackets[2].upTo) * taxBrackets[3].rate)
                )
            } else if (totalPPH <= taxBrackets[2].upTo) {
                totalPPH -= (
                    (taxBrackets[0].upTo * taxBrackets[0].rate)
                    +
                    (taxBrackets[1].upTo * taxBrackets[1].rate)
                    +
                    ((totalPPH - taxBrackets[1].upTo) * taxBrackets[2].rate)
                )
            } else if (totalPPH <= taxBrackets[1].upTo) {
                totalPPH -= (
                    (taxBrackets[0].upTo * taxBrackets[0].rate)
                    +
                    ((totalPPH - taxBrackets[0].upTo) * taxBrackets[1].rate)
                )
            } else if (totalPPH <= taxBrackets[0].upTo) {
                totalPPH -= (totalPPH * taxBrackets[0].rate)
            } else {
                totalPPH -= (
                    (taxBrackets[0].upTo * taxBrackets[0].rate)
                    +
                    (taxBrackets[1].upTo * taxBrackets[1].rate)
                    +
                    (taxBrackets[2].upTo * taxBrackets[2].rate)
                    +
                    (taxBrackets[2].upTo * taxBrackets[3].rate)
                    +
                    ((totalPPH - taxBrackets[3].upTo) * taxBrackets[4].rate)
                )
            }
        }
    })
})

console.log({
    period: [...new Set(workPeriodData)][0],
    totalEmployee: workPeriodData.length,
    totalBasicSalary,
    totalBusinessTrip,
    totalMedical,
    totalAttendanceDeduction: Math.floor(totalAttendanceDeduction),
    totalBPJS,
    totalPPH: Math.floor(totalPPH)
})