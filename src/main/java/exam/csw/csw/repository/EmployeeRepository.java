package exam.csw.csw.repository;

import exam.csw.csw.model.Employee;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

/**
 * Repository interface for Employee entity.
 * Provides CRUD operations for Employee management.
 */
@Repository
public interface EmployeeRepository extends JpaRepository<Employee, Long> {
}

