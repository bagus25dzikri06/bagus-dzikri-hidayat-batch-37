class PostgresOrderRepo {
    save(order) {
        console.log('Simpan ke Postgres: ', order)
    }
}

class MySQLOrderRepo {
    save(order) {
        console.log('Simpan ke MySQL: ', order)
    }
}

class FakeOrderRepo {
    constructor() {
        this.saved = []
    }
    save(order) {
        this.saved.push(order)
        return this.saved
    }
}

class OrderService {
    constructor(repository) {
        this.repository = repository
    }

    placeOrder(order) {
        this.repository.save(order)
    }
}

new OrderService(new PostgresOrderRepo()).placeOrder({
    id: 1
})