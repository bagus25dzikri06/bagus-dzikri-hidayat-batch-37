import { 
    medicalPolicy
} from "../repository/data.js"

export const calculateMedical = (type, amount) => {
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
    /*medicalClaims.forEach((m) => {
        if (
            m.employeeId === employeeId
            &&
            m.status === 'APPROVED'
        ) {
            if (m.type === 'RAWAT_JALAN') {
                if (m.amount < medicalPolicy.caps.RAWAT_JALAN) {
                    return m.amount
                } else {
                    return medicalPolicy.caps.RAWAT_JALAN
                }
            } else if (m.type === 'RAWAT_INAP') {
                if (m.amount < medicalPolicy.caps.RAWAT_INAP) {
                    return m.amount
                } else {
                    return medicalPolicy.caps.RAWAT_INAP
                }
            } else {
                if (m.amount < medicalPolicy.caps.KACAMATA) {
                    return m.amount
                } else {
                    return medicalPolicy.caps.KACAMATA
                }
            }
        }
    })*/
}

export const calculateBPJS = (gaji) => {
    if ((medicalPolicy.bpjsKesehatanRate * gaji) < medicalPolicy.bpjsKesehatanMaxBase) {
        return medicalPolicy.bpjsKesehatanRate * gaji
    } else {
        return medicalPolicy.bpjsKesehatanMaxBase
    }
}