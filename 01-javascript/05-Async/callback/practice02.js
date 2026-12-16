const sayHello = (nama) => {
    console.log(`Halo ${nama}`);
}
const callHello = (sayHello) => {
    const nama = 'Rima';    
    sayHello(nama);
}

//1. cara manggil callHello biasa
callHello(sayHello)

//2. callback pake arrow function
callHello((nama) =>{
    console.log(`Hello Arrow Fn : ${nama}`)
});

//3.callback para array (foreach)
const nums = [1,2,3];
nums.forEach((item)=>{
    console.log(item)
})

const displayProfile = (name, age, salary) => {
    console.log(`Halo ${name} - ${age} - ${salary}`);
}
const callProfile = (callback) => {
    const nama = 'Rima', age = 20, salary = 2000;    
    callback(nama, age, salary);
}

callProfile(displayProfile)