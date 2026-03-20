package com.example.itplaneta_mobile

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import com.yandex.mapkit.MapKitFactory

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        // Инициализация MapKit должна быть до super.configureFlutterEngine
        MapKitFactory.setApiKey("c58702b1-c779-4889-83e6-f9c9e61967d1")
        MapKitFactory.initialize(this)

        super.configureFlutterEngine(flutterEngine)
    }
}