/*
 * SPDX-FileCopyrightText: 2026 The LineageOS Project
 * SPDX-License-Identifier: Apache-2.0
 */

package com.android.internal.telephony.metrics;

/**
 * No-op replacement for the class removed from frameworks/opt/telephony.
 * The prebuilt MediaTek ImsService still calls these methods.
 */
public final class TelephonyMetrics {
    private static final TelephonyMetrics sInstance = new TelephonyMetrics();

    private TelephonyMetrics() {}

    public static TelephonyMetrics getInstance() {
        return sInstance;
    }

    public void writeOnRilTimeoutResponse(int phoneId, int serial, int request) {}

    public void writeOnRilSolicitedResponse(
            int phoneId, int serial, int error, int request, Object ret) {}

    public void writeRilAnswer(int phoneId, int serial) {}

    public void writeRilSendSms(int phoneId, int serial, int tech, int format, long messageId) {}
}
