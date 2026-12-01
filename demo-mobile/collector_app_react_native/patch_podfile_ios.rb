# iOS Podfile pataisymai demo IPA buildui (CI):
#  - use_modular_headers! (Firebase Swift podams)
#  - gRPC podai be modular headers (CocoaPods #9266 modulemap klaida)

podfile = 'ios/Podfile'
s = File.read(podfile)

unless s.include?('use_modular_headers!')
  s = s.gsub(/^(prepare_react_native_project!)$/) { $1 + "\nuse_modular_headers!" }
end

unless s.include?("pod 'gRPC-Core'")
  s = s.sub(/use_native_modules!/) do |m|
    m + "\n  pod 'gRPC-Core', :modular_headers => false\n  pod 'gRPC-C++', :modular_headers => false\n  pod 'BoringSSL-GRPC', :modular_headers => false"
  end
end

unless s.include?('BoringSSL-GRPC fix')
  s = s.gsub(/^(\s*__apply_Xcode_12_5_M1_post_install_workaround\(installer\))\s*$/) do
    $1 + <<-'PATCH'

  # BoringSSL-GRPC fix: -GCC_WARN_INHIBIT_ALL_WARNINGS flagas Xcode 26+ klaidingai skaitomas kaip -G
  installer.pods_project.targets.each do |target|
    target.source_build_phase.files.each do |file|
      next unless file.settings && file.settings['COMPILER_FLAGS']
      flags = file.settings['COMPILER_FLAGS'].split
      cleaned = flags.reject { |flag| flag == '-G' || flag.start_with?('-GCC_WARN_INHIBIT_ALL') }
      file.settings['COMPILER_FLAGS'] = cleaned.join(' ') unless cleaned == flags
    end
    target.build_configurations.each do |config|
      %w[OTHER_CFLAGS OTHER_CPLUSPLUSFLAGS].each do |key|
        val = config.build_settings[key]
        next unless val
        cleaned = val.split.reject { |flag| flag == '-G' || flag.start_with?('-GCC_WARN_INHIBIT_ALL') }.join(' ')
        config.build_settings[key] = cleaned unless cleaned == val
      end
    end
  end
PATCH
  end
end

File.write(podfile, s)
