/* Course: CSC409 Advanced Java Programming
 * Unit 7.3: Introduction to Java Web Frameworks - a Spring Boot REST controller
 * @SpringBootApplication starts an embedded Tomcat; @RestController maps HTTP requests to
 * methods (GET/POST/PUT/DELETE /api/students) and returns objects that become JSON.
 * Needs Spring Boot 3.x and Java 17+ (spring-boot-starter-web). Create a project at
 * start.spring.io, save this as src/main/java/com/example/demo/aj_spring_boot_rest_controller.java
 * and run: mvn spring-boot:run   then try: curl http://localhost:8080/api/students
 */
package com.example.demo;

import java.util.ArrayList;
import java.util.List;
import java.util.concurrent.atomic.AtomicInteger;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Service;
import org.springframework.web.bind.annotation.*;

@SpringBootApplication                         // configuration + auto-configuration + component scan
class aj_spring_boot_rest_controller {
    public static void main(String[] args) {
        SpringApplication.run(aj_spring_boot_rest_controller.class, args);
    }
}

// Model: a plain Java object; Jackson converts it to and from JSON using getters/setters
class Student {
    private int id;
    private String name;
    private String program;

    public Student() { }

    public Student(int id, String name, String program) {
        this.id = id;
        this.name = name;
        this.program = program;
    }

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }
    public String getName() { return name; }
    public void setName(String name) { this.name = name; }
    public String getProgram() { return program; }
    public void setProgram(String program) { this.program = program; }
}

// Service layer: business logic, here an in-memory list instead of a database
@Service
class StudentService {
    private final List<Student> students = new ArrayList<>();
    private final AtomicInteger nextId = new AtomicInteger(1);

    StudentService() {
        add(new Student(0, "Asha", "BSc CSIT"));
        add(new Student(0, "Bikash", "BIT"));
    }

    synchronized List<Student> all() { return new ArrayList<>(students); }

    synchronized Student find(int id) {
        return students.stream().filter(s -> s.getId() == id).findFirst().orElse(null);
    }

    synchronized Student add(Student s) {
        s.setId(nextId.getAndIncrement());
        students.add(s);
        return s;
    }

    synchronized boolean remove(int id) { return students.removeIf(s -> s.getId() == id); }
}

// Controller: maps URLs to methods; the service is injected through the constructor
@RestController
@RequestMapping("/api/students")
class StudentController {
    private final StudentService service;

    StudentController(StudentService service) {   // dependency injection
        this.service = service;
    }

    @GetMapping
    List<Student> list() {
        return service.all();
    }

    @GetMapping("/{id}")
    ResponseEntity<Student> get(@PathVariable int id) {
        Student s = service.find(id);
        return s == null ? ResponseEntity.notFound().build() : ResponseEntity.ok(s);
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    Student create(@RequestBody Student s) {      // JSON body -> Student
        return service.add(s);
    }

    @PutMapping("/{id}")
    ResponseEntity<Student> update(@PathVariable int id, @RequestBody Student changes) {
        Student s = service.find(id);
        if (s == null) {
            return ResponseEntity.notFound().build();
        }
        s.setName(changes.getName());
        s.setProgram(changes.getProgram());
        return ResponseEntity.ok(s);
    }

    @DeleteMapping("/{id}")
    ResponseEntity<Void> delete(@PathVariable int id) {
        return service.remove(id) ? ResponseEntity.noContent().build() : ResponseEntity.notFound().build();
    }

    @GetMapping("/hello")                           // query parameter with a default value
    String hello(@RequestParam(defaultValue = "World") String name) {
        return "Hello, " + name + "!";
    }
}
