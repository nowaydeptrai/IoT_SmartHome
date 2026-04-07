#include <stdio.h>
#include <string.h>
#include <stdbool.h>
#include <stdint.h>

#include <freertos/FreeRTOS.h>
#include <freertos/task.h>
#include <freertos/event_groups.h>

#include <esp_log.h>
#include <nvs_flash.h>
#include <esp_system.h>

#include "wifi_manager.h"

#include "driver/gpio.h"
#include "driver/uart.h"
#include "mqtt_client.h"

static const char *TAG = "iot_house";

#define RELAY_GPIO       4
#define LED_GPIO         8
#define SWITCH_GPIO      2     // Cong tac vat ly noi vao chan 2

#define BROKER_URL       "mqtt://broker.emqx.io"
#define TOPIC_CONTROL    "/test/led/cmd"
#define TOPIC_STATUS     "/test/led/status"
#define TOPIC_POWER      "/test/led/power"
#define TOPIC_WIFI       "/test/led/wifi"

#define PZEM_UART_NUM    UART_NUM_1
#define PZEM_TXD_PIN     GPIO_NUM_10   // ESP TX -> PZEM RX
#define PZEM_RXD_PIN     GPIO_NUM_9    // ESP RX <- PZEM TX
#define PZEM_BAUD_RATE   9600
#define PZEM_BUF_SIZE    512
#define PZEM_ADDR        0xF8

static esp_mqtt_client_handle_t mqtt_client = NULL;
static bool is_mqtt_ready = false;
static int relay_state = 0;

typedef struct {
    float voltage;
    float current;
    float power;
    float energy;
    float frequency;
    float pf;
} pzem_data_t;

static uint16_t modbus_crc16(const uint8_t *data, uint16_t len)
{
    uint16_t crc = 0xFFFF;

    for (uint16_t pos = 0; pos < len; pos++) {
        crc ^= (uint16_t)data[pos];
        for (int i = 0; i < 8; i++) {
            if (crc & 0x0001) {
                crc >>= 1;
                crc ^= 0xA001;
            } else {
                crc >>= 1;
            }
        }
    }
    return crc;
}

static void publish_status(void)
{
    if (is_mqtt_ready && mqtt_client != NULL) {
        const char *msg = relay_state ? "ON" : "OFF";
        esp_mqtt_client_publish(mqtt_client, TOPIC_STATUS, msg, 0, 1, 0);
        ESP_LOGI(TAG, "Cap nhat App: %s (State=%d)", msg, relay_state);
    }
}

static void publish_wifi_status(const char *msg)
{
    if (is_mqtt_ready && mqtt_client != NULL && msg != NULL) {
        esp_mqtt_client_publish(mqtt_client, TOPIC_WIFI, msg, 0, 1, 0);
    }
}

void update_outputs(int new_state)
{
    relay_state = new_state ? 1 : 0;

    gpio_set_level(RELAY_GPIO, relay_state);
    gpio_set_level(LED_GPIO, relay_state);

    vTaskDelay(pdMS_TO_TICKS(100));
    publish_status();
}

void hardware_init(void)
{
    gpio_reset_pin(RELAY_GPIO);
    gpio_set_direction(RELAY_GPIO, GPIO_MODE_OUTPUT);

    gpio_reset_pin(LED_GPIO);
    gpio_set_direction(LED_GPIO, GPIO_MODE_OUTPUT);

    gpio_reset_pin(SWITCH_GPIO);
    gpio_set_direction(SWITCH_GPIO, GPIO_MODE_INPUT);
    gpio_set_pull_mode(SWITCH_GPIO, GPIO_PULLUP_ONLY);

    relay_state = 0;
    gpio_set_level(RELAY_GPIO, 0);
    gpio_set_level(LED_GPIO, 0);

    ESP_LOGI(TAG, "GPIO init xong | RELAY=%d LED=%d SWITCH=%d",
             RELAY_GPIO, LED_GPIO, SWITCH_GPIO);
}

