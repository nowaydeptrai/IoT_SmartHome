#include "wifi_manager.h"

#include <stdio.h>
#include <string.h>

#include <freertos/FreeRTOS.h>
#include <freertos/task.h>
#include <freertos/event_groups.h>

#include <esp_log.h>
#include <esp_wifi.h>
#include <esp_event.h>
#include <esp_netif.h>
#include <nvs_flash.h>
#include <esp_system.h>

#include <wifi_provisioning/manager.h>
#include <wifi_provisioning/scheme_ble.h>
#include "qrcode.h"

static const char *TAG = "wifi_manager";

#define PROV_POP         "abcd1234"

static const int WIFI_CONNECTED_EVENT = BIT0;
static EventGroupHandle_t wifi_event_group;

static void event_handler(void *arg, esp_event_base_t event_base, int32_t event_id, void *event_data)
{
    if (event_base == WIFI_EVENT && event_id == WIFI_EVENT_STA_START) {
        esp_wifi_connect();
    }
    else if (event_base == WIFI_EVENT && event_id == WIFI_EVENT_STA_DISCONNECTED) {
        wifi_event_sta_disconnected_t* disconnected = (wifi_event_sta_disconnected_t*) event_data;
        ESP_LOGW(TAG, "WiFi bi ngat (Reason: %d), dang thu connect lai...", disconnected->reason);
        esp_wifi_connect();
        xEventGroupClearBits(wifi_event_group, WIFI_CONNECTED_EVENT);
    }
    else if (event_base == IP_EVENT && event_id == IP_EVENT_STA_GOT_IP) {
        ip_event_got_ip_t* event = (ip_event_got_ip_t*) event_data;
        ESP_LOGI(TAG, "SAVED_WIFI_CONNECTED | IP: " IPSTR, IP2STR(&event->ip_info.ip));
        xEventGroupSetBits(wifi_event_group, WIFI_CONNECTED_EVENT);
    }
    else if (event_base == WIFI_PROV_EVENT && event_id == WIFI_PROV_START) {
        ESP_LOGI(TAG, "PROVISIONING_STARTED - Dang cho App ket noi BLE...");
    }
    else if (event_base == WIFI_PROV_EVENT && event_id == WIFI_PROV_CRED_RECV) {
        wifi_sta_config_t *wifi_cfg = (wifi_sta_config_t *)event_data;
        ESP_LOGI(TAG, "Da nhan WiFi credentials! SSID: %s", (char *)wifi_cfg->ssid);
    }
    else if (event_base == WIFI_PROV_EVENT && event_id == WIFI_PROV_CRED_SUCCESS) {
        ESP_LOGI(TAG, "WIFI_CREDENTIALS_SAVED - Provisioning thanh cong, thiet bi dang ket noi vao Router...");
    }
    else if (event_base == WIFI_PROV_EVENT && event_id == WIFI_PROV_END) {
        ESP_LOGI(TAG, "Provisioning ket thuc (Endpoint closed)");
        wifi_prov_mgr_deinit();
    }
}

static void get_device_service_name(char *service_name, size_t max)
{
    uint8_t mac[6];
    esp_wifi_get_mac(WIFI_IF_STA, mac);
    snprintf(service_name, max, "PROV_%02X%02X%02X", mac[3], mac[4], mac[5]);
}

static void wifi_prov_print_qr(const char *name, const char *pop)
{
    char payload[200];
    // Standard generic expected format by Espressif Provisioning apps
    snprintf(payload, sizeof(payload), "{\"ver\":\"v1\",\"name\":\"%s\",\"pop\":\"%s\",\"transport\":\"ble\"}", name, pop);
    
    ESP_LOGI(TAG, "\n\n=========================================");
    ESP_LOGI(TAG, "      DEVICE READY FOR PROVISIONING      ");
    ESP_LOGI(TAG, "=========================================");
    ESP_LOGI(TAG, "QUET MA QR NAY TREN APP FLUTTER HOAC ESP PROVISIONING:");
    ESP_LOGI(TAG, "Payload: %s", payload);
    ESP_LOGI(TAG, "-----------------------------------------");
    ESP_LOGI(TAG, "HOAC NHAP THU CONG TREN APP:");
    ESP_LOGI(TAG, "DEVICE NAME : %s", name);
    ESP_LOGI(TAG, "POP/PIN     : %s", pop);
    ESP_LOGI(TAG, "=========================================\n");

    esp_qrcode_config_t cfg = ESP_QRCODE_CONFIG_DEFAULT();
    esp_qrcode_generate(&cfg, payload);
}

