require "rails/generators"

module AlchemyPlandalf
  module Generators
    class InstallGenerator < Rails::Generators::Base
      namespace "alchemy_plandalf:install"
      def configure
        path = "config/initializers/alchemy_plandalf.rb"
        create_file path, <<~RUBY unless File.exist?(path)
          # Use your own shop host for Deadline timers.
          # Add your site's address in Plandalf under Settings > Advanced > Test domains
          # and connect a Stripe test account. Without both the checkout is live even when you choose Test.
          Rails.application.config.x.alchemy_plandalf = {
            host: "admin.plandalf.dev", mode: "live", load_on_every_page: false
          }
        RUBY
        layout = "app/views/layouts/application.html.erb"
        hook = "<%= AlchemyPlandalf.script(self, sitewide: true) if defined?(AlchemyPlandalf::Engine) %>"
        if File.exist?(layout) && File.read(layout).include?("</body>")
          insert_into_file layout, "  #{hook}\n", before: "</body>"
        else
          say "Add this before the closing body tag for sitewide loading: #{hook}"
        end
      end
    end
  end
end
