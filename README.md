# Plandalf for Alchemy CMS

Place a Plandalf Buy button, inline Checkout or Deadline timer in an Alchemy page. The extension adds the elements to regular page layouts. Alchemy's existing editor permissions and forms control changes.

A seller needs a Plandalf account. Free for your first $2k in sales. Visitor browsers load the async script https://<host>/js/plandalf-sdk.js once on pages with a Plandalf element or on every page when enabled. No server requests to Plandalf or API keys.

## Install

In your Alchemy CMS app, download [alchemy-plandalf-1.0.0.gem](https://github.com/plandalf/alchemy-plandalf/releases/download/v1.0.0/alchemy-plandalf-1.0.0.gem). Place it in vendor/cache, add `gem "alchemy-plandalf", "1.0.0"` to Gemfile and run:

```sh
bundle install
bin/rails generate alchemy_plandalf:install
```

Edit config/initializers/alchemy_plandalf.rb. Set host to a subdomain such as shop.plandalf.dev, mode to live or test and load_on_every_page to true or false. Defaults are admin.plandalf.dev, live and false. The generator adds the sitewide script call before the closing body tag in app/views/layouts/application.html.erb. For a custom layout, include the same guarded call after the page content if you enable sitewide loading.

Restart Rails. In the page editor add a Plandalf element, fill its fields, save and publish the page.

Use your shop's own host for Deadline timers. Enter a Checkout link or slug, or a Timer slug. Choose a display style in the element options. Mode inherits the site setting (live by default). Add your site's address in Plandalf under Settings > Advanced > Test domains and connect a Stripe test account. Without both the checkout is live even when you choose Test.

Use the same content for phones and tablets. Repeat placement in any separate mobile template you maintain. Use a regular HTML page for the script. See https://plandalf.com/docs/help/troubleshooting#csp for content security policy settings.

Licence MIT. Author Plandalf.

The extension adds checkout sources to an existing Rails content security policy on requests that render the script. Clear page and proxy caches after configuration changes.

## Removal

Remove the gem from Gemfile and vendor/cache, run bundle install, restart Rails, clear the application's page cache and purge cached HTML at any proxy. You may also remove config/initializers/alchemy_plandalf.rb and the guarded layout call. Delete placed elements before removal if you want to discard their stored values.

Setup guide with screenshots: https://plandalf.com/docs/websites/alchemy-cms

Tested on Alchemy CMS 8.4.9, Rails 8.1.4.1, Ruby 3.4.8 and SQLite.
