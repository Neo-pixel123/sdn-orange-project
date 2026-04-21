#!/bin/bash

echo "[*] Cleaning previous Mininet state..."
sudo mn -c

echo "[*] Starting Ryu controller..."
gnome-terminal -- bash -c "ryu-manager controller.py; exec bash" 2>/dev/null || \
x-terminal-emulator -e "bash -c 'ryu-manager controller.py; exec bash'" 2>/dev/null || \
echo "[!] Open another terminal manually and run: ryu-manager controller.py"

sleep 3

echo "[*] Starting Mininet topology..."
sudo mn --custom topo.py --topo orangetopo --controller remote --switch ovsk,protocols=OpenFlow13
