# iOS Podfile pataisymai demo IPA buildui (CI):
#  - platform :ios, '14.0' (auth0_flutter reikalavimas) + use_modular_headers!
#  - gRPC podai be modular headers (CocoaPods #9266 modulemap klaida)
#  - Xcode 16 gRPC įspėjimo slopinimas
#  - FirebaseFirestoreInternal weak_framework flag'o šalinimas (statinis link'as)
#  - Swift compatibility bibliotekų paieškos keliai statiniams Swift podams

podfile = 'ios/Podfile'
s = File.read(podfile)

unless s.include?('use_modular_headers!')
  s = s.sub(/^\s*#\s*platform :ios, '[\d.]+'/) { "platform :ios, '14.0'\nuse_modular_headers!" }
  s = "use_modular_headers!\n" + s unless s.include?('use_modular_headers!')
end

unless s.include?("pod 'gRPC-Core'")
  s = s.gsub(/^(\s*flutter_install_all_ios_pods[^\n]*)$/) do
    $1 + "\n  pod 'gRPC-Core', :modular_headers => false\n  pod 'BoringSSL-GRPC', :modular_headers => false"
  end
end

unless s.include?('weak_framework fix')
  s = s.gsub(/^(\s*flutter_additional_ios_build_settings\(target\))\s*$/) do
    $1 + <<-'PATCH'

    # weak_framework fix + swift compatibility libs
    target.build_configurations.each { |config| config.build_settings['OTHER_CFLAGS'] = '$(inherited) -Wno-missing-template-arg-list-after-template-kw' }
    Dir.glob(File.join(File.dirname(__FILE__), 'Pods', 'Target Support Files', 'Pods-Runner', '*.xcconfig')).each do |f|
      c = File.read(f).gsub(/-weak_framework "?FirebaseFirestoreInternal"?/, '')
      c = c.sub(/^OTHER_LDFLAGS = (.*)$/) { "#{$1} -lswiftCompatibility50 -lswiftCompatibility51 -lswiftCompatibility56 -lswiftCompatibilityConcurrency -lswiftCompatibilityDynamicReplacements" }
      c << "\nLIBRARY_SEARCH_PATHS = $(inherited) \"$(TOOLCHAIN_DIR)/usr/lib/swift/$(PLATFORM_NAME)\" \"$(DT_TOOLCHAIN_DIR)/usr/lib/swift/$(PLATFORM_NAME)\""
      File.write(f, c)
    end
PATCH
  end
end

File.write(podfile, s)
