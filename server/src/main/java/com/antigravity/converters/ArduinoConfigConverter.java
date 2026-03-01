package com.antigravity.converters;

import com.antigravity.protocols.arduino.ArduinoConfig;
import java.util.ArrayList;
import java.util.Map;
import java.util.HashMap;

public class ArduinoConfigConverter {
  public static ArduinoConfig fromProto(com.antigravity.proto.ArduinoConfig proto) {
    Map<String, Integer> voltageConfigs = new HashMap<>();
    for (com.antigravity.proto.VoltageConfig vc : proto.getVoltageConfigsList()) {
      voltageConfigs.put(String.valueOf(vc.getLane()), vc.getMaxVoltage());
    }

    return new ArduinoConfig(
        proto.getName(),
        proto.getCommPort(),
        proto.getBaudRate(),
        proto.getDebounceUs(),
        proto.getHardwareType(),
        proto.getGlobalInvertLanes(),
        proto.getNormallyClosedRelays(),
        proto.getGlobalInvertLights(),
        proto.getUsePitsAsLaps(),
        proto.getUseLapsForSegments(),
        ArduinoConfig.LapPinPitBehavior.values()[proto.getLapPinPitBehaviorValue()],
        new ArrayList<>(proto.getDigitalIdsList()),
        new ArrayList<>(proto.getAnalogIdsList()),
        null, // ledStrings - excluded as per request
        new ArrayList<>(proto.getLedLaneColorOverridesList()),
        voltageConfigs);
  }
}
