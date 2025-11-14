# FPT Employee Management System

A Spring Boot web service application for managing FPT company employees.

## Features

- **getEmployees**: Retrieve all employees in an array
- **addEmployees**: Add a new employee record
- **updateEmployee**: Modify an existing employee record
- Web application interface for testing the web services

## Technology Stack

- Spring Boot 3.5.7
- Java 21
- PostgreSQL Database
- Spring Data JPA
- Docker & Docker Compose

## Project Structure

```
src/main/java/exam/csw/csw/
├── model/
│   └── Employee.java          # Employee entity class
├── repository/
│   └── EmployeeRepository.java # JPA Repository
├── service/
│   └── EmployeeService.java   # Business logic layer
├── controller/
│   └── EmployeeController.java # REST API endpoints
└── config/
    └── SecurityConfig.java    # Security configuration
```

## Database Schema

The `employees` table is automatically created with the following structure:
- `id` (BIGINT, Primary Key, Auto-increment)
- `name` (VARCHAR, Not Null)
- `salary` (DOUBLE, Not Null)

## API Endpoints

- `GET /api/employees` - Get all employees
- `POST /api/employees` - Add a new employee
- `PUT /api/employees` - Update an existing employee

## Docker Optimizations

The Dockerfile has been optimized with:
- **Multi-stage build** for smaller final image
- **Layer caching** optimization (pom.xml copied separately)
- **JVM container optimizations** (G1GC, container-aware memory settings)
- **Alpine Linux** base image for minimal size
- **Health checks** with curl
- **Non-root user** for security

## Building with Docker

### Option 1: Using Docker Compose (Recommended)

This will build the application and start PostgreSQL automatically:

```bash
docker-compose up --build
```

The application will be available at: http://localhost:8081

### Option 2: Using Dockerfile Only

1. Build the Docker image:
```bash
docker build -t fpt-employee-app .
```

2. Start PostgreSQL (if not already running):
```bash
docker run -d --name fpt-postgres \
  -e POSTGRES_USER=postgres \
  -e POSTGRES_PASSWORD=postgres \
  -e POSTGRES_DB=fpt_staff \
  -p 5432:5432 \
  postgres:15-alpine
```

3. Run the application container:
```bash
docker run -d --name fpt-employee-app \
  --link fpt-postgres:postgres \
  -e SPRING_DATASOURCE_URL=jdbc:postgresql://postgres:5432/fpt_staff \
  -e SPRING_DATASOURCE_USERNAME=postgres \
  -e SPRING_DATASOURCE_PASSWORD=postgres \
  -p 8080:8080 \
  fpt-employee-app
```

## Local Development (Without Docker)

1. Make sure PostgreSQL is installed and running
2. Update `application.properties` with your database credentials
3. Run the application:
```bash
./mvnw spring-boot:run
```

## Testing the Application

1. Open your browser and navigate to: http://localhost:8081
2. Use the web interface to:
   - View all employees
   - Add new employees
   - Update existing employees

## API Usage Examples

### Get All Employees
```bash
curl http://localhost:8081/api/employees
```

### Add Employee
```bash
curl -X POST http://localhost:8081/api/employees \
  -H "Content-Type: application/json" \
  -d '{"name":"John Doe","salary":5000.00}'
```

### Update Employee
```bash
curl -X PUT http://localhost:8081/api/employees \
  -H "Content-Type: application/json" \
  -d '{"id":1,"name":"John Doe","salary":6000.00}'
```

## Notes

- The application uses Spring Security but is configured to allow all requests for simplicity
- Database tables are automatically created/updated using Hibernate DDL auto mode
- The application runs on port 8080 by default

