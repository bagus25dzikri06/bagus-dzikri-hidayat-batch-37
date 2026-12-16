const bayarHutang = (target, jumlah, berhasil = true) => {
    return new Promise((resolve, reject) => {
        setTimeout(() => {
            if (!berhasil) {
                return reject(
                    new Error(`Gagal bayar ke ${target}`)
                );
            }
            resolve(`Berhasil bayar ${target}: ${jumlah}`);
        }, 1000);
    });
}

Promise.allSettled([
    bayarHutang('Bank A', 50000, true),
    bayarHutang('Cicilan Mobil', 30000, true),
    bayarHutang('Cicilan Motor', 20000, false)
]).then((results) => {
    console.log(results);
})