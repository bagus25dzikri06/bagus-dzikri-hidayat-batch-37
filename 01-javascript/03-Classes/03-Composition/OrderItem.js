export default class OrderItem {
    constructor(
        productName,
        unitPrice,
        quantity
    ) {
        this.productName = productName,
        this.unitPrice = unitPrice,
        this.quantity = quantity
    }

    subtotal() {
        if (unitPrice <= 0 || quantity <= 0) {
            throw new RangeError('harga dan jumlah yang dimasukkan harus lebih dari IDR 0');
        } else {
            return this.unitPrice * this.quantity
        }
    }

    toJson() {
        return {
            productName: this.productName,
            unitPrice: this.unitPrice,
            quantity: this.quantity,
            subtotal: this.subtotal()
        }
    }
}