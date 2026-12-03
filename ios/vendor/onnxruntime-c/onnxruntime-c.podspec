# Binary half of ONNX Runtime, version-pinned to match onnxruntime-objc.
#
# CocoaPods trunk still points onnxruntime-c at
# https://download.onnxruntime.ai/pod-archive-onnxruntime-c-*.zip
# That host presents a certificate for *.azureedge.net (curl 60) and the
# archive is 404. scripts/ios/fetch_onnxruntime_pod.py fills Headers/,
# LICENSE, and onnxruntime.xcframework/ from the official NuGet package
# Microsoft.ML.OnnxRuntime at s.version. Do not bump s.version without a
# sha512 pin in that script.
Pod::Spec.new do |s|
  s.name = 'onnxruntime-c'
  s.version = '1.25.0'
  s.summary = 'ONNX Runtime C/C++ xcframework from the official NuGet package.'
  s.homepage = 'https://www.nuget.org/packages/Microsoft.ML.OnnxRuntime/1.25.0'
  s.license = { :type => 'MIT', :file => 'LICENSE' }
  s.author = { 'ONNX Runtime' => 'onnxruntime@microsoft.com' }
  s.source = { :path => '.' }

  s.platform = :ios, '15.1'
  s.ios.deployment_target = '15.1'

  s.vendored_frameworks = 'onnxruntime.xcframework'
  s.static_framework = true
  s.weak_frameworks = 'CoreML'
  s.libraries = 'c++'
  s.ios.frameworks = [
    'CoreFoundation',
    'Foundation',
    'Network',
    'Security',
    'SystemConfiguration',
    'UIKit',
  ]
  s.source_files = 'Headers/*.h'
  s.preserve_paths = ['LICENSE']
  s.pod_target_xcconfig = {
    'OTHER_CPLUSPLUSFLAGS' => '-fvisibility=hidden -fvisibility-inlines-hidden',
  }
end