void pzem_uart_init(void)
{
    uart_config_t uart_config = {
        .baud_rate = PZEM_BAUD_RATE,
        .data_bits = UART_DATA_8_BITS,
        .parity = UART_PARITY_DISABLE,
        .stop_bits = UART_STOP_BITS_1,
        .flow_ctrl = UART_HW_FLOWCTRL_DISABLE,
        .source_clk = UART_SCLK_DEFAULT,
    };

    ESP_ERROR_CHECK(uart_param_config(PZEM_UART_NUM, &uart_config));
    ESP_ERROR_CHECK(uart_set_pin(PZEM_UART_NUM,
                                 PZEM_TXD_PIN,
                                 PZEM_RXD_PIN,
                                 UART_PIN_NO_CHANGE,
                                 UART_PIN_NO_CHANGE));
    ESP_ERROR_CHECK(uart_driver_install(PZEM_UART_NUM, PZEM_BUF_SIZE, 0, 0, NULL, 0));

    uart_flush_input(PZEM_UART_NUM);
    ESP_LOGI(TAG, "PZEM UART init OK | TX=%d RX=%d", PZEM_TXD_PIN, PZEM_RXD_PIN);
}

static bool pzem_read_once(pzem_data_t *out)
{
    uint8_t cmd[8] = {
        PZEM_ADDR, 0x04,
        0x00, 0x00,
        0x00, 0x0A,
        0x00, 0x00
    };

    uint16_t crc = modbus_crc16(cmd, 6);
    cmd[6] = crc & 0xFF;
    cmd[7] = (crc >> 8) & 0xFF;

    uart_flush_input(PZEM_UART_NUM);

    int written = uart_write_bytes(PZEM_UART_NUM, (const char *)cmd, sizeof(cmd));
    if (written != sizeof(cmd)) {
        ESP_LOGW(TAG, "PZEM write fail");
        return false;
    }

    uint8_t resp[25] = {0};
    int total = 0;
    TickType_t deadline = xTaskGetTickCount() + pdMS_TO_TICKS(1500);

    while (total < 25 && xTaskGetTickCount() < deadline) {
        int got = uart_read_bytes(PZEM_UART_NUM,
                                  resp + total,
                                  25 - total,
                                  pdMS_TO_TICKS(50));
        if (got > 0) {
            total += got;
        }
    }

    if (total < 25) {
        ESP_LOGW(TAG, "PZEM nhan %d/25 bytes", total);
        return false;
    }

    if (resp[0] != PZEM_ADDR || resp[1] != 0x04 || resp[2] != 0x14) {
        ESP_LOGW(TAG, "PZEM frame invalid: %02X %02X %02X", resp[0], resp[1], resp[2]);
        return false;
    }

    uint16_t crc_calc = modbus_crc16(resp, 23);
    uint16_t crc_recv = (uint16_t)resp[23] | ((uint16_t)resp[24] << 8);
    if (crc_calc != crc_recv) {
        ESP_LOGW(TAG, "PZEM CRC fail calc=0x%04X recv=0x%04X", crc_calc, crc_recv);
        return false;
    }

    uint16_t voltage_raw = ((uint16_t)resp[3] << 8) | resp[4];

    uint32_t current_raw = ((uint32_t)resp[5] << 8) | resp[6];
    current_raw |= (((uint32_t)resp[7] << 8) | resp[8]) << 16;

    uint32_t power_raw = ((uint32_t)resp[9] << 8) | resp[10];
    power_raw |= (((uint32_t)resp[11] << 8) | resp[12]) << 16;

    uint32_t energy_raw = ((uint32_t)resp[13] << 8) | resp[14];
    energy_raw |= (((uint32_t)resp[15] << 8) | resp[16]) << 16;

    uint16_t freq_raw = ((uint16_t)resp[17] << 8) | resp[18];
    uint16_t pf_raw   = ((uint16_t)resp[19] << 8) | resp[20];

    out->voltage   = voltage_raw / 10.0f;
    out->current   = current_raw / 1000.0f;
    out->power     = power_raw / 10.0f;
    out->energy    = energy_raw / 1000.0f;
    out->frequency = freq_raw / 10.0f;
    out->pf        = pf_raw / 100.0f;

    if (out->voltage < 80.0f || out->voltage > 260.0f) return false;
    if (out->current < 0.0f || out->current > 100.0f) return false;
    if (out->power < 0.0f || out->power > 25000.0f) return false;
    if (out->frequency < 40.0f || out->frequency > 70.0f) return false;
    if (out->pf < 0.0f || out->pf > 1.0f) return false;

    return true;
}

