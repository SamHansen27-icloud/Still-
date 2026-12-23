# Writes Still.xcodeproj so the app opens straight in Xcode. Mirrors project.yml.
# Usage: gem install xcodeproj && ruby scripts/make_xcodeproj.rb
require 'xcodeproj'
Dir.chdir(File.expand_path('..', __dir__))

project = Xcodeproj::Project.new('Still.xcodeproj')
project.root_object.attributes['LastUpgradeCheck'] = '1600'
project.build_configurations.each do |c|
  c.build_settings.merge!(
    'APP_ID_PREFIX' => 'com.samhansen27', 'MARKETING_VERSION' => '1.0.0', 'CURRENT_PROJECT_VERSION' => '1',
    'SWIFT_VERSION' => '5.0', 'IPHONEOS_DEPLOYMENT_TARGET' => '17.0', 'TARGETED_DEVICE_FAMILY' => '1',
    'CODE_SIGN_STYLE' => 'Automatic', 'ENABLE_USER_SCRIPT_SANDBOXING' => 'YES'
  )
end

def add_folder(parent, path, name)
  group = parent.new_group(name, path)
  Dir.children(group.real_path).sort.flat_map do |child|
    next [] if child.start_with?('.')
    full = group.real_path + child
    if full.directory? && full.extname != '.xcassets'
      add_folder(group, child, child)
    else
      [group.new_file(child)]
    end
  end
end

def fill(target, files)
  files.each do |f|
    case File.extname(f.path)
    when '.swift' then target.source_build_phase.add_file_reference(f)
    when '.xcassets', '.xcprivacy', '.ttf', '.txt' then target.resources_build_phase.add_file_reference(f)
    end
  end
end

def configure(target, settings)
  target.build_configurations.each do |c|
    c.build_settings.merge!('PRODUCT_NAME' => '$(TARGET_NAME)', 'GENERATE_INFOPLIST_FILE' => 'NO', **settings)
    %w[IPHONEOS_DEPLOYMENT_TARGET TARGETED_DEVICE_FAMILY SWIFT_VERSION CODE_SIGN_IDENTITY].each { |k| c.build_settings.delete(k) }
  end
end

shared = add_folder(project.main_group, 'Shared', 'Shared')
app = project.new_target(:application, 'Still', :ios, '17.0', nil, :swift)
fill(app, add_folder(project.main_group, 'App', 'App') + shared)
configure(app,
  'PRODUCT_BUNDLE_IDENTIFIER' => '$(APP_ID_PREFIX).still',
  'INFOPLIST_FILE' => 'App/Info.plist', 'CODE_SIGN_ENTITLEMENTS' => 'App/Still.entitlements',
  'ASSETCATALOG_COMPILER_APPICON_NAME' => 'AppIcon',
  'ASSETCATALOG_COMPILER_GLOBAL_ACCENT_COLOR_NAME' => 'AccentColor')

embed = app.new_copy_files_build_phase('Embed Foundation Extensions')
embed.symbol_dst_subfolder_spec = :plug_ins
extensions = project.main_group.new_group('Extensions', 'Extensions')
%w[ShieldConfiguration ShieldAction ActivityMonitor].each do |name|
  target = project.new_target(:app_extension, name, :ios, '17.0', nil, :swift)
  fill(target, add_folder(extensions, name, name) + shared)
  configure(target,
    'PRODUCT_BUNDLE_IDENTIFIER' => "$(APP_ID_PREFIX).still.#{name}",
    'INFOPLIST_FILE' => "Extensions/#{name}/Info.plist",
    'CODE_SIGN_ENTITLEMENTS' => "Extensions/#{name}/#{name}.entitlements", 'SKIP_INSTALL' => 'YES')
  app.add_dependency(target)
  embed.add_file_reference(target.product_reference).settings = { 'ATTRIBUTES' => ['RemoveHeadersOnCopy'] }
end

# Swift links Apple's frameworks by itself; a fixed SDK path would break on other Xcode versions.
project.targets.each { |t| t.frameworks_build_phase.clear }
project.objects.grep(Xcodeproj::Project::Object::PBXFileReference).select { |f| f.source_tree == 'DEVELOPER_DIR' }.each(&:remove_from_project)
project.frameworks_group.remove_from_project

project.save
scheme = Xcodeproj::XCScheme.new
scheme.configure_with_targets(app, nil)
scheme.save_as(project.path, 'Still', true)
