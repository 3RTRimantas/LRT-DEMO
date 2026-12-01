package com.demo.reader_app;

import android.os.Bundle;

import io.flutter.embedding.android.FlutterActivity;
import io.flutter.embedding.engine.FlutterEngine;
import io.flutter.plugin.common.MethodChannel;

/**
 * JAVA natyvioji Android dalis (Flutter embedding).
 */
public class MainActivity extends FlutterActivity {
    private static final String CHANNEL = "com.demo.reader_app/native";

    @Override
    public void configureFlutterEngine(FlutterEngine flutterEngine) {
        super.configureFlutterEngine(flutterEngine);
        new MethodChannel(flutterEngine.getDartExecutor().getBinaryMessenger(), CHANNEL)
                .setMethodCallHandler((call, result) -> {
                    if ("deviceInfo".equals(call.method)) {
                        result.success(android.os.Build.MODEL);
                    } else {
                        result.notImplemented();
                    }
                });
    }
}
