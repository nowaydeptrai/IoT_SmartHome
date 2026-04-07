idf_component_register(
    SRCS "app_main.c" "wifi_manager.c"
    PRIV_REQUIRES esp_wifi nvs_flash wifi_provisioning esp_driver_gpio esp_driver_uart mqtt
    INCLUDE_DIRS "."
)