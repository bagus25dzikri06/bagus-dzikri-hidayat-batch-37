import { 
    employees, 
    attendances,
    businessTrips,
    medicalClaims,
    medicalPolicy,
    taxProfiles,
    taxBrackets,
    ptkpTable
} from "./data.js";

let totalEmployee = 0,
totalBasicSalary = 0,
totalBusinessTrip = 0,
totalMedical = 0,
totalAttendanceDeduction = 0,
totalBPJS = 0,
totalPPH = 0

const generatePayroll = (monthYear) => {
    return new Promise((resolve, reject) => {
        setTimeout(() => {
            if (attendances.some(a => a.period === monthYear) === false) {
                return reject(
                    new Error('Month and year not found')
                )
            }

            attendances.filter((a) => a.period === monthYear).forEach((a) => {
                employees.forEach((e) => {
                    if (a.employeeId === e.id) {
                        totalEmployee += 1
                    }
                    totalBasicSalary += e.salary
                    totalAttendanceDeduction += ((a.alpha / a.hariKerja) * e.salary)
                    totalBPJS += (medicalPolicy.bpjsKesehatanRate * e.salary)
                    if (totalBPJS < medicalPolicy.bpjsKesehatanMaxBase) {
                        return totalBPJS
                    } else {
                        totalBPJS = medicalPolicy.bpjsKesehatanMaxBase
                    }
                })

                businessTrips.forEach((trip) => {
                    if (
                        (
                            a.period.split('-')[0] === trip.startDate.split ('-')[0]
                            &&
                            a.period.split('-')[1] === trip.startDate.split ('-')[1]
                        )
                        &&
                        (
                            a.period.split('-')[0] === trip.endDate.split ('-')[0]
                            &&
                            a.period.split('-')[1] === trip.endDate.split ('-')[1]
                        )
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
                        medClaim.employeeId === a.employeeId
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

                        if (0.05 * totalPPH < 6000000) {
                            totalPPH -= (0.05 * totalPPH)
                        } else {
                            totalPPH -= 6000000
                        }

                        if (e.ptkpStatus === 'TK/0') {
                            totalPPH -= ptkpTable["TK/0"]
                        } else if (e.ptkpStatus === 'K/0') {
                            totalPPH -= ptkpTable["K/0"]
                        } else if (e.ptkpStatus === 'K/1') {
                            totalPPH -= ptkpTable["K/1"]
                        } else if (e.ptkpStatus === 'K/2') {
                            totalPPH -= ptkpTable["K/2"]
                        } else {
                            totalPPH -= ptkpTable["K/3"]
                        }

                        if (totalPPH <= 0) {
                            totalPPH
                        } else if (totalPPH <= taxBrackets[0].upTo) {
                            totalPPH -= (totalPPH * taxBrackets[0].rate)
                        } else if (totalPPH <= taxBrackets[1].upTo) {
                            totalPPH -= (
                                (taxBrackets[0].upTo * taxBrackets[0].rate)
                                +
                                ((totalPPH - taxBrackets[0].upTo) * taxBrackets[1].rate)
                            )
                        } else if (totalPPH <= taxBrackets[2].upTo) {
                            totalPPH -= (
                                (taxBrackets[0].upTo * taxBrackets[0].rate)
                                +
                                (taxBrackets[1].upTo * taxBrackets[1].rate)
                                +
                                ((totalPPH - taxBrackets[1].upTo) * taxBrackets[2].rate)
                            )
                        } else if (totalPPH <= taxBrackets[3].upTo) {
                            totalPPH -= (
                                (taxBrackets[0].upTo * taxBrackets[0].rate)
                                +
                                (taxBrackets[1].upTo * taxBrackets[1].rate)
                                +
                                (taxBrackets[2].upTo * taxBrackets[2].rate)
                                +
                                ((totalPPH - taxBrackets[2].upTo) * taxBrackets[3].rate)
                            )
                        } else {
                            totalPPH -= (
                                (taxBrackets[0].upTo * taxBrackets[0].rate)
                                +
                                (taxBrackets[1].upTo * taxBrackets[1].rate)
                                +
                                (taxBrackets[2].upTo * taxBrackets[2].rate)
                                +
                                (taxBrackets[3].upTo * taxBrackets[3].rate)
                                +
                                ((totalPPH - taxBrackets[3].upTo) * taxBrackets[4].rate)
                            )
                        }

                        if (e.hasNpwp = true) {
                            totalPPH /= 12
                        } else {
                            totalPPH *= 0.1
                        }
                    }
                })
            })

            resolve(
                {
                    period: monthYear,
                    totalEmployee,
                    totalBasicSalary: Math.floor(totalBasicSalary),
                    totalBusinessTrip: Math.floor(totalBusinessTrip),
                    totalMedical: Math.floor(totalMedical),
                    totalAttendanceDeduction: Math.floor(totalAttendanceDeduction),
                    totalBPJS: Math.floor(totalBPJS),
                    totalPPH: Math.floor(totalPPH),
                    totalPayroll: Math.floor(totalBasicSalary + totalBusinessTrip - (
                        totalMedical + totalAttendanceDeduction + totalBPJS + totalPPH
                    ))
                }
            )
        }, 1000);
    });
}

const generatePayrollSummary = async () => {
    try {
        let summary = await generatePayroll('2026-11')
        console.log(summary);
    } catch (err) {
        console.error('ERROR:', err.message);
    }
}

/*const generatePayrollSummary = () => {
    Promise.all([
        generatePayroll('2026-11'),
        generatePayroll('2025-11')
    ]).then((hasil) =>{
        console.log(hasil)
    })
    .catch((err) =>{
        console.log(err)
    });
}*/

generatePayrollSummary()