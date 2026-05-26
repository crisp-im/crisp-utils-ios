Pod::Spec.new do |s|
  s.name             = 'CrispDomain'
  s.version          = ENV.fetch('POD_VERSION', '0.0.0')
  s.summary          = 'Foundational Swift utilities shared across the Crisp iOS App and SDK.'
  s.homepage         = 'https://github.com/crisp-im/crisp-utils-ios'
  s.author           = 'Crisp IM SAS'
  s.license          = { :type => 'MIT', :file => 'LICENSE' }
  s.source           = { :git => 'https://github.com/crisp-im/crisp-utils-ios.git', :tag => s.version.to_s }

  s.swift_version    = '6.0'
  s.ios.deployment_target = '14.0'
  s.osx.deployment_target = '11.0'

  s.source_files     = 'Sources/CrispDomain/**/*.swift'
  s.dependency 'CrispUtils', s.version.to_s
end
