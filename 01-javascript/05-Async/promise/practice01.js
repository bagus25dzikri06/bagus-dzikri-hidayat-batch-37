const janjiBayarHutang = new Promise((resolve, reject) => {
    const hasMoney = true;
    if (hasMoney) {
        resolve('Hutang dibayar');
    } else {
        reject('Belum punya uang');
    }
});

//cara manggil promise:
janjiBayarHutang
    .then((hasil) =>{
        console.log(hasil)
    })
    .catch((alasan) =>{
        console.log(alasan)
    });