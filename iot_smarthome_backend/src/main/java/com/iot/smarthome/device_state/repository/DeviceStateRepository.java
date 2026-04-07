package com.iot.smarthome.device_state.repository;

import com.iot.smarthome.device_state.entity.DeviceState;
import org.springframework.data.jpa.repository.JpaRepository;

public interface DeviceStateRepository extends JpaRepository<DeviceState, Long> {
}
