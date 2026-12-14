import Employee from "./employee.js";
export default class Department{
 
    // property public : departmentId,departmentName, employees[]
    constructor({departmentId,departmentName,employees=[]}={}){
        this.departmentId = departmentId;
        this.departmentName = departmentName;
    
        this.employees = employees.map(
            // gunakan ternary operation
            // mirip : if employee instanceof Employee then employee else new
            employee => employee instanceof Employee ? employee :new Employee(employee)
        );
    }
}