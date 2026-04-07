package com.iot.smarthome.command_log.repository;

import com.iot.smarthome.command_log.entity.CommandLog;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface CommandLogRepository extends JpaRepository<CommandLog, Long> {
    List<CommandLog> findAllByDeviceIdOrderByIdDesc(Long deviceId);
}
