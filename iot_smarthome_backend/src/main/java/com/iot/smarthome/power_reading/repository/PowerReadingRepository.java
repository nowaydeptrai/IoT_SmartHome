package com.iot.smarthome.power_reading.repository;

import com.iot.smarthome.power_reading.entity.PowerReading;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;

public interface PowerReadingRepository extends JpaRepository<PowerReading, Long> {
    Optional<PowerReading> findFirstByDeviceIdOrderByIdDesc(Long deviceId);
}
