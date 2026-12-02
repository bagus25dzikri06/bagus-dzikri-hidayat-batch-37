-- DATA WRANGLING CHALLENGE

-- Batch    : 37
-- Talent   : Bagus Dzikri Hidayat


-- 1) Pindahkan informasi mengenai alamat, kode pos, kota dan Provinsi pelanggan dari table
-- oe.customers ke table hr.locations
INSERT INTO hr.locations(location_id,street_address,
postal_code,city,state_province,country_id)
SELECT floor(random() * 5000 + 1)::int AS id, c.cust_street_address, 
c.cust_postal_code, c.cust_city, c.cust_state_province, c.country_id
FROM oe.customers c
JOIN hr.locations h ON c.cust_street_address = h.street_address
OR c.cust_postal_code = h.postal_code
OR c.cust_city = h.city
OR c.cust_state_province = h.state_province;

-- 2) Untuk informasi mengenai ID negara dari table oe.customers, tidak perlu dipindahkan ke table hr.countries.
-- Karena ada beberapa ID negara yang memiliki kesamaan nilai di antara kedua tabel tersebut
SELECT cu.country_id, co.country_name, co.region_id
FROM oe.customers cu
JOIN hr.countries co ON co.country_id = cu.country_id;

-- 3) a) Namun, lebih baik dipindahkan kepada suatu table baru oe.customer_mapping, yang merepresentasikan
-- adanya ID pelanggan yang menjadi FK dengan referensi table customers 
-- serta ID lokasi pelanggan yang menjadi FK dengan referensi table locations
CREATE TABLE oe.customer_mapping (
	customer_mapping_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
	customer_id INTEGER NOT NULL,
	location_id INTEGER NOT NULL,
	country_id CHAR(2) NOT NULL,
	FOREIGN KEY (customer_id) REFERENCES oe.customers (customer_id) ON UPDATE CASCADE ON DELETE SET NULL,
	FOREIGN KEY (location_id) REFERENCES hr.locations (location_id) ON UPDATE CASCADE ON DELETE SET NULL,
	FOREIGN KEY (country_id) REFERENCES hr.countries (country_id) ON UPDATE CASCADE ON DELETE SET NULL
);
INSERT INTO oe.customer_mapping(customer_id,location_id,country_id)
SELECT c.customer_id, l.location_id, c.country_id
FROM oe.customers c
JOIN hr.locations l ON c.cust_street_address = l.street_address;
--    b) Agar relasi antar tabel lebih efisien, hapus kolom cust_street_address,cust_postal_code,cust_city, cust_state_province dan
-- country_id pada table oe.customers.
ALTER TABLE oe.customers
DROP COLUMN cust_street_address,
DROP COLUMN cust_postal_code,
DROP COLUMN cust_city,
DROP COLUMN cust_state_province,
DROP COLUMN country_id;

-- Tabel-tabel pada schema hr
-- create di db hr_db

CREATE SCHEMA IF NOT EXISTS hr;

-- Regions
CREATE TABLE hr.regions (
    region_id SERIAL PRIMARY KEY,
    region_name VARCHAR(25)
);

-- Countries
CREATE TABLE hr.countries (
    country_id CHAR(2) PRIMARY KEY,
    country_name VARCHAR(40),
    region_id INTEGER NOT NULL,
    CONSTRAINT fk_countries_region FOREIGN KEY (region_id) 
        REFERENCES hr.regions (region_id) ON UPDATE CASCADE ON DELETE CASCADE
);

-- Locations
CREATE TABLE hr.locations (
    location_id SERIAL PRIMARY KEY,
    street_address VARCHAR(40),
    postal_code VARCHAR(12),
    city VARCHAR(30) NOT NULL,
    state_province VARCHAR(25),
    country_id CHAR(2) NOT NULL,
    CONSTRAINT fk_locations_country FOREIGN KEY (country_id) 
        REFERENCES hr.countries (country_id) ON UPDATE CASCADE ON DELETE CASCADE
);

-- Departments
CREATE TABLE hr.departments (
    department_id SERIAL PRIMARY KEY,
    department_name VARCHAR(30) NOT NULL,
    location_id INTEGER,
    CONSTRAINT fk_departments_location FOREIGN KEY (location_id) 
        REFERENCES hr.locations (location_id) ON UPDATE CASCADE ON DELETE CASCADE
);

-- Jobs
CREATE TABLE hr.jobs (
    job_id SERIAL PRIMARY KEY,
    job_title VARCHAR(35) NOT NULL,
    min_salary NUMERIC(8, 2),
    max_salary NUMERIC(8, 2)
);

