#!/bin/bash

# Define the function to generate a safe, random MAC address
generate_random_mac() {
    # Ensures the second hex digit is '2' (e.g., F2, A2, 52).
    # This guarantees the address is a Locally Administered (LAA) and Unicast address,
    # minimizing conflict risk with actual hardware MACs.

    # Generate 5 random hexadecimal bytes (10 digits)
    local RANDOM_TAIL=$(od -An -N5 -txC /dev/urandom | tr -d ' \n')

    # Generate the first byte, ensuring it ends in '2'
    # Use printf and shell arithmetic for cross-compatibility
    local RANDOM_HEAD=$(printf '%x' $(( RANDOM % 255 )))$(printf '2')
    RANDOM_HEAD=${RANDOM_HEAD: -2} 

    # Combine the head and tail, inserting colons
    echo "${RANDOM_HEAD}:$(echo "$RANDOM_TAIL" | sed 's/\(..\)/\1:/g;s/:$//')"
}

# Define the function to change the MAC address
change_mac() {
    local INTERFACE="$1"
    local NEW_MAC="$2"

    echo ""
    echo "--- MAC Address Changer for $INTERFACE ---"
    echo "Target Interface: $INTERFACE"
    echo "New MAC Address:  $NEW_MAC"

    # 1. Bring the interface down
    echo "[*] Bringing interface $INTERFACE down..."
    ip link set dev "$INTERFACE" down

    # 2. Change the MAC address
    echo "[*] Changing MAC address to $NEW_MAC..."
    ip link set dev "$INTERFACE" address "$NEW_MAC"

    # 3. Bring the interface back up
    echo "[*] Bringing interface $INTERFACE back up..."
    ip link set dev "$INTERFACE" up

    # 4. Verify the change
    echo "[*] Verification:"
    ip link show "$INTERFACE" | grep ether
}

# --- Main Script Execution ---

# Check if the script is run as root
if [ "$EUID" -ne 0 ]; then
  echo "Please run as root (using sudo)."
  exit 1
fi

---

## 📶 1. Spoof Wireless Interface (`wlp4s0`)

# Generate a unique MAC for the Wireless card
SPOOF_MAC_WIFI=$(generate_random_mac)
echo "Generated Unique MAC for wlp4s0: $SPOOF_MAC_WIFI"

# Run the MAC change function
change_mac "wlp4s0" "$SPOOF_MAC_WIFI"

---

## 🌐 2. Spoof Wired Interface (`enp3s0`)

# Generate a second, unique MAC for the Ethernet card
SPOOF_MAC_ETH=$(generate_random_mac)
echo "Generated Unique MAC for enp3s0: $SPOOF_MAC_ETH"

# Run the MAC change function
change_mac "enp3s0" "$SPOOF_MAC_ETH"

echo ""
echo "--- ALL OPERATIONS COMPLETED ---"