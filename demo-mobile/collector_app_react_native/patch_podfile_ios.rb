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

File.write(podfile, s)
