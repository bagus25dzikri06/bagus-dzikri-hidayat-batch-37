import { 
    employees, 
    attendances,
    businessTrips,
    medicalClaims,
    medicalPolicy,
    taxProfiles,
    taxBrackets,
    ptkpTable,
    departments,
    sleep
} from "./data.js";

let totalEmployee = 0,
totalAlpha = 0,
totalBasicSalary = 0,
totalBusinessTrip = 0,
totalMedical = 0,
totalAttendanceDeduction = 0,
totalBPJS = 0,
totalPTKP = 0,
totalPPH = 0,
employeeId = 'EMP-00',
employeeDepartmentName = '',
employeeManager = '',
employeePTKPStatus = '',
employeeNPWPOwnership = ''

const countDays = (startDate, endDate) => {
    const start = new Date(startDate);
    const end = new Date(endDate);

    // Strip time and local timezone offsets by converting to UTC midnight
    const utcStart = Date.UTC(start.getFullYear(), start.getMonth(), start.getDate());
    const utcEnd = Date.UTC(end.getFullYear(), end.getMonth(), end.getDate());

    return Math.round((utcEnd - utcStart) / (1000 * 60 * 60 * 24));
};

const calculateBPJS = async (gaji) => {
    await sleep(500)
    totalBPJS += (medicalPolicy.bpjsKesehatanRate * gaji)
    if (totalBPJS < medicalPolicy.bpjsKesehatanMaxBase) {
        return totalBPJS
    } else {
        totalBPJS = medicalPolicy.bpjsKesehatanMaxBase
    }
}

const findEmployee = (employeeId, id) => {
    if (employeeId === id === true) {
        totalEmployee += 1
    }
}

const calculateAbsensi = async (alpha, workday, gaji) => {
    await sleep(500)
    totalAttendanceDeduction += ((alpha / workday) * gaji)
}

const calculateBusinessTrip = async (jumlahHariDinas, uangHarian, transport, akomodasi) => {
    await sleep(700)
    totalBusinessTrip += ((jumlahHariDinas * uangHarian) + transport + akomodasi)
}

const calculateMedical = async (employeeId) => {
    await sleep(600)
    medicalClaims.forEach((m) => {
        if (
            m.employeeId === employeeId
            &&
            m.status === 'APPROVED'
        ) {
            if (m.type === 'RAWAT_JALAN') {
                if (m.amount < medicalPolicy.caps.RAWAT_JALAN) {
                    totalMedical += m.amount
                } else {
                    totalMedical += medicalPolicy.caps.RAWAT_JALAN
                }
            } else if (m.type === 'RAWAT_INAP') {
                if (m.amount < medicalPolicy.caps.RAWAT_INAP) {
                    totalMedical += m.amount
                } else {
                    totalMedical += medicalPolicy.caps.RAWAT_INAP
                }
            } else {
                if (m.amount < medicalPolicy.caps.KACAMATA) {
                    totalMedical += m.amount
                } else {
                    totalMedical += medicalPolicy.caps.KACAMATA
                }
            }
        }
    })
}

const calculateTaxPPH = (gaji) => {
    taxProfiles.forEach((e) => {
        totalPPH += (gaji * 12)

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
    })
}

const generateEmployeeSalarySlip = (employeeId) => {
    return new Promise((resolve, reject) => {
        setTimeout(() => {
            if (employees.some(a => a.id === employeeId) === false) {
                return reject(
                    new Error('Employee salary slip not found')
                )
            }

            employees.filter((a) => a.id === employeeId).forEach((a) => {
                totalBasicSalary += a.salary

                taxProfiles.forEach((t) => {
                    if (t.employeeId === a.id) {
                        employeePTKPStatus = t.ptkpStatus
                        totalPTKP = ptkpTable[employeePTKPStatus]
                        if (t.hasNpwp === true) {
                            employeeNPWPOwnership = 'Ada'
                        } else {
                            employeeNPWPOwnership = 'Tidak Ada'
                        }
                    }
                })

                attendances.forEach((attendance) => {
                    if (attendance.employeeId === a.id) {
                        totalAlpha += attendance.alpha
                        calculateAbsensi(attendance.alpha, attendance.hariKerja, a.salary)
                    }
                })
            })

            resolve(
                {
                    basicSalary: Math.floor(totalBasicSalary),
                    alpha: totalAlpha,
                    attendanceDeduction: Math.floor(totalAttendanceDeduction),
                    statusPTKP: employeePTKPStatus,
                    kepemilikanNPWP: employeeNPWPOwnership,
                    PTKPTahunan: totalPTKP
                }
            )
        }, 1000)
    })
}