bool pzem_read_measurements(pzem_data_t *out)
{
    pzem_data_t sample;
    float sum_v = 0, sum_i = 0, sum_p = 0, sum_e = 0, sum_f = 0, sum_pf = 0;
    int ok = 0;

    for (int i = 0; i < 3; i++) {
        if (pzem_read_once(&sample)) {
            sum_v  += sample.voltage;
            sum_i  += sample.current;
            sum_p  += sample.power;
            sum_e  += sample.energy;
            sum_f  += sample.frequency;
            sum_pf += sample.pf;
            ok++;
        }
        vTaskDelay(pdMS_TO_TICKS(120));
    }

    if (ok == 0) {
        return false;
    }

    out->voltage   = sum_v / ok;
    out->current   = sum_i / ok;
    out->power     = sum_p / ok;
    out->energy    = sum_e / ok;
    out->frequency = sum_f / ok;
    out->pf        = sum_pf / ok;

    return true;
}

void publish_pzem_data(const pzem_data_t *data)
{
    if (!is_mqtt_ready || mqtt_client == NULL) return;

    char msg[180];
    snprintf(msg, sizeof(msg),
             "{\"voltage\":%.1f,\"current\":%.3f,\"power\":%.1f,"
             "\"energy\":%.3f,\"frequency\":%.1f,\"pf\":%.2f}",
             data->voltage,
             data->current,
             data->power,
             data->energy,
             data->frequency,
             data->pf);

    esp_mqtt_client_publish(mqtt_client, TOPIC_POWER, msg, 0, 1, 0);
}

void pzem_task(void *pvParameters)
{
    pzem_data_t data;

    vTaskDelay(pdMS_TO_TICKS(3000));

    while (1) {
        if (pzem_read_measurements(&data)) {
            ESP_LOGI(TAG,
                     "PZEM | U=%.1f V | I=%.3f A | P=%.1f W | E=%.3f kWh | F=%.1f Hz | PF=%.2f",
                     data.voltage,
                     data.current,
                     data.power,
                     data.energy,
                     data.frequency,
                     data.pf);

            if (data.voltage > 100.0f && data.current < 0.001f && data.power < 0.5f) {
                ESP_LOGW(TAG, "Co dien ap nhung khong thay dong tai -> kiem tra day qua CT/PZEM");
            }

            publish_pzem_data(&data);
        } else {
            ESP_LOGW(TAG, "Khong doc duoc du lieu PZEM");
        }

        vTaskDelay(pdMS_TO_TICKS(2000));
    }
}

static void reset_wifi_and_reprovision(void)
{
    ESP_LOGW(TAG, "RESETTING_WIFI");

    publish_wifi_status("RESETTING_WIFI");
    vTaskDelay(pdMS_TO_TICKS(500));

    if (mqtt_client != NULL) {
        esp_mqtt_client_stop(mqtt_client);
    }
    is_mqtt_ready = false;

    wifi_manager_reset_provisioning();
}

void switch_task(void *pvParameters)
{
    TickType_t press_start_tick = 0;
    bool is_pressing = false;

    while (1) {
        int level = gpio_get_level(SWITCH_GPIO);

        if (level == 0) { // Pressed (Pull-up)
            if (!is_pressing) {
                is_pressing = true;
                press_start_tick = xTaskGetTickCount();
            } else {
                // Long press check (10 seconds)
                if (xTaskGetTickCount() - press_start_tick > pdMS_TO_TICKS(10000)) {
                    reset_wifi_and_reprovision();
                }
            }
        } else { // Released
            if (is_pressing) {
                is_pressing = false;
                TickType_t duration = xTaskGetTickCount() - press_start_tick;

                if (duration < pdMS_TO_TICKS(2000)) { // Short press (< 2s)
                    int next_state = !relay_state;
                    ESP_LOGI(TAG, "Nhan nut vat ly -> %s", next_state ? "BAT" : "TAT");
                    update_outputs(next_state);
                }
            }
        }
        vTaskDelay(pdMS_TO_TICKS(50));
    }
}

