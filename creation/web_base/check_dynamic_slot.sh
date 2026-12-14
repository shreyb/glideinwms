#!/bin/bash

# SPDX-FileCopyrightText: 2026 Fermi Research Alliance, LLC
# SPDX-License-Identifier: Apache-2.0

# Description;
#   This script checks if a partitionable slot has any active dynamic sub-slots. Once the slot does not, it will advertise
#   an epoch timestamp in the classad GLIDEIN_LastDynamicSlotTime.

function advertise {
    # atype is the type of the value as defined by GlideinWMS:
    #   I - integer
    #   S - quoted string
    #   C - unquoted string (i.e. Condor keyword or expression)
    key="$1"
    value="$2"
    atype="$3"

    if [ "$glidein_config" != "NONE" ]; then
        add_config_line $key "$value"
        add_condor_vars_line $key "$atype" "-" "+" "Y" "Y" "+"
    fi

    if [ "$atype" = "S" ]; then
        echo "$key = \"$value\""
    else
        echo "$key = $value"
    fi
}

# import add_config_line and add_condor_vars_line functions

add_config_line_source=`grep '^ADD_CONFIG_LINE_SOURCE ' ${glidein_config} | awk '{print $2}'`
         condor_vars_file=`grep -i '^CONDOR_VARS_FILE ' ${glidein_config} | awk '{print $2}'`
                     error_gen=`grep '^ERROR_GEN_PATH ' ${glidein_config} | awk '{print $2}'`

source ${add_config_line_source}

info "Counting active dynamic slots..."

# Count active dynamic slots directly on this startd
DYN_COUNT=$(condor_status -startd -direct "$(hostname -f)" -af SlotType 2>/dev/null | grep -c "^Dynamic$")

NOW=$(date +%s)

if [ "$DYN_COUNT" -eq 0 ]; then
    LAST_ACTIVE=$NOW
    advertise "GLIDEIN_LastActiveDynamicSlotTime" "$LAST_ACTIVE" "I"
fi

advertise "GLIDEIN_ActiveDynamicSlotCount" "$DYN_COUNT" "I"