const generateEmployeeData = (employeeName) => {
    return new Promise((resolve, reject) => {
        setTimeout(() => {
            if (employees.some(a => a.name === employeeName) === false) {
                return reject(
                    new Error('Employee name not found')
                )
            }

            employees.filter((a) => a.name === employeeName).forEach((a) => {
                totalBasicSalary += a.salary
                calculateMedical(a.id)
                calculateBPJS(a.salary)
                calculateTaxPPH(a.salary)

                employees.forEach((m) => {
                    if (a.managerId === m.id) {
                        employeeManager += m.name
                    }
                })

                taxProfiles.forEach((t) => {
                    if (t.employeeId === a.id) {
                        employeePTKPStatus += t.ptkpStatus
                        totalPTKP += ptkpTable[t.ptkpStatus]
                        if (t.hasNpwp === true) {
                            employeeNPWPOwnership += 'Ada'
                        } else {
                            employeeNPWPOwnership += 'Tidak Ada'
                        }
                    }
                })

                departments.forEach((e) => {
                    if (a.departmentId === e.id) {
                        employeeId += e.id
                        employeeDepartmentName += e.name
                    }
                })

                attendances.forEach((attendance) => {
                    if (attendance.employeeId === a.id) {
                        totalAlpha += attendance.alpha
                        calculateAbsensi(attendance.alpha, attendance.hariKerja, a.salary)
                    }
                })

                businessTrips.forEach((b) => {
                    if (
                        b.employeeId === a.id
                        &&
                        b.status === 'COMPLETED'
                    ) {
                        calculateBusinessTrip(
                            countDays(b.startDate, b.endDate),
                            b.dailyAllowance, b.transportCost, b.accommodationCost
                        )
                    }
                })
            })

            resolve(
                {
                    employeeId,
                    employeeName,
                    department: employeeDepartmentName,
                    employeeManager,
                    basicSalary: Math.floor(totalBasicSalary),
                    businessTrip: Math.floor(totalBusinessTrip),
                    medicalReimbursement: Math.floor(totalMedical),
                    PPh21: Math.floor(totalPPH),
                    takeHomePay: Math.floor((
                        totalBusinessTrip + totalMedical
                    ) - totalAttendanceDeduction),
                    netSalary: Math.floor(
                        totalBasicSalary +  
                        totalBusinessTrip +
                        totalMedical -
                        (totalAttendanceDeduction + totalBPJS + totalPPH) 
                    ),
                    totalPayroll: Math.floor(totalBasicSalary + totalBusinessTrip - (
                        totalMedical + totalAttendanceDeduction + totalBPJS + totalPPH
                    ))
                }
            )
        }, 1000);
    });
}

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
                    findEmployee(a.employeeId, e.id)
                    totalBasicSalary += e.salary
                    calculateAbsensi(a.alpha, a.hariKerja, e.salary)
                    calculateBPJS(e.salary)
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
                        calculateBusinessTrip(
                            countDays(trip.startDate, trip.endDate),
                            trip.dailyAllowance, trip.transportCost, trip.accommodationCost
                        )
                    }
                })

                calculateMedical(a.employeeId)
                calculateTaxPPH(totalBasicSalary)
            })

            if (totalEmployee === 0) {
                return resolve(
                    {
                        period: monthYear,
                        totalEmployee
                    }
                )
            }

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
                    totalPayroll: Math.floor(totalBasicSalary + 
                        totalBusinessTrip + 
                        totalMedical - (
                        totalAttendanceDeduction + totalBPJS + totalPPH
                    ))
                }
            )
        }, 300);
    });
}

const generateEmployeeSalarySlipSummary = async () => {
    try {
        let summary = await Promise.all([
            generateEmployeeSalarySlip(2)
        ])
        console.log(summary);
    } catch (err) {
        console.error('ERROR:', err.message);
    }
}

const generateEmployeeDataSummary = async () => {
    try {
        let summary = await Promise.all([
            generateEmployeeData('Revalina')
        ])
        console.log(summary);
    } catch (err) {
        console.error('ERROR:', err.message);
    }
}

const generatePayrollSummary = async () => {
    try {
        let summary = await Promise.all([
            generatePayroll('2026-11')
        ])
        console.log(summary);
    } catch (err) {
        console.error('ERROR:', err.message);
    }
}

generatePayrollSummary()
generateEmployeeDataSummary()
generateEmployeeSalarySlipSummary()