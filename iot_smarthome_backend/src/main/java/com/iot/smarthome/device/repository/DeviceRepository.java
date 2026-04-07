package com.iot.smarthome.device.repository;

import com.iot.smarthome.device.entity.Device;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface DeviceRepository extends JpaRepository<Device, Long> {
    Optional<Device> findByDeviceCode(String deviceCode);
    List<Device> findByOwnerId(Long ownerId);
    Optional<Device> findFirstByType(String type);
}
