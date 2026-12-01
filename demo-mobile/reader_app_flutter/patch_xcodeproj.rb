# Runner.xcodeproj pataisymai demo IPA buildui (CI):
#  - GemiusTracker.h/.m įtraukimas į Runner grupę ir target'ą
#  - Swift compatibility bibliotekų paieškos keliai ir link flag'ai
#    (statiniai Swift pod'ai be frameworks integracijos)

require 'xcodeproj'

p = Xcodeproj::Project.open('ios/Runner.xcodeproj')
t = p.targets.first
g = p.main_group.groups.detect { |gr| gr.display_name == 'Runner' }
abort('Runner group not found') unless g

%w[GemiusTracker.h GemiusTracker.m].each do |n|
  next if g.files.any? { |f| f.display_name == n }
  r = g.new_reference(n)
  t.add_file_references([r]) unless n == 'GemiusTracker.h'
end

t.build_configurations.each do |config|
  config.build_settings['LIBRARY_SEARCH_PATHS'] = '$(inherited) "$(TOOLCHAIN_DIR)/usr/lib/swift/$(PLATFORM_NAME)" "$(DT_TOOLCHAIN_DIR)/usr/lib/swift/$(PLATFORM_NAME)"'
  config.build_settings['OTHER_LDFLAGS'] = '$(inherited) -lswiftCompatibility50 -lswiftCompatibility51 -lswiftCompatibility56 -lswiftCompatibilityConcurrency -lswiftCompatibilityDynamicReplacements'
end

p.save
