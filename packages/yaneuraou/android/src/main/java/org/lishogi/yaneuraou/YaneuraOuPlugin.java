package org.lishogi.yaneuraou;

import androidx.annotation.NonNull;
import io.flutter.embedding.engine.plugins.FlutterPlugin;
import io.flutter.plugin.common.MethodChannel;
import java.io.File;

/** Tells Dart where Android installed the engine. */
public class YaneuraOuPlugin implements FlutterPlugin {
  private MethodChannel channel;

  @Override
  public void onAttachedToEngine(@NonNull FlutterPluginBinding binding) {
    channel = new MethodChannel(binding.getBinaryMessenger(), "org.lishogi/yaneuraou");
    channel.setMethodCallHandler(
        (call, result) -> {
          if (call.method.equals("executablePath")) {
            String directory =
                binding.getApplicationContext().getApplicationInfo().nativeLibraryDir;
            File executable = new File(directory, "libyaneuraou.so");
            result.success(executable.exists() ? executable.getPath() : null);
          } else {
            result.notImplemented();
          }
        });
  }

  @Override
  public void onDetachedFromEngine(@NonNull FlutterPluginBinding binding) {
    channel.setMethodCallHandler(null);
    channel = null;
  }
}
