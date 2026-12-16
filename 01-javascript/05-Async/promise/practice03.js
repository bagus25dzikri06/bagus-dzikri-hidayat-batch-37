const bayarHutang = (target, jumlah) => {
    return new Promise((resolve, reject) => {
        setTimeout(() => {
            resolve(`Bayar ${target}: ${jumlah}`);
        }, 1000);
    });
}

Promise.all([
    bayarHutang("Bank A", 50000),
    bayarHutang("Bayar listrik", 30000),
    bayarHutang("Bayar ke Teman C", 20000)
]).then((hasil) =>{
        console.log(hasil)
    })
    .catch((err) =>{
        console.log(err)
    });