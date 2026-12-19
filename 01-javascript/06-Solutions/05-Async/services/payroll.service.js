import { findEmployee } from "./employee.service.js";
import { calculateAbsensi } from "./attendance.service.js";
import { calculateTaxPPH } from "./tax.service.js";
import { calculateBusinessTrip } from "./business-trip.service.js";
import { calculateMedical, calculateBPJS } from "./medical.service.js";
import { countDays } from "../utils/daysAndTimes.js";
import { attendances, employees, businessTrips, medicalClaims, taxProfiles } from "../repository/data.js";

let totalEmployee = 0,
totalBasicSalary = 0,
totalBusinessTrip = 0,
totalAttendanceDeduction = 0,
totalBPJS = 0,
totalMedical = 0,
totalPPH = 0

export const generatePayroll = (period) => {
    return new Promise((resolve, reject) => {
        setTimeout(() => {
            if (attendances.some(a => a.period === period) === false) {
                return reject(
                    new Error('Month and year not found')
                )
            }

            attendances.filter((a) => a.period === period).forEach((a) => {
                employees.forEach((e) => {
                    if (findEmployee(a.employeeId, e.id) === true) {
                        totalEmployee += 1
                        totalBasicSalary += e.salary
                        totalAttendanceDeduction += calculateAbsensi(a.alpha, a.hariKerja, e.salary)
                        totalBPJS += calculateBPJS(e.salary)
                        totalPPH += calculateTaxPPH(totalBasicSalary)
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
                        totalBusinessTrip += calculateBusinessTrip(
                            countDays(trip.startDate, trip.endDate),
                            trip.dailyAllowance, trip.transportCost, trip.accommodationCost
                        )
                    }
                })

                medicalClaims.forEach((m) => {
                    if (
                        m.employeeId === a.employeeId
                        &&
                        m.status === 'APPROVED'
                    ) {
                        totalMedical += calculateMedical(m.type, m.amount)
                    }
                })
            })

            resolve(
                {
                    period,
                    totalEmployee,
                    totalBasicSalary,
                    totalBusinessTrip,
                    totalMedical,
                    totalAttendanceDeduction: Math.floor(totalAttendanceDeduction),
                    totalBPJS,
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