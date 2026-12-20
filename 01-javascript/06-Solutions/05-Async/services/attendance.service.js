export const calculateAbsensi = (alpha, workday, gaji) => {
    return (gaji / workday) * alpha
}