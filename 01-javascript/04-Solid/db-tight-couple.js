class PostgresOrderRepo {
    save(order) {
        console.log('Simpan ke Postgres: ', order)
    }
}

class OrderService {
    constructor() {
        this.db = new PostgresOrderRepo()
    }

    placeOrder(order) {
        this.db.save(order)
    }
}

const order = new OrderService()
console.log(order)