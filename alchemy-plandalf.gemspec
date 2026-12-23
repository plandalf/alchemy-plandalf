Gem::Specification.new do |s|
  s.name = "alchemy-plandalf"
  s.version = "1.0.0"
  s.authors = ["Plandalf"]
  s.email = "hello@plandalf.com"
  s.summary = "Plandalf Checkouts and Deadline timers for Alchemy CMS"
  s.homepage = "https://github.com/plandalf/alchemy-plandalf"
  s.license = "MIT"
  s.required_ruby_version = ">= 3.1"
  s.files = Dir["lib/**/*.rb", "app/**/*.erb", "config/**/*.yml", "logo.png", "README.md", "CHANGELOG.md", "LICENSE"]
  s.add_dependency "alchemy_cms", "~> 8.4"
end
