import {
    taxProfiles,
    taxBrackets,
    ptkpTable
} from "../repository/data.js"

export const calculateTaxPPH = (employeeId, gaji) => {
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