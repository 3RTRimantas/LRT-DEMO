package com.collector_app;

import android.util.Log;

import androidx.annotation.NonNull;

import com.facebook.react.bridge.Promise;
import com.facebook.react.bridge.ReactApplicationContext;
import com.facebook.react.bridge.ReactContextBaseJavaModule;
import com.facebook.react.bridge.ReactMethod;
import com.facebook.react.bridge.ReadableMap;

import java.util.HashMap;
import java.util.Map;

/**
 * JAVA natyvusis modulis Gemius priemonėms (Android).
 */
public class GemiusModule extends ReactContextBaseJavaModule {
    private static final String TAG = "GemiusModule";
    private static final String MODULE_NAME = "GemiusModule";

    private String siteId = null;

    public GemiusModule(ReactApplicationContext reactContext) {
        super(reactContext);
    }

    @NonNull
    @Override
    public String getName() {
        return MODULE_NAME;
    }

    @Override
    public Map<String, Object> getConstants() {
        final Map<String, Object> constants = new HashMap<>();
        constants.put("platform", "android");
        return constants;
    }

    @ReactMethod
    public void setup(String siteId, Promise promise) {
        try {
            this.siteId = siteId;
            Log.i(TAG, "Gemius inicijuota, siteId=" + siteId);
            promise.resolve("setup:" + siteId);
        } catch (Exception e) {
            promise.reject("GEMIUS_SETUP_ERROR", e.getMessage());
        }
    }

    @ReactMethod
    public void trackEvent(String eventName, ReadableMap payload, Promise promise) {
        try {
            if (siteId == null) {
                promise.reject("GEMIUS_NOT_SETUP", "Pirmiausia iskvieskite setup()");
                return;
            }
            // Cia butu oficialaus Gemius SDK kvietimas (Prism/Audience).
            Log.i(TAG, "Gemius ivykis: " + eventName + " " + payload.toHashMap());
            promise.resolve("tracked:" + eventName);
        } catch (Exception e) {
            promise.reject("GEMIUS_TRACK_ERROR", e.getMessage());
        }
    }
}
