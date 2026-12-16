const deposit = (amount) => {
    return new Promise((resolve, reject) => {
        setTimeout(() => {
            if (amount <= 0) {
                return reject(
                    new Error('Jumlah deposit harus lebih dari 0')
                );
            }
            console.log(`Deposit Rp${amount}`);
            resolve({
                saldo: amount
            });
        }, 1000);
    });
}

const pinjam = (account, amount) => {
    return new Promise((resolve, reject) => {
    setTimeout(() => {
        if (amount <= 0) {
            return reject(
                new Error('Jumlah pinjaman harus lebih dari 0')
            );
        }
        console.log(`Pinjam Rp${amount}`);
        resolve({
            saldo: account.saldo + amount,
            hutang: amount
        });
        }, 1000);
    });
}

const cicilan = (account, amount) => {
    return new Promise((resolve, reject) => {
        setTimeout(() => {
            if (amount <= 0) {
                return reject(
                    new Error('Jumlah cicilan harus lebih dari 0')
                );
            }

            if (amount > account.hutang) {
                return reject(
                    new Error(
                        `Cicilan Rp${amount} melebihi sisa hutang Rp${account.hutang}`
                    )
                );
            }
            console.log(`Bayar cicilan Rp${amount}`);
            resolve({
            saldo: account.saldo - amount,
            hutang: account.hutang - amount
            });
        }, 1000);
    });
}

const processPinjaman = async () => {
    try {
        let account = await deposit(100000);
        account = await pinjam(account, 200000);
        account = await cicilan(account, 50000);
        account = await cicilan(account, 50000);
        console.log('=== HASIL AKHIR ===');
        console.log(account);
    } catch (err) {
        console.error('ERROR:', err.message);
    }
}

processPinjaman();