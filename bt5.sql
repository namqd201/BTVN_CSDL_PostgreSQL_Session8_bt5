CREATE TABLE employees (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    department VARCHAR(50),
    salary NUMERIC(10,2),
    bonus NUMERIC(10,2) DEFAULT 0,
    -- Thêm cột status để lưu trạng thái cấp bậc
    status VARCHAR(50) DEFAULT 'New'
);


INSERT INTO employees (name, department, salary) VALUES
('Nguyen Van A', 'HR', 4000),
('Tran Thi B', 'IT', 6000),
('Le Van C', 'Finance', 10500),
('Pham Thi D', 'IT', 8000),
('Do Van E', 'HR', 12000);

SELECT * FROM employees;

CREATE OR REPLACE PROCEDURE update_employee_status(
    p_emp_id INT,
    INOUT p_status_text VARCHAR(50) -- Tham số ra (INOUT) để trả về trạng thái
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_salary NUMERIC(10, 2);
    v_employee_exists BOOLEAN;
BEGIN
    SELECT salary INTO v_salary
    FROM employees
    WHERE id = p_emp_id;

    IF v_salary IS NULL THEN
        -- Yêu cầu: Ném lỗi "Employee not found"
        RAISE EXCEPTION 'Employee with ID % not found', p_emp_id;
    END IF;

    IF v_salary < 5000 THEN
        p_status_text := 'Junior';
    ELSIF v_salary >= 5000 AND v_salary <= 10000 THEN
        p_status_text := 'Mid-level';
    ELSIF v_salary > 10000 THEN
        p_status_text := 'Senior';
    ELSE
        p_status_text := 'Unknown';
    END IF;

    UPDATE employees
    SET status = p_status_text
    WHERE id = p_emp_id;

END;
$$;


DO $$
DECLARE
    v_status VARCHAR(50);
BEGIN

    CALL update_employee_status(1, v_status);
    RAISE NOTICE 'Employee 1 New Status: %', v_status;

    CALL update_employee_status(4, v_status);
    RAISE NOTICE 'Employee 4 New Status: %', v_status;

END $$;

SELECT id, name, salary, status FROM employees ORDER BY id;