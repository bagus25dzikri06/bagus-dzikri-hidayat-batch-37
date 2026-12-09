import Vehicle from "./Vehicle.js";
import { ElectricCar } from "./ElectricCar.js";

const car = new Vehicle("Toyota", "Avanza");
car.accelerate(60);
car.brake(80);
console.log(car.info());
console.log(JSON.stringify(car.toJSON()));

const ev = new ElectricCar("Hyundai", "Ioniq 5", 70);
ev.accelerate(80);
ev.charge(50);
console.log(ev.info());
console.log(JSON.stringify(ev.toJSON()));