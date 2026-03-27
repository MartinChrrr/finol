package com.martin.finol.service;

import com.martin.finol.entity.Operation;
import com.martin.finol.repository.OperationRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.util.List;
import java.util.Optional;

@Service
@RequiredArgsConstructor
public class OperationService {

    private final OperationRepository operationRepository;
    private final CobolService cobolService;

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

    public Operation calculate(Long id) {
        Operation operation = operationRepository.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("Operation not found: " + id));
        try {
            BigDecimal result = cobolService.calculer(
                    operation.getOperationType(),
                    operation.getAmount(),
                    operation.getRate(),
                    operation.getDurationMonths()
            );
            operation.setResult(result);
            operation.setStatus("CALCULATED");
        } catch (Exception e) {
            operation.setStatus("ERROR");
        }
        return operationRepository.save(operation);
    }
}