static void mqtt_event_handler(void *handler_args, esp_event_base_t base, int32_t event_id, void *event_data)
{
    esp_mqtt_event_handle_t event = event_data;
    mqtt_client = event->client;

    switch ((esp_mqtt_event_id_t)event_id) {
        case MQTT_EVENT_CONNECTED:
            ESP_LOGI(TAG, "MQTT DA KET NOI!");
            is_mqtt_ready = true;
            esp_mqtt_client_subscribe(mqtt_client, TOPIC_CONTROL, 0);
            publish_status();
            publish_wifi_status("WIFI_CONNECTED");
            break;

        case MQTT_EVENT_DISCONNECTED:
            ESP_LOGW(TAG, "MAT KET NOI MQTT!");
            is_mqtt_ready = false;
            break;

        case MQTT_EVENT_DATA: {
            char data[64] = {0};
            int len = event->data_len;

            if (len >= (int)sizeof(data)) {
                len = sizeof(data) - 1;
            }

            memcpy(data, event->data, len);
            data[len] = '\0';

            ESP_LOGI(TAG, "Du lieu tu App: %s", data);

            // Using strstr for resilience against hidden characters
            if (strstr(data, "ON") != NULL) {
                ESP_LOGI(TAG, "App ra lenh: BAT");
                update_outputs(1);
            } else if (strstr(data, "OFF") != NULL) {
                ESP_LOGI(TAG, "App ra lenh: TAT");
                update_outputs(0);
            } else if (strstr(data, "TOGGLE") != NULL) {
                ESP_LOGI(TAG, "App ra lenh: DAO TRANG THAI");
                update_outputs(!relay_state);
            } else if (strstr(data, "RESET_WIFI") != NULL || strstr(data, "CHANGE_WIFI") != NULL) {
                ESP_LOGW(TAG, "App yeu cau DOI WIFI");
                reset_wifi_and_reprovision();
            } else {
                ESP_LOGW(TAG, "Lenh khong hop le: %s", data);
            }
            break;
        }

        default:
            break;
    }
}

void mqtt_app_start(void)
{
    esp_mqtt_client_config_t mqtt_cfg = {
        .broker.address.uri = BROKER_URL,
    };

    esp_mqtt_client_handle_t client = esp_mqtt_client_init(&mqtt_cfg);
    esp_mqtt_client_register_event(client, ESP_EVENT_ANY_ID, mqtt_event_handler, NULL);
    esp_mqtt_client_start(client);
}

void app_main(void)
{
    esp_err_t ret = nvs_flash_init();
    if (ret == ESP_ERR_NVS_NO_FREE_PAGES || ret == ESP_ERR_NVS_NEW_VERSION_FOUND) {
        ESP_ERROR_CHECK(nvs_flash_erase());
        ESP_ERROR_CHECK(nvs_flash_init());
    }

    hardware_init();
    pzem_uart_init();

    // Initialize networking
    wifi_manager_init();

    xTaskCreate(switch_task, "switch_task", 2048, NULL, 10, NULL);
    xTaskCreate(pzem_task, "pzem_task", 4096, NULL, 9, NULL);

    ESP_LOGI(TAG, "WAITING_FOR_WIFI_CONNECTION...");
    if (wifi_manager_wait_for_connection()) {
        ESP_LOGI(TAG, "STARTING_MQTT_CLIENT...");
        mqtt_app_start();
    } else {
        ESP_LOGE(TAG, "FAILED TO CONNECT TO WIFI");
    }

    while (1) {
        vTaskDelay(pdMS_TO_TICKS(1000));
    }
}