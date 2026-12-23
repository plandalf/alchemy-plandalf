require "alchemy_cms"
require "uri"
require_relative "plandalf_fields"
require_relative "plandalf_view"

module AlchemyPlandalf
  FILE = "config/initializers/alchemy_plandalf.rb"
  def self.settings(host: "admin.plandalf.dev", mode: "live", load_on_every_page: false)
    unless host.is_a?(String) && host.size <= 253 && /\A([a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?\.)+plandalf\.dev\z/i.match?(host)
      raise ArgumentError, "#{FILE} invalid host. Enter a subdomain like shop.plandalf.dev without https://."
    end
    raise ArgumentError, "#{FILE} invalid Mode. Choose live or test." unless %w[live test].include?(mode)
    unless [true, false].include?(load_on_every_page)
      raise ArgumentError, "#{FILE} choose true or false for load_on_every_page."
    end
    [host.downcase, mode, load_on_every_page]
  end

  def self.options
    settings(**Rails.application.config.x.alchemy_plandalf.to_h)
  end

  class Engine < Rails::Engine
    config.to_prepare do
      next unless Rails.application.config.x.alchemy_plandalf.is_a?(Hash)
      AlchemyPlandalf.options
      AlchemyPlandalf.register
    end
  end
end
