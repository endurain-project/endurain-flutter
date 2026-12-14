# Applied only when the Wear OS link is left out (-Pendurain.wearable=false),
# a build that packages no Google Play Services. geolocator_android keeps its
# fused-location client, which refers to those classes; it never creates it
# without them, since it catches the missing classes and uses Android's
# LocationManager instead.
-dontwarn com.google.android.gms.**
