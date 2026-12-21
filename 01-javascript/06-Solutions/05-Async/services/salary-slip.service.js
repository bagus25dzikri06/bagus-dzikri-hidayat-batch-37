import { calculateAbsensi } from "./attendance.service.js";
import { attendances, employees, taxProfiles, ptkpTable } from "../repository/data.js";

let basicSalary = 0, alpha = 0, attendanceDeduction = 0, totalPTKP = 0,
employeePTKPStatus = '',
employeeNPWPOwnership = ''

export const generateEmployeeSalarySlip = (employeeId) => {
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