# iOS Podfile pataisymai demo IPA buildui (CI):
#  - use_modular_headers! (Firebase Swift podams)
#  - gRPC podai be modular headers (CocoaPods #9266 modulemap klaida)
#  - Xcode 26+: -GCC_WARN_INHIBIT_ALL_WARNINGS skaitomas kaip neleistinas -G
#  - Swift compatibility biblioteku keliai statiniams Swift podams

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

unless s.include?('xcode26 fix')
  s = s.sub(/(react_native_post_install\([^)]*\))/m) do
    $1 + <<-'PATCH'

    # xcode26 fix: -G flagas + swift compatibility bibliotekos
    installer.pods_project.targets.each do |target|
      next unless target.respond_to?(:source_build_phase)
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
    installer.aggregate_targets.map(&:user_project).uniq.each do |proj|
      proj.native_targets.each do |t|
        t.build_configurations.each do |config|
          config.build_settings['LIBRARY_SEARCH_PATHS'] = '$(inherited) "$(TOOLCHAIN_DIR)/usr/lib/swift/$(PLATFORM_NAME)" "$(DT_TOOLCHAIN_DIR)/usr/lib/swift/$(PLATFORM_NAME)"'
          config.build_settings['OTHER_LDFLAGS'] = '$(inherited) -lswiftCompatibility50 -lswiftCompatibility51 -lswiftCompatibility56 -lswiftCompatibilityConcurrency -lswiftCompatibilityDynamicReplacements'
        end
      end
      proj.save
    end

    Dir.glob('Pods/Target Support Files/**/*.xcconfig').each do |f|
      next unless File.file?(f)
      c = File.read(f)
      n = c.gsub(/-weak_framework "?FirebaseFirestoreInternal"?/, '')
      File.write(f, n) if n != c
    end
PATCH
  end
end

File.write(podfile, s)
