package com.example.rexar

import com.learntoflutter.flutter_embed_unity_android.unity.FakeUnityPlayerActivity

// Unity AR Foundation expects the host activity to expose `mUnityPlayer`;
// FakeUnityPlayerActivity (extends FlutterActivity) provides it.
class MainActivity : FakeUnityPlayerActivity()
