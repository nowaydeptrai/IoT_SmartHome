package com.iot.smarthome.home.repository;

import com.iot.smarthome.home.entity.Home;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;

public interface HomeRepository extends JpaRepository<Home, Long> {
    Optional<Home> findFirstByUserId(Long userId);
}
