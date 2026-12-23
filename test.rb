# Run with bin/rails runner in an installed Alchemy application.
require "nokogiri"
pd = AlchemyPlandalf
def check(condition)
  raise caller.first unless condition
end

%w[plandalf.dev bad..plandalf.dev shop.plandalf.dev.evil -bad.plandalf.dev].each do |host|
  begin
    pd.settings(host: host)
    raise "Accepted bad host"
  rescue ArgumentError => error
    check(error.message.include?(pd::FILE))
  end
end
check(pd.settings == ["admin.plandalf.dev", "live", false])
check(pd.slug(" &nbsp;https://example.org/buy/course_8/?x#f\n", link: true) == "course_8")
check(!pd.slug("https://example.org/", link: true))
check(!pd.slug("bad <"))
check(!pd.slug("https://example.org/timer"))
check(pd.error("plandalf_buy", :opens_as, "evil"))
check(pd.error("plandalf_buy", :checkout_link, nil))
check(pd.error("plandalf_timer", :timer_slug, "x/y"))
check(pd.error("plandalf_buy", :mode, "sandbox"))
check(Alchemy::Ingredient < pd::Validation)
pd::ELEMENTS.each do |name, (_, keys)|
  defs = Alchemy::Element.definitions.select { |d| d.name == name }
  check(defs.size == 1 && defs.first.ingredients.map(&:role) == keys.map(&:to_s))
end
view = Alchemy::PagesController.new.view_context
request = ActionDispatch::TestRequest.create
request.content_security_policy = ActionDispatch::ContentSecurityPolicy.new { |p| p.default_src :self }
view.define_singleton_method(:request) { request }
view.define_singleton_method(:element_preview_code_attributes) { |_| {} }
values = pd::FIELDS.transform_values(&:first).merge(checkout_link: "course", button_text: "<script>", css_class: '" onclick="evil')
element = Struct.new(:name).new("plandalf_buy")
element.define_singleton_method(:value_for) { |key| values[key] }
html = pd.render(view, element) + pd.render(view, element)
doc = Nokogiri::HTML.fragment(html)
check(doc.css("script[async]").size == 1 && doc.css("script").size == 1)
check(doc.css("[onclick]").empty? && doc.at_css("button").text == "<script>")
values[:timer_slug] = "bad link"
check(pd.render(view, element).nil?)
check(view.tag.p("[plandalf_buy link=course]") == "<p>[plandalf_buy link=course]</p>")
rules = request.content_security_policy.directives
origin = "https://#{pd.options.first}"
{
  "script-src-elem" => [origin, "https://js.stripe.com", "https://*.js.stripe.com", "https://*.paypal.com", "https://*.paypalobjects.com"],
  "frame-src" => [origin, "https://js.stripe.com", "https://*.js.stripe.com", "https://hooks.stripe.com", "https://*.paypal.com"],
  "connect-src" => [origin, "https://countdown.plandalf.dev", "https://api.stripe.com", "https://*.paypal.com", "https://fonts.googleapis.com", "https://fonts.gstatic.com"],
  "style-src-elem" => ["'unsafe-inline'", "https://fonts.googleapis.com"],
  "style-src-attr" => ["'unsafe-inline'"],
  "font-src" => ["data:", "https://fonts.gstatic.com"],
  "img-src" => ["data:", origin, "https://plandalf.dev", "https://*.r2.cloudflarestorage.com", "https://*.paypalobjects.com"]
}.each { |key, items| check((items - rules.fetch(key)).empty?) }
puts "Registration, validation, markup and policy checks passed"
