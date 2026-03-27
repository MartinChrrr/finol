package com.martin.finol.controller;

import com.martin.finol.entity.Operation;
import com.martin.finol.service.OperationService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/operations")
@RequiredArgsConstructor
public class OperationController {

    private final OperationService operationService;

    @GetMapping
    public List<Operation> findAll() {
        return operationService.findAll();
    }

    @GetMapping("/{id}")
    public ResponseEntity<Operation> findById(@PathVariable Long id) {
        return operationService.findById(id)
                .map(ResponseEntity::ok)
                .orElse(ResponseEntity.notFound().build());
    }

    @GetMapping("/client/{clientId}")
    public List<Operation> findByClientId(@PathVariable Long clientId) {
        return operationService.findByClientId(clientId);
    }

    @PostMapping
    public Operation create(@RequestBody Operation operation) {
        return operationService.create(operation);
    }

    @PutMapping("/{id}")
    public ResponseEntity<Operation> update(@PathVariable Long id, @RequestBody Operation operation) {
        return operationService.findById(id)
                .map(existing -> {
                    operation.setId(id);
                    return ResponseEntity.ok(operationService.update(operation));
                })
                .orElse(ResponseEntity.notFound().build());
    }

    @PostMapping("/{id}/calculate")
    public ResponseEntity<Operation> calculate(@PathVariable Long id) {
        try {
            return ResponseEntity.ok(operationService.calculate(id));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.notFound().build();
        }
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> delete(@PathVariable Long id) {
        return operationService.findById(id)
                .map(existing -> {
                    operationService.delete(id);
                    return ResponseEntity.noContent().<Void>build();
                })
                .orElse(ResponseEntity.notFound().build());
    }
}
