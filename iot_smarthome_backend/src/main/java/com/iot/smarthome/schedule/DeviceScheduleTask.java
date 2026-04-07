package com.iot.smarthome.schedule;

import com.iot.smarthome.device.entity.Device;
import com.iot.smarthome.mqtt.service.MqttService;
import com.iot.smarthome.schedule.entity.DeviceSchedule;
import com.iot.smarthome.schedule.repository.DeviceScheduleRepository;
import lombok.extern.slf4j.Slf4j;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

import java.time.format.DateTimeFormatter;
import java.util.List;

@Component
@Slf4j
public class DeviceScheduleTask {

    private final DeviceScheduleRepository scheduleRepository;
    private final MqttService mqttService;
    private static final DateTimeFormatter TIME_FORMATTER = DateTimeFormatter.ofPattern("HH:mm");

    public DeviceScheduleTask(DeviceScheduleRepository scheduleRepository, MqttService mqttService) {
        this.scheduleRepository = scheduleRepository;
        this.mqttService = mqttService;
    }

    @Scheduled(cron = "0 * * * * *") // Run every minute
    @Transactional
    public void executeSchedules() {
        // Use Asia/Ho_Chi_MinH timezone for Vietnam
        String now = java.time.LocalTime.now(java.time.ZoneId.of("Asia/Ho_Chi_Minh")).format(TIME_FORMATTER);
        log.info("[SCHEDULE] Checking for time: {}", now);

        List<DeviceSchedule> dueSchedules = scheduleRepository.findByTimeAndIsEnabledTrue(now);
        for (DeviceSchedule schedule : dueSchedules) {
            Device device = schedule.getDevice();
            if (device != null) {
                String topic = device.getMqttTopicCmd();
                if (topic == null || topic.isEmpty()) {
                    topic = "/test/led/cmd";
                }
                String payload = schedule.getAction();
                log.info("Executing schedule {}: {} -> {}", schedule.getId(), topic, payload);
                mqttService.publish(topic, payload);
            }
        }
    }
}
