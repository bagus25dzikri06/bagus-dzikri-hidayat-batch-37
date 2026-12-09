//import OrderItem from "./OrderItem.js"

export default class Order {
    #orderItems = []

    constructor(
        orderId
    ) {
        this.orderId = orderId
    }

    addItem(productName, unitPrice, quantity) {
        if (unitPrice <= 0 || quantity <= 0) {
            throw new RangeError('harga dan jumlah yang dimasukkan harus lebih dari IDR 0');
        } else {
            this.#orderItems.push({
                productName: productName,
                unitPrice: unitPrice,
                quantity: quantity,
                subtotal: unitPrice * quantity
            }) 
        }
    }

    getItems() {
        return [...this.#orderItems]
    }
}