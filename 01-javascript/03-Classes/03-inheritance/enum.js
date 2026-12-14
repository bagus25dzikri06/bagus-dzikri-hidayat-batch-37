// Konstanta berfungsi sebagai enum.
export const STATUS = Object.freeze([
 'ACTIVE',
 'ON_LEAVE',
 'SUSPENDED',
 'RESIGNED',
 'TERMINATED',
]);

export const TYPES = Object.freeze([
 'PERMANENT',
 'CONTRACT',
 'INTERN',
 'PROBATION',
]);

// Batas maksimum gaji
export const MAX_SALARY = 1000000;

// Gunakan export agar konstanta bisa diakses di file employee.js
export default {
 STATUS,
 TYPES,
 MAX_SALARY,
};