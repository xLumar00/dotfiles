#!/bin/bash

# ====================================================================================================
# sync_time.sh
# Force an NTP time synchronization.
# ====================================================================================================

# Enable NTP, restart chronyd, and apply a step correction.
sudo timedatectl set-ntp true || exit 1
sudo systemctl restart chronyd || exit 1
sleep 3
sudo chronyc makestep
timedatectl status


# ====================================================================================================
