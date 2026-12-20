import { 
    employees, 
    attendances,
    businessTrips,
    medicalClaims,
    medicalPolicy,
    taxProfiles,
    taxBrackets,
    ptkpTable,
    departments
} from "./data.js";

let basicSalary = 0, alpha = 0, trip = 0, attendanceDeduction = 0, BPJS = 0, medical = 0, PPH = 0,
takeHomePay = 0, netSalary = 0,
totalPayroll = 0,
employeeName = '',
results = [],
totalEmployee = 0,
totalBasicSalary = 0,
totalBusinessTrip = 0,
totalMedical = 0,
totalAttendanceDeduction = 0,
totalBPJS = 0,
totalPTKP = 0,
totalPPH = 0,
employeeID = 'EMP-00',
employeeDepartmentName = '',
employeeManager = '',
employeePTKPStatus = '',
employeeNPWPOwnership = ''

const countDays = (startDate, endDate) => {
    const start = new Date(startDate);
    const end = new Date(endDate);

    return (Math.floor(end - start) / (1000 * 60 * 60 * 24)) + 1;
};

const calculateBPJS = (gaji) => {
    if ((medicalPolicy.bpjsKesehatanRate * gaji) < medicalPolicy.bpjsKesehatanMaxBase) {
        return medicalPolicy.bpjsKesehatanRate * gaji
    } else {
        return medicalPolicy.bpjsKesehatanMaxBase
    }
}

const findEmployee = (employeeId, id) => {
    return (employeeId === id) ? true : false
}

const calculateAbsensi = (alpha, workday, gaji) => {
    return (gaji / workday) * alpha
}

const calculateBusinessTrip = (jumlahHariDinas, uangHarian, transport, akomodasi) => {
    return (jumlahHariDinas * uangHarian) + transport + akomodasi
}

const calculateMedical = (type, amount) => {
    if (type === 'RAWAT_JALAN') {
        return (amount < medicalPolicy.caps.RAWAT_JALAN) ?
         amount :
         medicalPolicy.caps.RAWAT_JALAN
    } else if (type === 'RAWAT_INAP') {
        return (amount < medicalPolicy.caps.RAWAT_INAP) ?
         amount :
         medicalPolicy.caps.RAWAT_INAP
    } else {
        return (amount < medicalPolicy.caps.KACAMATA) ?
         amount :
         medicalPolicy.caps.KACAMATA
    }
}

const calculateTaxPPH = (employeeId, gaji) => {
    let totalPPH = 0
    const profile = taxProfiles.filter(item => item.employeeId === employeeId)

    totalPPH += (gaji * 12)
    
    if (0.05 * totalPPH < 6000000) {
        totalPPH -= (0.05 * totalPPH)
    } else {
        totalPPH -= 6000000
    }
    
    profile.forEach((p) => {
        if (p.employeeId === employeeId) {
            if (p.ptkpStatus === 'TK/0') {
                totalPPH -= ptkpTable["TK/0"]
            } else if (p.ptkpStatus === 'K/0') {
                totalPPH -= ptkpTable["K/0"]
            } else if (p.ptkpStatus === 'K/1') {
                totalPPH -= ptkpTable["K/1"]
            } else if (p.ptkpStatus === 'K/2') {
                totalPPH -= ptkpTable["K/2"]
            } else {
                totalPPH -= ptkpTable["K/3"]
            }
        }
    })
    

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
    
    profile.forEach((p) => {
        if (p.hasNpwp = true && p.employeeId === employeeId) {
            totalPPH /= 12
        } else {
            totalPPH *= 0.1
        }
    })

    return totalPPH
}

