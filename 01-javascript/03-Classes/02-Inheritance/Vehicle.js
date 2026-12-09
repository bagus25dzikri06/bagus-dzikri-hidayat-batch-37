export default class Vehicle {
    #speed = 0

    constructor(
        brand,
        model
    ) {
        this.brand = brand;
        this.model = model;
    }

    accelerate(delta) {
        if (delta <= 0) {
            throw new RangeError('kecepatan yang ditambah harus lebih dari 0 km/jam');
        } else {
            this.#speed += delta
        }
    }

    brake(delta) {
        if (delta <= 0) {
            throw new RangeError('kecepatan yang dikurangi harus lebih dari 0 km/jam');
        } else {
            this.#speed -= delta
            if (this.#speed <= 0) {
                this.#speed = 0
            } else {
                return this.#speed
            }
        }
    }

    info() {
        return `${this.brand} ${this.model} - Speed: ${this.#speed} km/h`;
    }

    toJSON() {
        return {
            brand: this.brand,
            model: this.model,
            speed: this.#speed
        };
    }
}