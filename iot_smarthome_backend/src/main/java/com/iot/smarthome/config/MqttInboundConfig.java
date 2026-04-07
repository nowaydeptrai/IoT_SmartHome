package com.iot.smarthome.config;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.iot.smarthome.command_log.entity.CommandLog;
import com.iot.smarthome.command_log.repository.CommandLogRepository;
import com.iot.smarthome.device.entity.Device;
import com.iot.smarthome.device.repository.DeviceRepository;
import com.iot.smarthome.power_reading.entity.PowerReading;
import com.iot.smarthome.power_reading.repository.PowerReadingRepository;
import lombok.extern.slf4j.Slf4j;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.integration.annotation.ServiceActivator;
import org.springframework.integration.channel.DirectChannel;
import org.springframework.integration.mqtt.core.MqttPahoClientFactory;
import org.springframework.integration.mqtt.inbound.MqttPahoMessageDrivenChannelAdapter;
import org.springframework.integration.mqtt.support.DefaultPahoMessageConverter;
import org.springframework.messaging.MessageChannel;
import org.springframework.messaging.MessageHandler;

import org.springframework.context.event.EventListener;
import org.springframework.integration.mqtt.event.MqttIntegrationEvent;
import org.springframework.integration.mqtt.event.MqttConnectionFailedEvent;
import org.springframework.integration.mqtt.event.MqttSubscribedEvent;

import java.util.Map;
import java.util.Optional;

@Configuration
@Slf4j
public class MqttInboundConfig {

    private final PowerReadingRepository powerReadingRepository;
    private final DeviceRepository deviceRepository;
    private final MqttPahoClientFactory mqttClientFactory;
    private final ObjectMapper objectMapper;
    private final CommandLogRepository commandLogRepository;

    public MqttInboundConfig(PowerReadingRepository powerReadingRepository,
                             DeviceRepository deviceRepository,
                             MqttPahoClientFactory mqttClientFactory,
                             ObjectMapper objectMapper,
                             CommandLogRepository commandLogRepository) {
        this.powerReadingRepository = powerReadingRepository;
        this.deviceRepository = deviceRepository;
        this.mqttClientFactory = mqttClientFactory;
        this.objectMapper = objectMapper;
        this.commandLogRepository = commandLogRepository;
    }

    @Bean
    public MessageChannel mqttInboundChannel() {
        return new DirectChannel();
    }

    @Bean
    public MqttPahoMessageDrivenChannelAdapter inbound(MessageChannel mqttInboundChannel) {
        String inboundId = "Spring-In-" + java.util.UUID.randomUUID().toString().substring(0, 8);
        MqttPahoMessageDrivenChannelAdapter adapter =
                new MqttPahoMessageDrivenChannelAdapter(inboundId,
                        mqttClientFactory, "/test/led/status", "/test/led/power");
        adapter.setCompletionTimeout(5000);
        adapter.setConverter(new DefaultPahoMessageConverter());
        adapter.setQos(1);
        adapter.setOutputChannel(mqttInboundChannel);
        return adapter;
    }

    @Bean
    @ServiceActivator(inputChannel = "mqttInboundChannel")
    public MessageHandler handler() {
        return message -> {
            String payload = message.getPayload().toString();
            String topic = (String) message.getHeaders().get("mqtt_receivedTopic");
            log.info("[MQTT INBOUND] Received on {}: {}", topic, payload);

            try {
                if (payload.startsWith("{") || (payload.contains("PZEM") && payload.contains("U="))) {
                    Double voltage, current, power, energy;

                    if (payload.startsWith("{")) {
                        @SuppressWarnings("unchecked")
                        Map<String, Object> data = objectMapper.readValue(payload, Map.class);
                        voltage = parseDouble(data.get("voltage"));
                        current = parseDouble(data.get("current"));
                        power = parseDouble(data.get("power"));
                        energy = parseDouble(data.get("energy"));
                    } else {
                        voltage = extractValue(payload, "U=", "V");
                        current = extractValue(payload, "I=", "A");
                        power = extractValue(payload, "P=", "W");
                        energy = extractValue(payload, "E=", "kWh");
                    }

                    if (voltage != null) {
                        Optional<Device> deviceOpt = deviceRepository.findFirstByType("lamp");
                        if (deviceOpt.isPresent()) {
                            Device device = deviceOpt.get();
                            
                            // FORCE ZERO IF OFF (as requested by user)
                            if (!device.getIsOn()) {
                                log.info("[MQTT INBOUND] Device is OFF, forcing zero power reading.");
                                voltage = 0.0;
                                current = 0.0;
                                power = 0.0;
                                energy = 0.0;
                            }

                            PowerReading reading = PowerReading.builder()
                                    .device(device)
                                    .voltage(voltage)
                                    .current(current)
                                    .power(power)
                                    .energy(energy)
                                    .build();
                            powerReadingRepository.save(reading);
                        }
                    }
                } else if (payload.equalsIgnoreCase("ON") || payload.equalsIgnoreCase("OFF")) {
                    log.info("[MQTT INBOUND] ESP confirmed status is now: {}", payload);
                    boolean isOn = payload.equalsIgnoreCase("ON");
                    
                    Optional<Device> deviceOpt = deviceRepository.findFirstByType("lamp");
                    if (deviceOpt.isPresent()) {
                        Device device = deviceOpt.get();
                        device.setIsOn(isOn);
                        deviceRepository.save(device);
                        
                        // LOG HISTORY
                        commandLogRepository.save(CommandLog.builder()
                                .device(device)
                                .command("Device turned " + payload + " via Physical Switch/Other")
                                .source("Hardware/MQTT")
                                .build());
                        
                        // If turning OFF, immediately save a zero reading for the UI
                        if (!isOn) {
                            PowerReading zeroReading = PowerReading.builder()
                                    .device(device)
                                    .voltage(0.0)
                                    .current(0.0)
                                    .power(0.0)
                                    .energy(0.0)
                                    .build();
                            powerReadingRepository.save(zeroReading);
                            log.info("[MQTT INBOUND] Saved zero reading for OFF state.");
                        }
                    }
                }
            } catch (Exception e) {
                log.error("Error parsing MQTT status message", e);
            }
        };
    }

    @EventListener
    public void handleMqttEvent(MqttIntegrationEvent event) {
        if (event instanceof MqttConnectionFailedEvent) {
            log.error("[MQTT ERROR] Connection failed for adapter: {}", event.getSource());
        } else if (event instanceof MqttSubscribedEvent) {
            log.info("[MQTT INBOUND] Successfully subscribed. Event source: {}", event.getSource());
        } else {
            log.info("[MQTT EVENT] Received event: {}", event.getClass().getSimpleName());
        }
    }

    private Double extractValue(String payload, String prefix, String suffix) {
        try {
            int start = payload.indexOf(prefix);
            if (start == -1) return null;
            start += prefix.length();
            int end = payload.indexOf(suffix, start);
            if (end == -1) return null;
            String val = payload.substring(start, end).trim();
            return Double.parseDouble(val);
        } catch (Exception e) {
            return null;
        }
    }

    private Double parseDouble(Object obj) {
        if (obj == null) return null;
        try {
            return Double.parseDouble(obj.toString());
        } catch (Exception e) {
            return null;
        }
    }
}
