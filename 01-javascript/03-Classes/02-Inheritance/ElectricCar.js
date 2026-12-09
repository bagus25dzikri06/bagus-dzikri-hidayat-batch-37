import Vehicle from "./Vehicle.js";

export class ElectricCar extends Vehicle {
    #speed = 0
    #batteryLevel = 100

    constructor(
        brand,
        model,
        batteryLevel
    ) {
        super(brand, model)
        this.batteryLevel = batteryLevel
    }

    charge(percent) {
        if (percent <= 0) {
            throw new RangeError('Daya baterai yang ditambah harus lebih dari 0%');
        } else if (percent >= this.#batteryLevel) {
            throw new RangeError('Daya baterai masih penuh');
        } else {
            this.batteryLevel += percent
            if (this.batteryLevel >= this.#batteryLevel) {
                this.batteryLevel = 100
            } else {
                return this.batteryLevel
            }
        }
    }

    info() {
        return `${super.info()} | Battery: ${this.batteryLevel}%`;
    }

    toJSON() {
        //return super.toJSON()
        return {
            ...super.toJSON(),
            batteryLevel: this.batteryLevel
        };
    }
}