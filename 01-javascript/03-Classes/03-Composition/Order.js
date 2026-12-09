export default class Order {
    #orderItems = []
    #totalAmount = 0

    constructor(
        orderId
    ) {
        this.orderId = orderId
    }

    addItem(productName, unitPrice, quantity) {
        if (unitPrice <= 0 || quantity <= 0) {
            throw new RangeError('harga dan jumlah yang dimasukkan harus lebih dari IDR 0');
        } else {
            const subtotal = () => {
                return unitPrice * quantity
            }
            this.#orderItems.push({
                productName: productName,
                unitPrice: unitPrice,
                quantity: quantity,
                subtotal: subtotal()
            }) 
        }
    }

    getItems() {
        return [...this.#orderItems]
    }

    toJSON() {
        this.getItems().forEach((e) => {
            this.#totalAmount += e.subtotal
        })

        return {
            orderId: this.orderId,
            itemCount: this.getItems().length,
            totalAmount: this.#totalAmount,
            items: this.getItems()
        }
    }
}