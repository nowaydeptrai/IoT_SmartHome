package com.iot.smarthome.schedule.repository;

import com.iot.smarthome.schedule.entity.DeviceSchedule;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

public interface DeviceScheduleRepository extends JpaRepository<DeviceSchedule, Long> {
    List<DeviceSchedule> findByTimeAndIsEnabledTrue(String time);
    List<DeviceSchedule> findByDeviceId(Long deviceId);
}
