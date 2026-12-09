import Employee from "./Employee.js";

export default class Manager extends Employee {
    #team;

    constructor({ bonus = 0, team = [], ...employeeData } = {}) {
        super(employeeData);
        this.bonus = bonus;
        this.#team = [];
        this.addTeams(team);
    }

    get team() {
        // gunakan spread operator untuk copy object
        return [...this.#team];
    }

    //gunakan rest parameter agar bisa input object employee lebih dari satu
    addTeams(...members) {
        const list = members.flat();
        for (const member of list) {
            if (!(member instanceof Employee)) {
                throw new TypeError('Anggota tim harus berupa instance dari Employee');
            }
            if (member === this || member.employeeId === this.employeeId) {
                throw new RangeError('Manager tidak bisa memasukkan dirinya sendiri ke dalam team');
            }
            const alreadyInTeam = this.#team.some(
                (existing) => existing.employeeId === member.employeeId
            );
            if (!alreadyInTeam) {
                this.#team.push(member);
                member.managerId = this.employeeId;
            }
        }

        this.updated_at = new Date();
        return this.team;
    }
 
    toString() {
        return `#${this.employeeId} [Manager] ${this.fullName} (salary: ${this.salary}, team: ${this.#team.length})`;
    }

    toJSON() {
        return {
            ...super.toJSON(),
            role: 'MANAGER',
            totalCompensation: this.salary + this.bonus,
            teamCount: this.#team.length,
            team: this.#team.map((member) =>
            typeof member.toJSON === 'function' ? member.toJSON() : member
            ),
        };
    }
}