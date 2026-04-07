package com.iot.smarthome.mqtt.service;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.integration.annotation.MessagingGateway;
import org.springframework.integration.mqtt.support.MqttHeaders;
import org.springframework.messaging.handler.annotation.Header;
import org.springframework.stereotype.Component;

@Component
public class MqttService {

    @MessagingGateway(defaultRequestChannel = "mqttOutboundChannel")
    public interface MqttGateway {
        void sendToMqtt(String data, @Header(MqttHeaders.TOPIC) String topic);
    }

    @Autowired
    private MqttGateway mqttGateway;

    public void publish(String topic, String payload) {
        mqttGateway.sendToMqtt(payload, topic);
    }
}
