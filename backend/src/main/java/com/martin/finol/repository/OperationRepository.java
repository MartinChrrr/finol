package com.martin.finol.repository;

import com.martin.finol.entity.Operation;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface OperationRepository extends JpaRepository<Operation, Long> {

    List<Operation> findByClientId(Long clientId);
}
