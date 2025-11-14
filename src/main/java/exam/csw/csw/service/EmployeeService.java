package exam.csw.csw.service;

import exam.csw.csw.model.Employee;
import exam.csw.csw.repository.EmployeeRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

/**
 * Service class for Employee business logic.
 * Implements web service methods for employee management.
 */
@Service
@Transactional
public class EmployeeService {
    
    private final EmployeeRepository employeeRepository;
    
    @Autowired
    public EmployeeService(EmployeeRepository employeeRepository) {
        this.employeeRepository = employeeRepository;
    }
    
    /**
     * Retrieve all employees in an array.
     * 
     * @return List of all employees
     */
    public List<Employee> getEmployees() {
        return employeeRepository.findAll();
    }
    
    /**
     * Add a new employee record.
     * 
     * @param employee The employee to add
     * @return The saved employee with generated ID
     */
    public Employee addEmployees(Employee employee) {
        if (employee == null) {
            throw new IllegalArgumentException("Employee cannot be null");
        }
        if (employee.getName() == null || employee.getName().trim().isEmpty()) {
            throw new IllegalArgumentException("Employee name cannot be null or empty");
        }
        if (employee.getSalary() == null || employee.getSalary() < 0) {
            throw new IllegalArgumentException("Employee salary must be non-negative");
        }
        return employeeRepository.save(employee);
    }
    
    /**
     * Modify an existing employee record.
     * 
     * @param employee The employee to update (must have a valid ID)
     * @return The updated employee
     */
    public Employee updateEmployee(Employee employee) {
        if (employee == null) {
            throw new IllegalArgumentException("Employee cannot be null");
        }
        if (employee.getId() == null) {
            throw new IllegalArgumentException("Employee ID is required for update");
        }
        if (!employeeRepository.existsById(employee.getId())) {
            throw new IllegalArgumentException("Employee with ID " + employee.getId() + " does not exist");
        }
        if (employee.getName() == null || employee.getName().trim().isEmpty()) {
            throw new IllegalArgumentException("Employee name cannot be null or empty");
        }
        if (employee.getSalary() == null || employee.getSalary() < 0) {
            throw new IllegalArgumentException("Employee salary must be non-negative");
        }
        return employeeRepository.save(employee);
    }
}