const generateEmployeeSalarySlip = (employeeId) => {
    return new Promise((resolve, reject) => {
        setTimeout(() => {
            if (employees.some(a => a.id === employeeId) === false) {
                return reject(
                    new Error('Employee ID not found')
                )
            }

            employees.filter((a) => a.id === employeeId).forEach((a) => {
                basicSalary = a.salary

                taxProfiles.forEach((t) => {
                    if (t.employeeId === employeeId) {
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
                    if (attendance.employeeId === employeeId) {
                        alpha = attendance.alpha
                        attendanceDeduction = calculateAbsensi(attendance.alpha, attendance.hariKerja, a.salary)
                    }
                })
            })

            resolve(
                {
                    basicSalary,
                    alpha,
                    attendanceDeduction: Math.floor(attendanceDeduction),
                    statusPTKP: employeePTKPStatus,
                    kepemilikanNPWP: employeeNPWPOwnership,
                    PTKPTahunan: totalPTKP
                }
            )
        }, 1700)
    })
}

const generateEmployeeData = (employeeId) => {
    return new Promise((resolve, reject) => {
        setTimeout(() => {
            if (employees.some(a => a.id === employeeId) === false) {
                return reject(
                    new Error('Employee ID not found')
                )
            }

            let attendance = attendances.find(
                item => item.employeeId === employeeId
            ), businessTrip = businessTrips.filter(
                (item) => (
                    item.employeeId === employeeId && 
                    item.status === 'COMPLETED'
                )
            ), medicalClaim = medicalClaims.filter(
                (item) => (
                    item.employeeId === employeeId
                    &&
                    item.status === 'APPROVED'
                )
            )

            employees.filter((e) => e.id === employeeId).forEach((e) => {
                employeeName = e.name
                basicSalary = e.salary
                BPJS = calculateBPJS(e.salary)
                PPH = calculateTaxPPH(employeeId, basicSalary)
                attendanceDeduction = calculateAbsensi(attendance.alpha, attendance.hariKerja, e.salary)

                departments.forEach((d) => {
                    if (d.id === e.departmentId) {
                        employeeDepartmentName = d.name
                    }
                })

                employees.forEach((m) => {
                    if (m.managerId === e.managerId) {
                        employeeManager = m.name
                    }
                })
            })

            trip = businessTrip.reduce((total, trip) => {
                return total + calculateBusinessTrip(
                    countDays(trip.startDate, trip.endDate),
                    trip.dailyAllowance, trip.transportCost, trip.accommodationCost
                )
            }, 0)
            medical = medicalClaim.reduce((total, m) => {
                return total + calculateMedical(m.type, m.amount)
            }, 0)
            takeHomePay = (
                basicSalary + trip + medical
            ) - attendanceDeduction - BPJS - PPH

            resolve(
                {
                    employeeId: employeeID + employeeId,
                    employeeName,
                    department: employeeDepartmentName,
                    employeeManager,
                    basicSalary,
                    businessTrip: trip,
                    medicalReimbursement: medical,
                    PPh21: PPH,
                    takeHomePay,
                }
            )
        }, 1000);
    });
}

const generatePayroll = (employeeId, period) => {
    if (attendances.some(a => a.period === period) === false) {
        return 'Payroll period not found'
    } else if (employees.some(e => e.id === employeeId) === false) {
        return 'Employee data not found'
    } else {
        let attendance = attendances.find(
            item => item.employeeId === employeeId && item.period === period
        ), businessTrip = businessTrips.filter(
            (item) => (
                item.employeeId === employeeId && 
                item.startDate.startsWith(period) &&
                item.status === 'COMPLETED'
            )
        ), medicalClaim = medicalClaims.filter(
            (item) => (
                item.employeeId === employeeId
                &&
                item.status === 'APPROVED'
            )
        )

        employees.filter((e) => e.id === employeeId).forEach((e) => {
            employeeName = e.name
            basicSalary = e.salary
            BPJS = calculateBPJS(e.salary)
            PPH = calculateTaxPPH(employeeId, basicSalary)
            attendanceDeduction = calculateAbsensi(attendance.alpha, attendance.hariKerja, e.salary)
        })

        trip = businessTrip.reduce((total, trip) => {
            return total + calculateBusinessTrip(
                countDays(trip.startDate, trip.endDate),
                trip.dailyAllowance, trip.transportCost, trip.accommodationCost
            )
        }, 0)
        medical = medicalClaim.reduce((total, m) => {
            return total + calculateMedical(m.type, m.amount)
        }, 0)
        netSalary = basicSalary + medical + trip - (
            attendanceDeduction + BPJS + PPH
        )
    }

    return {
        employeeName,
        basicSalary,
        trip,
        medical,
        attendanceDeduction: Math.floor(attendanceDeduction),
        BPJS,
        PPH,
        netSalary: Math.floor(netSalary)
    }
}

const generatePayrollSummary = (period) => {
    return new Promise((resolve, reject) => {
        setTimeout(() => {
            if (attendances.some(a => a.period === period) === false) {
                return reject(
                    new Error('Month and year not found')
                )
            }

            attendances.filter((a) => a.period === period).forEach((a) => {
                employees.forEach((e, i) => {
                    if (findEmployee(a.employeeId, e.id) === true) {
                        results.push(
                            generatePayroll(e.id, period)
                        )
                        totalEmployee += 1
                    }
                })
            })

            for (let i = 0; i < results.length; i++) {
                totalBasicSalary += results[i].basicSalary
                totalBusinessTrip += results[i].trip
                totalMedical += results[i].medical
                totalAttendanceDeduction += results[i].attendanceDeduction
                totalBPJS += results[i].BPJS
                totalPPH += results[i].PPH
                totalPayroll += results[i].netSalary
            }

            resolve(
                {
                    period,
                    totalEmployee,
                    totalBasicSalary,
                    totalBusinessTrip,
                    totalMedical,
                    totalAttendanceDeduction,
                    totalBPJS,
                    totalPPH,
                    totalPayroll,
                    results
                }
            )
        }, 300);
    });
}

(async () => {
    try {
        const result = await generatePayrollSummary("2026-11");
        
        console.log(result);

    } catch (error) {
        console.error(error.message);
    }
})();

(async () => {
    try {
        const result = await generateEmployeeData(2);
        
        console.log(result);

    } catch (error) {
        console.error(error.message);
    }
})();

(async () => {
    try {
        const result = await generateEmployeeSalarySlip(3);
        
        console.log(result);

    } catch (error) {
        console.error(error.message);
    }
})();