void wifi_manager_init(void)
{
    ESP_ERROR_CHECK(esp_netif_init());
    ESP_ERROR_CHECK(esp_event_loop_create_default());
    wifi_event_group = xEventGroupCreate();

    ESP_ERROR_CHECK(esp_event_handler_register(WIFI_PROV_EVENT, ESP_EVENT_ANY_ID, &event_handler, NULL));
    ESP_ERROR_CHECK(esp_event_handler_register(WIFI_EVENT, ESP_EVENT_ANY_ID, &event_handler, NULL));
    ESP_ERROR_CHECK(esp_event_handler_register(IP_EVENT, IP_EVENT_STA_GOT_IP, &event_handler, NULL));

    esp_netif_create_default_wifi_sta();

    wifi_init_config_t cfg = WIFI_INIT_CONFIG_DEFAULT();
    ESP_ERROR_CHECK(esp_wifi_init(&cfg));

    bool provisioned = false;

    wifi_prov_mgr_config_t config = {
        .scheme = wifi_prov_scheme_ble,
        .scheme_event_handler = WIFI_PROV_SCHEME_BLE_EVENT_HANDLER_FREE_BTDM
    };

    ESP_ERROR_CHECK(wifi_prov_mgr_init(config));
    ESP_ERROR_CHECK(wifi_prov_mgr_is_provisioned(&provisioned));

    if (!provisioned) {
        ESP_LOGI(TAG, "NO_SAVED_WIFI_START_PROVISIONING");

        wifi_prov_mgr_endpoint_create("prov-scan");

        char service_name[16];
        get_device_service_name(service_name, sizeof(service_name));

        uint8_t custom_uuid[] = {
            0xb4, 0xdf, 0x5a, 0x1c, 0x3f, 0x6b, 0xf4, 0xbf,
            0xea, 0x4a, 0x82, 0x03, 0x04, 0x90, 0x1a, 0x02
        };
        wifi_prov_scheme_ble_set_service_uuid(custom_uuid);

        ESP_ERROR_CHECK(wifi_prov_mgr_start_provisioning(
            WIFI_PROV_SECURITY_1,
            (const void *)PROV_POP,
            service_name,
            NULL
        ));

        wifi_prov_print_qr(service_name, PROV_POP);
    } else {
        ESP_LOGI(TAG, "FOUND_SAVED_WIFI");
        wifi_prov_mgr_deinit();

        ESP_LOGI(TAG, "CONNECTING_SAVED_WIFI");
        ESP_ERROR_CHECK(esp_wifi_set_mode(WIFI_MODE_STA));
        ESP_ERROR_CHECK(esp_wifi_start());
    }
}

void wifi_manager_reset_provisioning(void)
{
    ESP_LOGW(TAG, "FACTORY_RESET_TRIGGERED");
    esp_wifi_disconnect();
    
    wifi_prov_mgr_reset_provisioning();
    esp_wifi_restore();

    vTaskDelay(pdMS_TO_TICKS(1000));
    ESP_LOGW(TAG, "RESTART_TO_PROVISION");
    esp_restart();
}

bool wifi_manager_wait_for_connection(void)
{
    EventBits_t bits = xEventGroupWaitBits(wifi_event_group, WIFI_CONNECTED_EVENT, pdFALSE, pdTRUE, portMAX_DELAY);
    return (bits & WIFI_CONNECTED_EVENT) != 0;
}
