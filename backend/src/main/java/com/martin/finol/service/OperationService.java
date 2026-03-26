package com.martin.finol.service;

import com.martin.finol.entity.Operation;
import com.martin.finol.repository.OperationRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.Optional;

@Service
@RequiredArgsConstructor
public class OperationService {

    private final OperationRepository operationRepository;

    public List<Operation> findAll() {
        return operationRepository.findAll();
    }

    public Optional<Operation> findById(Long id) {
        return operationRepository.findById(id);
    }

    public List<Operation> findByClientId(Long clientId) {
        return operationRepository.findByClientId(clientId);
    }

    public Operation create(Operation operation) {
        return operationRepository.save(operation);
    }

    public Operation update(Operation operation) {
        return operationRepository.save(operation);
    }

    public void delete(Long id) {
        operationRepository.deleteById(id);
    }
}
