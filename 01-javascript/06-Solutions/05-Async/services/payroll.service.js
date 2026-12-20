import { findEmployee } from "./employee.service.js";
import { calculateAbsensi } from "./attendance.service.js";
import { calculateTaxPPH } from "./tax.service.js";
import { calculateBusinessTrip } from "./business-trip.service.js";
import { calculateMedical, calculateBPJS } from "./medical.service.js";
import { countDays } from "../utils/daysAndTimes.js";
import { attendances, employees, businessTrips, medicalClaims, taxProfiles } from "../repository/data.js";

let totalEmployee = 0,
basicSalary = 0, trip = 0, attendanceDeduction = 0, BPJS = 0, medical = 0, PPH = 0,
totalBasicSalary = 0,
totalBusinessTrip = 0,
totalAttendanceDeduction = 0,
totalBPJS = 0,
totalMedical = 0,
totalPPH = 0,
netSalary = 0,
totalPayroll = 0,
employeeName = '',
results = []

export const generatePayroll = (employeeId, period) => {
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

export const generatePayrollSummary = (period) => {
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