-- Fungsi generik: auto-update kolom updated_at tiap kali row di-UPDATE.
-- Dipakai lewat trigger di tabel yang punya kolom updated_at (employees, employee_bank_accounts).
CREATE OR REPLACE FUNCTION hr.set_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Employees
CREATE TABLE hr.employees (
    employee_id SERIAL PRIMARY KEY,
    first_name VARCHAR(20),
    last_name VARCHAR(25) NOT NULL,
    email VARCHAR(100) NOT NULL,
    phone_number VARCHAR(20),
    hire_date DATE NOT NULL,
    job_id INTEGER NOT NULL,
    salary NUMERIC(8, 2) NOT NULL,
    manager_id INTEGER,
    department_id INTEGER,
    -- status kepegawaian, wajib dicek sebelum generate payroll_runs
    employment_status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
    -- 'ACTIVE' | 'ON_LEAVE' | 'SUSPENDED' | 'RESIGNED' | 'TERMINATED'
    employment_type VARCHAR(20) NOT NULL DEFAULT 'PERMANENT',
    -- 'PERMANENT' | 'CONTRACT' | 'INTERN' | 'PROBATION'
    termination_date DATE, -- tanggal resign/berhenti, untuk prorate gaji terakhir
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_employees_email UNIQUE (email),
    CONSTRAINT ck_employees_salary CHECK (salary > 0),
    CONSTRAINT ck_employees_status CHECK (
        employment_status IN (
            'ACTIVE',
            'ON_LEAVE',
            'SUSPENDED',
            'RESIGNED',
            'TERMINATED'
        )
    ),
    CONSTRAINT ck_employees_type CHECK (
        employment_type IN ('PERMANENT', 'CONTRACT', 'INTERN', 'PROBATION')
    ),
    CONSTRAINT ck_employees_termination_date CHECK (
        termination_date IS NULL
        OR termination_date >= hire_date
    ),
    -- (RESTRICT/SET NULL), manager jangan cascade-hapus bawahan
    CONSTRAINT fk_employees_job FOREIGN KEY (job_id)
        REFERENCES hr.jobs (job_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_employees_dept FOREIGN KEY (department_id)
        REFERENCES hr.departments (department_id) ON UPDATE CASCADE ON DELETE SET NULL,
    CONSTRAINT fk_employees_manager FOREIGN KEY (manager_id)
        REFERENCES hr.employees (employee_id) ON UPDATE CASCADE ON DELETE SET NULL
);

CREATE TRIGGER trg_employees_set_updated_at
    BEFORE UPDATE ON hr.employees
    FOR EACH ROW
    EXECUTE FUNCTION hr.set_updated_at();


CREATE INDEX idx_employees_dept_status ON hr.employees (department_id, employment_status, employee_id);


CREATE TABLE hr.employee_bank_accounts (
    bank_account_id SERIAL PRIMARY KEY,
    employee_id INTEGER NOT NULL,
    bank_name VARCHAR(50) NOT NULL,
    bank_code VARCHAR(10), 
    account_number VARCHAR(34) NOT NULL, -- 34 char cukup utk nomor rekening bank
    account_holder_name VARCHAR(100) NOT NULL,
    is_primary BOOLEAN NOT NULL DEFAULT true,
    is_verified BOOLEAN NOT NULL DEFAULT false,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_employee_bank_accounts_employee FOREIGN KEY (employee_id)
        REFERENCES hr.employees (employee_id) ON UPDATE CASCADE ON DELETE CASCADE
);


CREATE UNIQUE INDEX uq_employee_bank_accounts_one_primary
    ON hr.employee_bank_accounts (employee_id)
    WHERE is_primary = true;

CREATE TRIGGER trg_employee_bank_accounts_set_updated_at
    BEFORE UPDATE ON hr.employee_bank_accounts
    FOR EACH ROW
    EXECUTE FUNCTION hr.set_updated_at();

-- Dependents
CREATE TABLE hr.dependents (
    dependent_id SERIAL PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    relationship VARCHAR(25) NOT NULL,
    employee_id INTEGER NOT NULL,
    CONSTRAINT fk_dependents_emp FOREIGN KEY (employee_id) 
        REFERENCES hr.employees (employee_id) ON UPDATE CASCADE ON DELETE CASCADE
);

/*Data for the table regions*/
INSERT INTO hr.regions(region_id,region_name) VALUES (1,'Europe');
INSERT INTO hr.regions(region_id,region_name) VALUES (2,'Americas');
INSERT INTO hr.regions(region_id,region_name) VALUES (3,'Asia');
INSERT INTO hr.regions(region_id,region_name) VALUES (4,'Middle East and Africa');
 
 
/*Data for the table countries */
INSERT INTO hr.countries(country_id,country_name,region_id) VALUES ('AR','Argentina',2);
INSERT INTO hr.countries(country_id,country_name,region_id) VALUES ('AU','Australia',3);
INSERT INTO hr.countries(country_id,country_name,region_id) VALUES ('BE','Belgium',1);
INSERT INTO hr.countries(country_id,country_name,region_id) VALUES ('BR','Brazil',2);
INSERT INTO hr.countries(country_id,country_name,region_id) VALUES ('CA','Canada',2);
INSERT INTO hr.countries(country_id,country_name,region_id) VALUES ('CH','Switzerland',1);
INSERT INTO hr.countries(country_id,country_name,region_id) VALUES ('CN','China',3);
INSERT INTO hr.countries(country_id,country_name,region_id) VALUES ('DE','Germany',1);
INSERT INTO hr.countries(country_id,country_name,region_id) VALUES ('DK','Denmark',1);
INSERT INTO hr.countries(country_id,country_name,region_id) VALUES ('EG','Egypt',4);
INSERT INTO hr.countries(country_id,country_name,region_id) VALUES ('FR','France',1);
INSERT INTO hr.countries(country_id,country_name,region_id) VALUES ('HK','HongKong',3);
INSERT INTO hr.countries(country_id,country_name,region_id) VALUES ('IL','Israel',4);
INSERT INTO hr.countries(country_id,country_name,region_id) VALUES ('IN','India',3);
INSERT INTO hr.countries(country_id,country_name,region_id) VALUES ('IT','Italy',1);
INSERT INTO hr.countries(country_id,country_name,region_id) VALUES ('JP','Japan',3);
INSERT INTO hr.countries(country_id,country_name,region_id) VALUES ('KW','Kuwait',4);
INSERT INTO hr.countries(country_id,country_name,region_id) VALUES ('MX','Mexico',2);
INSERT INTO hr.countries(country_id,country_name,region_id) VALUES ('NG','Nigeria',4);
INSERT INTO hr.countries(country_id,country_name,region_id) VALUES ('NL','Netherlands',1);
INSERT INTO hr.countries(country_id,country_name,region_id) VALUES ('SG','Singapore',3);
INSERT INTO hr.countries(country_id,country_name,region_id) VALUES ('UK','United Kingdom',1);
INSERT INTO hr.countries(country_id,country_name,region_id) VALUES ('US','United States of America',2);
INSERT INTO hr.countries(country_id,country_name,region_id) VALUES ('ZM','Zambia',4);
INSERT INTO hr.countries(country_id,country_name,region_id) VALUES ('ZW','Zimbabwe',4);
 
/*Data for the table locations */
INSERT INTO hr.locations(location_id,street_address,postal_code,city,state_province,country_id) VALUES (1400,'2014 Jabberwocky Rd','26192','Southlake','Texas','US');
INSERT INTO hr.locations(location_id,street_address,postal_code,city,state_province,country_id) VALUES (1500,'2011 Interiors Blvd','99236','South San Francisco','California','US');
INSERT INTO hr.locations(location_id,street_address,postal_code,city,state_province,country_id) VALUES (1700,'2004 Charade Rd','98199','Seattle','Washington','US');
INSERT INTO hr.locations(location_id,street_address,postal_code,city,state_province,country_id) VALUES (1800,'147 Spadina Ave','M5V 2L7','Toronto','Ontario','CA');
INSERT INTO hr.locations(location_id,street_address,postal_code,city,state_province,country_id) VALUES (2400,'8204 Arthur St',NULL,'London',NULL,'UK');
INSERT INTO hr.locations(location_id,street_address,postal_code,city,state_province,country_id) VALUES (2500,'Magdalen Centre, The Oxford Science Park','OX9 9ZB','Oxford','Oxford','UK');
INSERT INTO hr.locations(location_id,street_address,postal_code,city,state_province,country_id) VALUES (2700,'Schwanthalerstr. 7031','80925','Munich','Bavaria','DE');
 
 
/*Data for the table jobs */
 
INSERT INTO hr.jobs(job_id,job_title,min_salary,max_salary) VALUES (1,'Public Accountant',4200.00,9000.00);
INSERT INTO hr.jobs(job_id,job_title,min_salary,max_salary) VALUES (2,'Accounting Manager',8200.00,16000.00);
INSERT INTO hr.jobs(job_id,job_title,min_salary,max_salary) VALUES (3,'Administration Assistant',3000.00,6000.00);
INSERT INTO hr.jobs(job_id,job_title,min_salary,max_salary) VALUES (4,'President',20000.00,40000.00);
INSERT INTO hr.jobs(job_id,job_title,min_salary,max_salary) VALUES (5,'Administration Vice President',15000.00,30000.00);
INSERT INTO hr.jobs(job_id,job_title,min_salary,max_salary) VALUES (6,'Accountant',4200.00,9000.00);
INSERT INTO hr.jobs(job_id,job_title,min_salary,max_salary) VALUES (7,'Finance Manager',8200.00,16000.00);
INSERT INTO hr.jobs(job_id,job_title,min_salary,max_salary) VALUES (8,'Human Resources Representative',4000.00,9000.00);
INSERT INTO hr.jobs(job_id,job_title,min_salary,max_salary) VALUES (9,'Programmer',4000.00,10000.00);
INSERT INTO hr.jobs(job_id,job_title,min_salary,max_salary) VALUES (10,'Marketing Manager',9000.00,15000.00);
INSERT INTO hr.jobs(job_id,job_title,min_salary,max_salary) VALUES (11,'Marketing Representative',4000.00,9000.00);
INSERT INTO hr.jobs(job_id,job_title,min_salary,max_salary) VALUES (12,'Public Relations Representative',4500.00,10500.00);
INSERT INTO hr.jobs(job_id,job_title,min_salary,max_salary) VALUES (13,'Purchasing Clerk',2500.00,5500.00);
INSERT INTO hr.jobs(job_id,job_title,min_salary,max_salary) VALUES (14,'Purchasing Manager',8000.00,15000.00);
INSERT INTO hr.jobs(job_id,job_title,min_salary,max_salary) VALUES (15,'Sales Manager',10000.00,20000.00);
INSERT INTO hr.jobs(job_id,job_title,min_salary,max_salary) VALUES (16,'Sales Representative',6000.00,12000.00);
INSERT INTO hr.jobs(job_id,job_title,min_salary,max_salary) VALUES (17,'Shipping Clerk',2500.00,5500.00);
INSERT INTO hr.jobs(job_id,job_title,min_salary,max_salary) VALUES (18,'Stock Clerk',2000.00,5000.00);
INSERT INTO hr.jobs(job_id,job_title,min_salary,max_salary) VALUES (19,'Stock Manager',5500.00,8500.00);
 
 
/*Data for the table departments */
 
INSERT INTO hr.departments(department_id,department_name,location_id) VALUES (1,'Administration',1700);
INSERT INTO hr.departments(department_id,department_name,location_id) VALUES (2,'Marketing',1800);
INSERT INTO hr.departments(department_id,department_name,location_id) VALUES (3,'Purchasing',1700);
INSERT INTO hr.departments(department_id,department_name,location_id) VALUES (4,'Human Resources',2400);
INSERT INTO hr.departments(department_id,department_name,location_id) VALUES (5,'Shipping',1500);
INSERT INTO hr.departments(department_id,department_name,location_id) VALUES (6,'IT',1400);
INSERT INTO hr.departments(department_id,department_name,location_id) VALUES (7,'Public Relations',2700);
INSERT INTO hr.departments(department_id,department_name,location_id) VALUES (8,'Sales',2500);
INSERT INTO hr.departments(department_id,department_name,location_id) VALUES (9,'Executive',1700);
INSERT INTO hr.departments(department_id,department_name,location_id) VALUES (10,'Finance',1700);
INSERT INTO hr.departments(department_id,department_name,location_id) VALUES (11,'Accounting',1700);
 
 
 
/*Data for the table employees */
 
INSERT INTO hr.employees(employee_id,first_name,last_name,email,phone_number,hire_date,job_id,salary,manager_id,department_id) VALUES (100,'Steven','King','steven.king@acme.us','515.123.4567',DATE '1987-06-17',4,24000.00,NULL,9);
INSERT INTO hr.employees(employee_id,first_name,last_name,email,phone_number,hire_date,job_id,salary,manager_id,department_id) VALUES (101,'Neena','Kochhar','neena.kochhar@acme.us','515.123.4568',DATE '1989-09-21',5,17000.00,100,9);
INSERT INTO hr.employees(employee_id,first_name,last_name,email,phone_number,hire_date,job_id,salary,manager_id,department_id) VALUES (102,'Lex','De Haan','lex.de haan@acme.us','515.123.4569',DATE '1993-01-13',5,17000.00,100,9);
INSERT INTO hr.employees(employee_id,first_name,last_name,email,phone_number,hire_date,job_id,salary,manager_id,department_id) VALUES (103,'Alexander','Hunold','alexander.hunold@acme.us','590.423.4567',DATE '1990-01-03',9,9000.00,102,6);
INSERT INTO hr.employees(employee_id,first_name,last_name,email,phone_number,hire_date,job_id,salary,manager_id,department_id) VALUES (104,'Bruce','Ernst','bruce.ernst@acme.us','590.423.4568',DATE '1991-05-21',9,6000.00,103,6);
INSERT INTO hr.employees(employee_id,first_name,last_name,email,phone_number,hire_date,job_id,salary,manager_id,department_id) VALUES (105,'David','Austin','david.austin@acme.us','590.423.4569',DATE '1997-06-25',9,4800.00,103,6);
INSERT INTO hr.employees(employee_id,first_name,last_name,email,phone_number,hire_date,job_id,salary,manager_id,department_id) VALUES (106,'Valli','Pataballa','valli.pataballa@acme.us','590.423.4560',DATE '1998-02-05',9,4800.00,103,6);
INSERT INTO hr.employees(employee_id,first_name,last_name,email,phone_number,hire_date,job_id,salary,manager_id,department_id) VALUES (107,'Diana','Lorentz','diana.lorentz@acme.us','590.423.5567',DATE '1999-02-07',9,4200.00,103,6);
INSERT INTO hr.employees(employee_id,first_name,last_name,email,phone_number,hire_date,job_id,salary,manager_id,department_id) VALUES (108,'Nancy','Greenberg','nancy.greenberg@acme.us','515.124.4569',DATE '1994-08-17',7,12000.00,101,10);
INSERT INTO hr.employees(employee_id,first_name,last_name,email,phone_number,hire_date,job_id,salary,manager_id,department_id) VALUES (109,'Daniel','Faviet','daniel.faviet@acme.us','515.124.4169',DATE '1994-08-16',6,9000.00,108,10);
INSERT INTO hr.employees(employee_id,first_name,last_name,email,phone_number,hire_date,job_id,salary,manager_id,department_id) VALUES (110,'John','Chen','john.chen@acme.us','515.124.4269',DATE '1997-09-28',6,8200.00,108,10);
INSERT INTO hr.employees(employee_id,first_name,last_name,email,phone_number,hire_date,job_id,salary,manager_id,department_id) VALUES (111,'Ismael','Sciarra','ismael.sciarra@acme.us','515.124.4369',DATE '1997-09-30',6,7700.00,108,10);
INSERT INTO hr.employees(employee_id,first_name,last_name,email,phone_number,hire_date,job_id,salary,manager_id,department_id) VALUES (112,'Jose Manuel','Urman','jose manuel.urman@acme.us','515.124.4469',DATE '1998-03-07',6,7800.00,108,10);
INSERT INTO hr.employees(employee_id,first_name,last_name,email,phone_number,hire_date,job_id,salary,manager_id,department_id) VALUES (113,'Luis','Popp','luis.popp@acme.us','515.124.4567',DATE '1999-12-07',6,6900.00,108,10);
INSERT INTO hr.employees(employee_id,first_name,last_name,email,phone_number,hire_date,job_id,salary,manager_id,department_id) VALUES (114,'Den','Raphaely','den.raphaely@acme.us','515.127.4561',DATE '1994-12-07',14,11000.00,100,3);
INSERT INTO hr.employees(employee_id,first_name,last_name,email,phone_number,hire_date,job_id,salary,manager_id,department_id) VALUES (115,'Alexander','Khoo','alexander.khoo@acme.us','515.127.4562',DATE '1995-05-18',13,3100.00,114,3);
INSERT INTO hr.employees(employee_id,first_name,last_name,email,phone_number,hire_date,job_id,salary,manager_id,department_id) VALUES (116,'Shelli','Baida','shelli.baida@acme.us','515.127.4563',DATE '1997-12-24',13,2900.00,114,3);
INSERT INTO hr.employees(employee_id,first_name,last_name,email,phone_number,hire_date,job_id,salary,manager_id,department_id) VALUES (117,'Sigal','Tobias','sigal.tobias@acme.us','515.127.4564',DATE '1997-07-24',13,2800.00,114,3);
INSERT INTO hr.employees(employee_id,first_name,last_name,email,phone_number,hire_date,job_id,salary,manager_id,department_id) VALUES (118,'Guy','Himuro','guy.himuro@acme.us','515.127.4565',DATE '1998-11-15',13,2600.00,114,3);
INSERT INTO hr.employees(employee_id,first_name,last_name,email,phone_number,hire_date,job_id,salary,manager_id,department_id) VALUES (119,'Karen','Colmenares','karen.colmenares@acme.us','515.127.4566',DATE '1999-08-10',13,2500.00,114,3);
INSERT INTO hr.employees(employee_id,first_name,last_name,email,phone_number,hire_date,job_id,salary,manager_id,department_id) VALUES (120,'Matthew','Weiss','matthew.weiss@acme.us','650.123.1234',DATE '1996-07-18',19,8000.00,100,5);
INSERT INTO hr.employees(employee_id,first_name,last_name,email,phone_number,hire_date,job_id,salary,manager_id,department_id) VALUES (121,'Adam','Fripp','adam.fripp@acme.us','650.123.2234',DATE '1997-04-10',19,8200.00,100,5);
INSERT INTO hr.employees(employee_id,first_name,last_name,email,phone_number,hire_date,job_id,salary,manager_id,department_id) VALUES (122,'Payam','Kaufling','payam.kaufling@acme.us','650.123.3234',DATE '1995-05-01',19,7900.00,100,5);
INSERT INTO hr.employees(employee_id,first_name,last_name,email,phone_number,hire_date,job_id,salary,manager_id,department_id) VALUES (123,'Shanta','Vollman','shanta.vollman@acme.us','650.123.4234',DATE '1997-10-10',19,6500.00,100,5);
INSERT INTO hr.employees(employee_id,first_name,last_name,email,phone_number,hire_date,job_id,salary,manager_id,department_id) VALUES (126,'Irene','Mikkilineni','irene.mikkilineni@acme.us','650.124.1224',DATE '1998-09-28',18,2700.00,120,5);
INSERT INTO hr.employees(employee_id,first_name,last_name,email,phone_number,hire_date,job_id,salary,manager_id,department_id) VALUES (145,'John','Russell','john.russell@acme.us',NULL,DATE '1996-10-01',15,14000.00,100,8);
INSERT INTO hr.employees(employee_id,first_name,last_name,email,phone_number,hire_date,job_id,salary,manager_id,department_id) VALUES (146,'Karen','Partners','karen.partners@acme.us',NULL,DATE '1997-01-05',15,13500.00,100,8);
INSERT INTO hr.employees(employee_id,first_name,last_name,email,phone_number,hire_date,job_id,salary,manager_id,department_id) VALUES (176,'Jonathon','Taylor','jonathon.taylor@acme.us',NULL,DATE '1998-03-24',16,8600.00,100,8);
INSERT INTO hr.employees(employee_id,first_name,last_name,email,phone_number,hire_date,job_id,salary,manager_id,department_id) VALUES (177,'Jack','Livingston','jack.livingston@acme.us',NULL,DATE '1998-04-23',16,8400.00,100,8);
INSERT INTO hr.employees(employee_id,first_name,last_name,email,phone_number,hire_date,job_id,salary,manager_id,department_id) VALUES (178,'Kimberely','Grant','kimberely.grant@acme.us',NULL,DATE '1999-05-24',16,7000.00,100,8);
INSERT INTO hr.employees(employee_id,first_name,last_name,email,phone_number,hire_date,job_id,salary,manager_id,department_id) VALUES (179,'Charles','Johnson','charles.johnson@acme.us',NULL,DATE '2000-01-04',16,6200.00,100,8);
INSERT INTO hr.employees(employee_id,first_name,last_name,email,phone_number,hire_date,job_id,salary,manager_id,department_id) VALUES (192,'Sarah','Bell','sarah.bell@acme.us','650.501.1876',DATE '1996-02-04',17,4000.00,123,5);
INSERT INTO hr.employees(employee_id,first_name,last_name,email,phone_number,hire_date,job_id,salary,manager_id,department_id) VALUES (193,'Britney','Everett','britney.everett@acme.us','650.501.2876',DATE '1997-03-03',17,3900.00,123,5);
INSERT INTO hr.employees(employee_id,first_name,last_name,email,phone_number,hire_date,job_id,salary,manager_id,department_id) VALUES (200,'Jennifer','Whalen','jennifer.whalen@acme.us','515.123.4444',DATE '1987-09-17',3,4400.00,101,1);
INSERT INTO hr.employees(employee_id,first_name,last_name,email,phone_number,hire_date,job_id,salary,manager_id,department_id) VALUES (201,'Michael','Hartstein','michael.hartstein@acme.us','515.123.5555',DATE '1996-02-17',10,13000.00,100,2);
INSERT INTO hr.employees(employee_id,first_name,last_name,email,phone_number,hire_date,job_id,salary,manager_id,department_id) VALUES (202,'Pat','Fay','pat.fay@acme.us','603.123.6666',DATE '1997-08-17',11,6000.00,201,2);
INSERT INTO hr.employees(employee_id,first_name,last_name,email,phone_number,hire_date,job_id,salary,manager_id,department_id) VALUES (203,'Susan','Mavris','susan.mavris@acme.us','515.123.7777',DATE '1994-06-07',8,6500.00,101,4);
INSERT INTO hr.employees(employee_id,first_name,last_name,email,phone_number,hire_date,job_id,salary,manager_id,department_id) VALUES (204,'Hermann','Baer','hermann.baer@acme.us','515.123.8888',DATE '1994-06-07',12,10000.00,101,7);
INSERT INTO hr.employees(employee_id,first_name,last_name,email,phone_number,hire_date,job_id,salary,manager_id,department_id) VALUES (205,'Shelley','Higgins','shelley.higgins@acme.us','515.123.8080',DATE '1994-06-07',2,12000.00,101,11);
INSERT INTO hr.employees(employee_id,first_name,last_name,email,phone_number,hire_date,job_id,salary,manager_id,department_id) VALUES (206,'William','Gietz','william.gietz@acme.us','515.123.8181',DATE '1994-06-07',1,8300.00,205,11);
 
 
/*Data for the table dependents */
 
INSERT INTO hr.dependents(dependent_id,first_name,last_name,relationship,employee_id) VALUES (1,'Penelope','Gietz','Child',206);
INSERT INTO hr.dependents(dependent_id,first_name,last_name,relationship,employee_id) VALUES (2,'Nick','Higgins','Child',205);
INSERT INTO hr.dependents(dependent_id,first_name,last_name,relationship,employee_id) VALUES (3,'Ed','Whalen','Child',200);
INSERT INTO hr.dependents(dependent_id,first_name,last_name,relationship,employee_id) VALUES (4,'Jennifer','King','Child',100);
INSERT INTO hr.dependents(dependent_id,first_name,last_name,relationship,employee_id) VALUES (5,'Johnny','Kochhar','Child',101);
INSERT INTO hr.dependents(dependent_id,first_name,last_name,relationship,employee_id) VALUES (6,'Bette','De Haan','Child',102);
INSERT INTO hr.dependents(dependent_id,first_name,last_name,relationship,employee_id) VALUES (7,'Grace','Faviet','Child',109);
INSERT INTO hr.dependents(dependent_id,first_name,last_name,relationship,employee_id) VALUES (8,'Matthew','Chen','Child',110);
INSERT INTO hr.dependents(dependent_id,first_name,last_name,relationship,employee_id) VALUES (9,'Joe','Sciarra','Child',111);
INSERT INTO hr.dependents(dependent_id,first_name,last_name,relationship,employee_id) VALUES (10,'Christian','Urman','Child',112);
INSERT INTO hr.dependents(dependent_id,first_name,last_name,relationship,employee_id) VALUES (11,'Zero','Popp','Child',113);
INSERT INTO hr.dependents(dependent_id,first_name,last_name,relationship,employee_id) VALUES (12,'Karl','Greenberg','Child',108);
INSERT INTO hr.dependents(dependent_id,first_name,last_name,relationship,employee_id) VALUES (13,'Uma','Mavris','Child',203);
INSERT INTO hr.dependents(dependent_id,first_name,last_name,relationship,employee_id) VALUES (14,'Vivien','Hunold','Child',103);
INSERT INTO hr.dependents(dependent_id,first_name,last_name,relationship,employee_id) VALUES (15,'Cuba','Ernst','Child',104);
INSERT INTO hr.dependents(dependent_id,first_name,last_name,relationship,employee_id) VALUES (16,'Fred','Austin','Child',105);
INSERT INTO hr.dependents(dependent_id,first_name,last_name,relationship,employee_id) VALUES (17,'Helen','Pataballa','Child',106);
INSERT INTO hr.dependents(dependent_id,first_name,last_name,relationship,employee_id) VALUES (18,'Dan','Lorentz','Child',107);
INSERT INTO hr.dependents(dependent_id,first_name,last_name,relationship,employee_id) VALUES (19,'Bob','Hartstein','Child',201);
INSERT INTO hr.dependents(dependent_id,first_name,last_name,relationship,employee_id) VALUES (20,'Lucille','Fay','Child',202);
INSERT INTO hr.dependents(dependent_id,first_name,last_name,relationship,employee_id) VALUES (21,'Kirsten','Baer','Child',204);
INSERT INTO hr.dependents(dependent_id,first_name,last_name,relationship,employee_id) VALUES (22,'Elvis','Khoo','Child',115);
INSERT INTO hr.dependents(dependent_id,first_name,last_name,relationship,employee_id) VALUES (23,'Sandra','Baida','Child',116);
INSERT INTO hr.dependents(dependent_id,first_name,last_name,relationship,employee_id) VALUES (24,'Cameron','Tobias','Child',117);
INSERT INTO hr.dependents(dependent_id,first_name,last_name,relationship,employee_id) VALUES (25,'Kevin','Himuro','Child',118);
INSERT INTO hr.dependents(dependent_id,first_name,last_name,relationship,employee_id) VALUES (26,'Rip','Colmenares','Child',119);
INSERT INTO hr.dependents(dependent_id,first_name,last_name,relationship,employee_id) VALUES (27,'Julia','Raphaely','Child',114);
INSERT INTO hr.dependents(dependent_id,first_name,last_name,relationship,employee_id) VALUES (28,'Woody','Russell','Child',145);
INSERT INTO hr.dependents(dependent_id,first_name,last_name,relationship,employee_id) VALUES (29,'Alec','Partners','Child',146);
INSERT INTO hr.dependents(dependent_id,first_name,last_name,relationship,employee_id) VALUES (30,'Sandra','Taylor','Child',176);

-- Tabel-tabel untuk schema oe
CREATE SCHEMA IF NOT EXISTS oe;

CREATE TABLE oe.customers (
    customer_id SERIAL PRIMARY KEY,
    cust_first_name CHARACTER VARYING(20) NOT NULL,
    cust_last_name CHARACTER VARYING(25) NOT NULL,
    cust_street_address CHARACTER VARYING(40),
    cust_postal_code CHARACTER VARYING(12),
    cust_city CHARACTER VARYING(30),
    cust_state_province CHARACTER VARYING(25),
    country_id CHARACTER(2),
    phone_number CHARACTER VARYING(25),
    cust_email CHARACTER VARYING(100) UNIQUE,
    account_mgr_id INTEGER,
    credit_limit NUMERIC(9,2),
    date_of_birth DATE,
    marital_status CHARACTER VARYING(20),
    gender CHARACTER(1),
    income_level CHARACTER VARYING(20),
    FOREIGN KEY (account_mgr_id) REFERENCES hr.employees (employee_id) ON UPDATE CASCADE ON DELETE SET NULL
);

-- 2. Tabel Warehouses 
CREATE TABLE oe.warehouses (
    warehouse_id SERIAL PRIMARY KEY,
    warehouse_name CHARACTER VARYING(35),
    location_id INTEGER, 
    warehouse_spec XML,  
    FOREIGN KEY (location_id) REFERENCES hr.locations (location_id) ON UPDATE CASCADE ON DELETE CASCADE
);

-- 3. Tabel Product Information 
CREATE TABLE oe.product_information (
    product_id SERIAL PRIMARY KEY,
    product_name CHARACTER VARYING(50) NOT NULL,
    product_description CHARACTER VARYING(2000),
    category_id INTEGER NOT NULL,
    weight_class INTEGER,
    warranty_period INTERVAL, 
    supplier_id INTEGER,
    product_status CHARACTER VARYING(20) DEFAULT 'orderable',
    list_price NUMERIC(8,2),
    min_price NUMERIC(8,2),
    catalog_url CHARACTER VARYING(50)
);

-- 4. Tabel Product Descriptions 
CREATE TABLE oe.product_descriptions (
    product_id INTEGER NOT NULL,
    language_id CHARACTER VARYING(6) NOT NULL,
    translated_name CHARACTER VARYING(50) NOT NULL,
    translated_description CHARACTER VARYING(2000) NOT NULL,
    PRIMARY KEY (product_id, language_id),
    FOREIGN KEY (product_id) REFERENCES oe.product_information (product_id) ON UPDATE CASCADE ON DELETE CASCADE
);

-- 5. Tabel Inventories (Stok Barang di Gudang)
CREATE TABLE oe.inventories (
    product_id INTEGER NOT NULL,
    warehouse_id INTEGER NOT NULL,
    quantity_on_hand INTEGER NOT NULL DEFAULT 0,
    PRIMARY KEY (product_id, warehouse_id),
    FOREIGN KEY (product_id) REFERENCES oe.product_information (product_id) ON UPDATE CASCADE ON DELETE CASCADE,
    FOREIGN KEY (warehouse_id) REFERENCES oe.warehouses (warehouse_id) ON UPDATE CASCADE ON DELETE CASCADE
);

-- 6. Tabel Orders (Pesanan)
CREATE TABLE oe.orders (
    order_id SERIAL PRIMARY KEY,
    order_date TIMESTAMP WITH TIME ZONE NOT NULL, -- Support global zone
    order_mode CHARACTER VARYING(8) CHECK (order_mode IN ('direct', 'online')),
    customer_id INTEGER NOT NULL,
    order_status INTEGER CHECK (order_status BETWEEN 0 AND 10),
    order_total NUMERIC(8,2),
    sales_rep_id INTEGER, -- Relasi ke employees(employee_id) di schema hr
    promotion_id INTEGER,
    FOREIGN KEY (customer_id) REFERENCES oe.customers (customer_id) ON UPDATE CASCADE ON DELETE CASCADE,
    FOREIGN KEY (sales_rep_id) REFERENCES hr.employees (employee_id) ON UPDATE CASCADE ON DELETE SET NULL
);

-- 7. Tabel Order Items (Detail Item Pesanan)
CREATE TABLE oe.order_items (
    order_id INTEGER NOT NULL,
    line_item_id INTEGER NOT NULL,
    product_id INTEGER NOT NULL,
    unit_price NUMERIC(8,2) NOT NULL,
    quantity INTEGER NOT NULL DEFAULT 1,
    PRIMARY KEY (order_id, line_item_id),
    FOREIGN KEY (order_id) REFERENCES oe.orders (order_id) ON UPDATE CASCADE ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES oe.product_information (product_id) ON UPDATE CASCADE ON DELETE CASCADE
);

INSERT INTO oe.customers
(customer_id, cust_first_name, cust_last_name, cust_street_address, cust_postal_code, cust_city,
 cust_state_province, country_id, phone_number, cust_email, account_mgr_id, credit_limit,
 date_of_birth, marital_status, gender, income_level) VALUES
(1,  'Constantin', 'Welles',   '1 Market St',            '94105',   'San Francisco', 'California', 'US', '+1 415 555 0101', 'constantin.welles@code.id', 145, 5000.00, DATE '1985-03-14', 'married',  'M', 'E: 90,000 - 109,999'),
(2,  'Harrison',   'Pacino',   '22 King St W',           'M5H 1A1', 'Toronto',       'Ontario',    'CA', '+1 416 555 0102', 'harrison.pacino@code.id',   146, 3500.00, DATE '1990-07-02', 'single',   'M', 'D: 70,000 - 89,999'),
(3,  'Dolores',    'Bates',    '15 Baker St',            'W1U 3BW', 'London',         NULL,        'UK', '+44 20 5550 0103', 'dolores.bates@code.id',    176, 4000.00, DATE '1988-11-23', 'married',  'F', 'F: 110,000 - 129,999'),
(4,  'Matthias',   'Keller',   'Leopoldstr. 120',        '80802',   'Munich',         'Bavaria',   'DE', '+49 89 5550 0104', 'matthias.keller@code.id',  177, 2500.00, DATE '1979-01-30', 'divorced', 'M', 'C: 50,000 - 69,999'),
(5,  'Sari',       'Wulandari','Jl. Asia Afrika 8',      '40111',   'Bandung',        'Jawa Barat','ID', '+62 22 5550 0105', 'sari.wulandari@code.id',   178, 3000.00, DATE '1993-05-09', 'single',   'F', 'C: 50,000 - 69,999'),
(6,  'Budi',       'Santoso',  'Jl. Sudirman 45',        '10220',   'Jakarta',        'DKI Jakarta','ID','+62 21 5550 0106', 'budi.santoso@code.id',     179, 6000.00, DATE '1982-09-17', 'married',  'M', 'G: 130,000 - 149,999'),
(7,  'Emily',      'Nguyen',   '400 Pine St',            '98101',   'Seattle',        'Washington','US', '+1 206 555 0107', 'emily.nguyen@code.id',    145, 2000.00, DATE '1996-12-04', 'single',   'F', 'B: 30,000 - 49,999'),
(8,  'Oliver',     'Brandt',   '9 Queen Victoria St',    'EC4N 4TQ','London',         NULL,        'UK', '+44 20 5550 0108', 'oliver.brandt@code.id',    176, 7500.00, DATE '1975-06-21', 'married',  'M', 'H: 150,000 - 169,999'),
(9,  'Lena',       'Fischer',  'Marienplatz 3',          '80331',   'Munich',         'Bavaria',   'DE', '+49 89 5550 0109', 'lena.fischer@code.id',     177, 1500.00, DATE '1999-02-11', 'single',   'F', 'A: Below 30,000'),
(10, 'Akira',      'Tanaka',   '2-1 Marunouchi',         '100-0005','Tokyo',          'Tokyo',     'JP', '+81 3 5550 0110',  'akira.tanaka@code.id',     146, 4500.00, DATE '1987-08-19', 'married',  'M', 'E: 90,000 - 109,999'),
(11, 'Mei',        'Lim',      '1 Raffles Place',        '048616',  'Singapore',      NULL,        'SG', '+65 5550 0111',    'mei.lim@code.id',          178, 5500.00, DATE '1991-04-27', 'single',   'F', 'F: 110,000 - 129,999'),
(12, 'Jack',       'Morrison', '88 George St',           '2000',    'Sydney',         'NSW',       'AU', '+61 2 5550 0112',  'jack.morrison@code.id',    179, 3000.00, DATE '1984-10-05', 'divorced', 'M', 'D: 70,000 - 89,999'),
(13, 'Sophie',     'Martin',   '12 Rue de Rivoli',       '75004',   'Paris',          NULL,        'FR', '+33 1 5550 0113',  'sophie.martin@code.id',    145, 2500.00, DATE '1992-03-08', 'married',  'F', 'C: 50,000 - 69,999'),
(14, 'Daan',       'de Vries', 'Damrak 70',              '1012 LM', 'Amsterdam',      NULL,        'NL', '+31 20 555 0114',  'daan.devries@code.id',     177, 2000.00, DATE '1995-07-15', 'single',   'M', 'B: 30,000 - 49,999'),
(15, 'Putri',      'Ayu',      'Jl. Braga 21',           '40111',   'Bandung',        'Jawa Barat','ID', '+62 22 5550 0115', 'putri.ayu@code.id',        178, 1800.00, DATE '1998-01-25', 'single',   'F', 'A: Below 30,000');

INSERT INTO oe.warehouses (warehouse_id, warehouse_name, location_id, warehouse_spec) VALUES
(1, 'Southlake, Texas',       1400, '<Warehouse whNo="1"><Building>Owned</Building><Area>25000</Area><Docks>2</Docks><DockType>Rear load</DockType><WaterAccess>false</WaterAccess><RailAccess>N</RailAccess><Parking>Street</Parking></Warehouse>'::xml),
(2, 'San Francisco',          1500, '<Warehouse whNo="2"><Building>Rented</Building><Area>50000</Area><Docks>1</Docks><DockType>Side load</DockType><WaterAccess>true</WaterAccess><RailAccess>N</RailAccess><Parking>Lot</Parking></Warehouse>'::xml),
(3, 'Seattle, Washington',    1700, '<Warehouse whNo="3"><Building>Rented</Building><Area>35700</Area><Docks>1</Docks><DockType>Rear load</DockType><WaterAccess>false</WaterAccess><RailAccess>N</RailAccess><Parking>Lot</Parking></Warehouse>'::xml),
(4, 'Toronto',                1800, '<Warehouse whNo="4"><Building>Owned</Building><Area>40000</Area><Docks>3</Docks><DockType>Side load</DockType><WaterAccess>false</WaterAccess><RailAccess>Y</RailAccess><Parking>Lot</Parking></Warehouse>'::xml),
(5, 'London',                 2400, '<Warehouse whNo="5"><Building>Owned</Building><Area>30000</Area><Docks>2</Docks><DockType>Rear load</DockType><WaterAccess>false</WaterAccess><RailAccess>Y</RailAccess><Parking>Street</Parking></Warehouse>'::xml),
(6, 'Munich, Germany',        2700, '<Warehouse whNo="6"><Building>Rented</Building><Area>45000</Area><Docks>2</Docks><DockType>Side load</DockType><WaterAccess>false</WaterAccess><RailAccess>Y</RailAccess><Parking>Lot</Parking></Warehouse>'::xml);


INSERT INTO oe.product_information
(product_id, product_name, product_description, category_id, weight_class, warranty_period,
 supplier_id, product_status, list_price, min_price, catalog_url) VALUES
(1,  'Laptop Pro 14',        'Laptop 14 inci, 16 GB RAM, SSD 512 GB, layar IPS.',                 11, 2, INTERVAL '2 years',  101, 'orderable',  1299.00, 1050.00, 'www.code.id/p/laptop-pro-14'),
(2,  'Laptop Basic 15',      'Laptop 15 inci untuk kebutuhan kantor dan sekolah.',                11, 3, INTERVAL '1 year',   101, 'orderable',   699.00,  560.00, 'www.code.id/p/laptop-basic-15'),
(3,  'Monitor 27 4K',        'Monitor 27 inci resolusi 4K dengan port USB-C.',                    12, 3, INTERVAL '3 years',  102, 'orderable',   449.00,  360.00, 'www.code.id/p/monitor-27-4k'),
(4,  'Monitor 24 FHD',       'Monitor 24 inci Full HD, panel IPS.',                               12, 2, INTERVAL '3 years',  102, 'orderable',   179.00,  140.00, 'www.code.id/p/monitor-24-fhd'),
(5,  'Mechanical Keyboard',  'Keyboard mekanik dengan switch tactile dan backlight.',             12, 1, INTERVAL '1 year',   103, 'orderable',    89.00,   65.00, 'www.code.id/p/mech-keyboard'),
(6,  'Wireless Mouse',       'Mouse nirkabel ergonomis, baterai hingga 12 bulan.',                12, 1, INTERVAL '1 year',   103, 'orderable',    39.00,   28.00, 'www.code.id/p/wireless-mouse'),
(7,  'USB-C Dock',           'Docking station USB-C dengan HDMI, Ethernet, dan card reader.',     12, 1, INTERVAL '2 years',  103, 'orderable',   129.00,   95.00, 'www.code.id/p/usbc-dock'),
(8,  'External SSD 1TB',     'SSD eksternal 1 TB, kecepatan baca hingga 1000 MB/s.',              13, 1, INTERVAL '3 years',  104, 'orderable',   119.00,   90.00, 'www.code.id/p/ssd-1tb'),
(9,  'External HDD 4TB',     'Hard disk eksternal 4 TB, USB 3.0.',                                13, 2, INTERVAL '2 years',  104, 'orderable',   109.00,   85.00, 'www.code.id/p/hdd-4tb'),
(10, 'Smartphone X',         'Smartphone layar OLED 6,5 inci, kamera 50 MP.',                     14, 1, INTERVAL '1 year',   105, 'orderable',   899.00,  750.00, 'www.code.id/p/smartphone-x'),
(11, 'Tablet 10',            'Tablet 10 inci dengan stylus, penyimpanan 128 GB.',                 14, 2, INTERVAL '1 year',   105, 'orderable',   329.00,  260.00, 'www.code.id/p/tablet-10'),
(12, 'Wireless Headphones',  'Headphone nirkabel dengan noise cancelling aktif.',                 15, 1, INTERVAL '1 year',   106, 'orderable',   199.00,  150.00, 'www.code.id/p/headphones'),
(13, 'Bluetooth Speaker',    'Speaker Bluetooth portabel tahan air, baterai 12 jam.',             15, 1, INTERVAL '1 year',   106, 'orderable',    79.00,   55.00, 'www.code.id/p/bt-speaker'),
(14, 'Laser Printer',        'Printer laser monokrom dengan Wi-Fi dan duplex otomatis.',          16, 4, INTERVAL '2 years',  107, 'orderable',   249.00,  195.00, 'www.code.id/p/laser-printer'),
(15, 'Webcam HD',            'Webcam 1080p dengan mikrofon ganda.',                               12, 1, INTERVAL '1 year',   103, 'orderable',    59.00,   42.00, 'www.code.id/p/webcam-hd'),
(16, 'Wi-Fi 5 Router',       'Router dual-band Wi-Fi 5 (model lama).',                            17, 2, INTERVAL '1 year',   108, 'obsolete',     69.00,   45.00, 'www.code.id/p/router-wifi5'),
(17, 'Wi-Fi 6 Router',       'Router dual-band Wi-Fi 6 dengan 4 port Gigabit.',                   17, 2, INTERVAL '2 years',  108, 'orderable',   149.00,  110.00, 'www.code.id/p/router-wifi6'),
(18, 'Smartwatch Z',         'Smartwatch dengan sensor kesehatan (belum dirilis).',               14, 1, INTERVAL '1 year',   105, 'planned',     249.00,  200.00, 'www.code.id/p/smartwatch-z');


INSERT INTO oe.product_descriptions (product_id, language_id, translated_name, translated_description) VALUES
(1,  'en', 'Laptop Pro 14',       '14-inch laptop, 16 GB RAM, 512 GB SSD, IPS display.'),
(1,  'id', 'Laptop Pro 14',       'Laptop 14 inci, RAM 16 GB, SSD 512 GB, layar IPS.'),
(1,  'de', 'Laptop Pro 14',       '14-Zoll-Laptop, 16 GB RAM, 512 GB SSD, IPS-Display.'),
(2,  'en', 'Laptop Basic 15',     '15-inch laptop for office and school use.'),
(2,  'id', 'Laptop Basic 15',     'Laptop 15 inci untuk kebutuhan kantor dan sekolah.'),
(2,  'de', 'Laptop Basic 15',     '15-Zoll-Laptop fuer Buero und Schule.'),
(3,  'en', 'Monitor 27 4K',       '27-inch 4K monitor with USB-C port.'),
(3,  'id', 'Monitor 27 4K',       'Monitor 27 inci resolusi 4K dengan port USB-C.'),
(3,  'de', 'Monitor 27 4K',       '27-Zoll-4K-Monitor mit USB-C-Anschluss.'),
(4,  'en', 'Monitor 24 FHD',      '24-inch Full HD monitor, IPS panel.'),
(4,  'id', 'Monitor 24 FHD',      'Monitor 24 inci Full HD, panel IPS.'),
(5,  'en', 'Mechanical Keyboard', 'Mechanical keyboard with tactile switches and backlight.'),
(5,  'id', 'Keyboard Mekanik',    'Keyboard mekanik dengan switch tactile dan backlight.'),
(6,  'en', 'Wireless Mouse',      'Ergonomic wireless mouse, up to 12 months battery life.'),
(6,  'id', 'Mouse Nirkabel',      'Mouse nirkabel ergonomis, baterai hingga 12 bulan.'),
(7,  'en', 'USB-C Dock',          'USB-C docking station with HDMI, Ethernet and card reader.'),
(7,  'id', 'Dok USB-C',           'Docking station USB-C dengan HDMI, Ethernet, dan card reader.'),
(8,  'en', 'External SSD 1TB',    '1 TB external SSD, read speed up to 1000 MB/s.'),
(8,  'id', 'SSD Eksternal 1TB',   'SSD eksternal 1 TB, kecepatan baca hingga 1000 MB/s.'),
(9,  'en', 'External HDD 4TB',    '4 TB external hard drive, USB 3.0.'),
(9,  'id', 'HDD Eksternal 4TB',   'Hard disk eksternal 4 TB, USB 3.0.'),
(10, 'en', 'Smartphone X',        '6.5-inch OLED smartphone with 50 MP camera.'),
(10, 'id', 'Smartphone X',        'Smartphone layar OLED 6,5 inci, kamera 50 MP.'),
(11, 'en', 'Tablet 10',           '10-inch tablet with stylus, 128 GB storage.'),
(11, 'id', 'Tablet 10',           'Tablet 10 inci dengan stylus, penyimpanan 128 GB.'),
(12, 'en', 'Wireless Headphones', 'Wireless headphones with active noise cancelling.'),
(12, 'id', 'Headphone Nirkabel',  'Headphone nirkabel dengan noise cancelling aktif.');


INSERT INTO oe.inventories (product_id, warehouse_id, quantity_on_hand)
SELECT p.product_id,
       w.warehouse_id,
       CASE WHEN p.product_status = 'obsolete'
            THEN (p.product_id * 7 + w.warehouse_id * 3) % 15 + 1
            ELSE (p.product_id * 37 + w.warehouse_id * 53) % 180 + 10
       END
FROM oe.product_information p
CROSS JOIN oe.warehouses w
WHERE p.product_status <> 'planned'
  AND (p.product_id + w.warehouse_id) % 3 <> 0;


INSERT INTO oe.orders (order_id, order_date, order_mode, customer_id, order_status, order_total, sales_rep_id, promotion_id) VALUES
(1,  TIMESTAMPTZ '2026-01-05 09:15:00+07', 'direct', 1,  10, 0, 145, NULL),
(2,  TIMESTAMPTZ '2026-01-12 14:30:00+07', 'online', 2,  10, 0, NULL, NULL),
(3,  TIMESTAMPTZ '2026-01-20 11:05:00+07', 'direct', 3,  10, 0, 146, 1),
(4,  TIMESTAMPTZ '2026-02-02 16:45:00+07', 'online', 4,  10, 0, NULL, 2),
(5,  TIMESTAMPTZ '2026-02-14 10:20:00+07', 'direct', 5,  10, 0, 176, NULL),
(6,  TIMESTAMPTZ '2026-02-28 13:00:00+07', 'online', 6,  9,  0, NULL, NULL),
(7,  TIMESTAMPTZ '2026-03-09 08:55:00+07', 'direct', 7,  10, 0, 177, NULL),
(8,  TIMESTAMPTZ '2026-03-18 19:40:00+07', 'online', 8,  10, 0, NULL, 1),
(9,  TIMESTAMPTZ '2026-04-03 10:10:00+07', 'direct', 9,  8,  0, 178, NULL),
(10, TIMESTAMPTZ '2026-04-22 12:25:00+07', 'online', 10, 10, 0, NULL, NULL),
(11, TIMESTAMPTZ '2026-05-06 15:35:00+07', 'direct', 1,  10, 0, 145, 2),
(12, TIMESTAMPTZ '2026-05-19 09:50:00+07', 'online', 11, 9,  0, NULL, NULL),
(13, TIMESTAMPTZ '2026-06-02 17:15:00+07', 'direct', 12, 7,  0, 179, NULL),
(14, TIMESTAMPTZ '2026-06-25 11:45:00+07', 'online', 13, 6,  0, NULL, 1),
(15, TIMESTAMPTZ '2026-07-14 14:05:00+07', 'direct', 14, 5,  0, 146, NULL),
(16, TIMESTAMPTZ '2026-08-08 10:30:00+07', 'online', 15, 4,  0, NULL, NULL),
(17, TIMESTAMPTZ '2026-09-01 13:20:00+07', 'direct', 3,  3,  0, 176, 2),
(18, TIMESTAMPTZ '2026-10-10 09:00:00+07', 'online', 2,  2,  0, NULL, NULL),
(19, TIMESTAMPTZ '2026-11-05 16:10:00+07', 'direct', 5,  1,  0, 177, NULL),
(20, TIMESTAMPTZ '2026-11-28 20:30:00+07', 'online', 8,  0,  0, NULL, 1);


INSERT INTO oe.order_items (order_id, line_item_id, product_id, unit_price, quantity) VALUES
(1,  1, 1,  1249.00, 1),
(1,  2, 5,    85.00, 1),
(1,  3, 6,    37.00, 2),
(2,  1, 10,  879.00, 1),
(2,  2, 12,  189.00, 1),
(3,  1, 3,   429.00, 2),
(3,  2, 7,   119.00, 2),
(4,  1, 8,   109.00, 3),
(5,  1, 2,   679.00, 5),
(5,  2, 6,    35.00, 5),
(5,  3, 4,   169.00, 5),
(6,  1, 11,  319.00, 1),
(7,  1, 14,  239.00, 2),
(7,  2, 9,    99.00, 2),
(8,  1, 13,   75.00, 2),
(8,  2, 12,  199.00, 1),
(9,  1, 1,  1299.00, 2),
(10, 1, 17,  139.00, 1),
(10, 2, 15,   55.00, 1),
(11, 1, 3,   449.00, 1),
(11, 2, 5,    89.00, 1),
(11, 3, 7,   125.00, 1),
(12, 1, 10,  899.00, 1),
(13, 1, 2,   699.00, 1),
(13, 2, 8,   115.00, 1),
(14, 1, 4,   175.00, 2),
(15, 1, 11,  329.00, 3),
(15, 2, 12,  195.00, 3),
(16, 1, 6,    39.00, 1),
(16, 2, 15,   59.00, 1),
(17, 1, 14,  249.00, 1),
(17, 2, 13,   79.00, 2),
(18, 1, 9,   105.00, 2),
(19, 1, 1,  1299.00, 1),
(19, 2, 3,   445.00, 1),
(19, 3, 7,   129.00, 1),
(20, 1, 12,  199.00, 2),
(20, 2, 8,   119.00, 1);


UPDATE oe.orders o
   SET order_total = t.total
  FROM (SELECT order_id, SUM(unit_price * quantity) AS total
          FROM oe.order_items
         GROUP BY order_id) t
 WHERE o.order_id = t.order_id;


SELECT setval(pg_get_serial_sequence('oe.customers',           'customer_id'), (SELECT MAX(customer_id) FROM oe.customers));
SELECT setval(pg_get_serial_sequence('oe.warehouses',          'warehouse_id'), (SELECT MAX(warehouse_id) FROM oe.warehouses));
SELECT setval(pg_get_serial_sequence('oe.product_information', 'product_id'),  (SELECT MAX(product_id) FROM oe.product_information));
SELECT setval(pg_get_serial_sequence('oe.orders',              'order_id'),    (SELECT MAX(order_id) FROM oe.orders));