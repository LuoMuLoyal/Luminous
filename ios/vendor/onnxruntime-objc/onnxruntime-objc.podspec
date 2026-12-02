# Objective-C bindings for ONNX Runtime 1.25.0 (Core subspec only).
#
# CocoaPods trunk downloads these sources from download.onnxruntime.ai, which
# no longer serves them (certificate SAN is *.azureedge.net, then 404).
# The files under objectivec/ are the Core sources from
# https://github.com/fs-eire/onnxruntime commit
# c86a05a3e78e46bbf87e376eaddbb9b4c3096852 (VERSION_NUMBER 1.25.0),
# MIT, Copyright Microsoft Corporation. The training API is omitted.
# The matching C library is onnxruntime-c, fetched from NuGet.
Pod::Spec.new do |s|
  s.name = 'onnxruntime-objc'
  s.version = '1.25.0'
  s.summary = 'ONNX Runtime Objective-C API (vendored Core sources).'
  s.homepage = 'https://www.nuget.org/packages/Microsoft.ML.OnnxRuntime/1.25.0'
  s.license = { :type => 'MIT', :file => 'LICENSE' }
  s.author = { 'ONNX Runtime' => 'onnxruntime@microsoft.com' }
  s.source = { :path => '.' }

  s.platform = :ios, '15.1'
  s.ios.deployment_target = '15.1'
  s.static_framework = true
  s.requires_arc = true

  s.dependency 'onnxruntime-c', '1.25.0'

  s.source_files = 'objectivec/**/*.{h,mm}'
  s.public_header_files = 'objectivec/include/*.h'
  s.preserve_paths = ['LICENSE']

  s.compiler_flags = [
    '-std=c++17',
    '-fobjc-arc-exceptions',
    '-Wall',
    '-Wextra',
    '-Werror',
  ]
  s.pod_target_xcconfig = {
    'HEADER_SEARCH_PATHS' => '"$(PODS_TARGET_SRCROOT)/objectivec" "$(PODS_TARGET_SRCROOT)/objectivec/include" "$(PODS_ROOT)/Headers/Public/onnxruntime-c"',
    'OTHER_CPLUSPLUSFLAGS' => '-fvisibility=hidden -fvisibility-inlines-hidden',
  }
end
