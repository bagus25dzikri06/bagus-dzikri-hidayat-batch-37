import { calculateAbsensi } from "./attendance.service.js";
import { calculateTaxPPH } from "./tax.service.js";
import { calculateBusinessTrip } from "./business-trip.service.js";
import { calculateMedical, calculateBPJS } from "./medical.service.js";
import { countDays } from "../utils/daysAndTimes.js";
import { attendances, employees, businessTrips, medicalClaims, departments } from "../repository/data.js";

let basicSalary = 0, trip = 0, attendanceDeduction = 0, BPJS = 0, medical = 0, PPH = 0,
takeHomePay = 0,
employeeID = 'EMP-00',
employeeName = '',
employeeDepartmentName = '',
employeeManager = ''

export const generateEmployeeData = (employeeId) => {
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