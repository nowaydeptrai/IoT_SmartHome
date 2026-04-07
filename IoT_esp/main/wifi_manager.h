#ifndef WIFI_MANAGER_H
#define WIFI_MANAGER_H

#include "esp_err.h"
#include <stdbool.h>

#ifdef __cplusplus
extern "C" {
#endif

/**
 * @brief Initialize Wi-Fi and Provisioning components.
 * 
 * If the device is already provisioned, it connects to the saved Wi-Fi.
 * If not, it starts BLE provisioning and prints the QR code.
 */
void wifi_manager_init(void);

/**
 * @brief Reset the Wi-Fi provisioning credentials and restart the device.
 */
void wifi_manager_reset_provisioning(void);

/**
 * @brief Block until Wi-Fi is connected and IP is obtained.
 * 
 * @return true if successful, false if timed out or failed.
 */
bool wifi_manager_wait_for_connection(void);

#ifdef __cplusplus
}
#endif

#endif // WIFI_MANAGER_H
