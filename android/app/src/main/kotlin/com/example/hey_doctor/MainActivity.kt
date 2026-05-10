package com.example.hey_doctor

import android.Manifest
import android.content.Context
import android.content.pm.PackageManager
import android.location.Location
import android.location.LocationManager
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channelName = "hey_doctor/location"
    private val locationPermissionRequestCode = 4401
    private var pendingLocationResult: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                if (call.method == "getCurrentLocation") {
                    resolveCurrentLocation(result)
                } else {
                    result.notImplemented()
                }
            }
    }

    private fun resolveCurrentLocation(result: MethodChannel.Result) {
        if (!hasLocationPermission()) {
            if (pendingLocationResult != null) {
                result.error("REQUEST_IN_PROGRESS", "Location permission is pending.", null)
                return
            }
            pendingLocationResult = result
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                requestPermissions(
                    arrayOf(
                        Manifest.permission.ACCESS_FINE_LOCATION,
                        Manifest.permission.ACCESS_COARSE_LOCATION,
                    ),
                    locationPermissionRequestCode,
                )
            } else {
                result.error("LOCATION_DENIED", "Location permission denied.", null)
                pendingLocationResult = null
            }
            return
        }

        sendLastKnownLocation(result)
    }

    private fun hasLocationPermission(): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.M) {
            return true
        }
        return checkSelfPermission(Manifest.permission.ACCESS_FINE_LOCATION) ==
            PackageManager.PERMISSION_GRANTED ||
            checkSelfPermission(Manifest.permission.ACCESS_COARSE_LOCATION) ==
            PackageManager.PERMISSION_GRANTED
    }

    @Suppress("MissingPermission")
    private fun sendLastKnownLocation(result: MethodChannel.Result) {
        val locationManager = getSystemService(Context.LOCATION_SERVICE) as LocationManager
        val providers = listOf(LocationManager.GPS_PROVIDER, LocationManager.NETWORK_PROVIDER)
        var bestLocation: Location? = null

        for (provider in providers) {
            try {
                if (locationManager.isProviderEnabled(provider)) {
                    val location = locationManager.getLastKnownLocation(provider)
                    if (location != null &&
                        (bestLocation == null || location.accuracy < bestLocation!!.accuracy)
                    ) {
                        bestLocation = location
                    }
                }
            } catch (_: Exception) {
            }
        }

        if (bestLocation == null) {
            result.error("LOCATION_UNAVAILABLE", "No recent device location is available.", null)
            return
        }

        result.success(
            mapOf(
                "lat" to bestLocation!!.latitude,
                "lng" to bestLocation!!.longitude,
            ),
        )
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode != locationPermissionRequestCode) {
            return
        }

        val result = pendingLocationResult ?: return
        pendingLocationResult = null

        if (grantResults.any { it == PackageManager.PERMISSION_GRANTED }) {
            sendLastKnownLocation(result)
        } else {
            result.error("LOCATION_DENIED", "Location permission denied.", null)
        }
    }
}
