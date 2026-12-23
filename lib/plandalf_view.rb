module AlchemyPlandalf
  def self.allow_sdk(request, origin)
    return unless request.respond_to?(:content_security_policy) && request.content_security_policy
    policy = request.content_security_policy.dup
    directives = policy.directives
    stripe = %w[https://js.stripe.com https://*.js.stripe.com]
    paypal = "https://*.paypal.com"
    objects = "https://*.paypalobjects.com"
    fonts = "https://fonts.googleapis.com"
    static = "https://fonts.gstatic.com"
    {
      "script-src-elem" => [origin, *stripe, paypal, objects],
      "frame-src" => [origin, *stripe, "https://hooks.stripe.com", paypal],
      "connect-src" => [origin, "https://countdown.plandalf.dev", "https://api.stripe.com", paypal, fonts, static],
      "style-src-elem" => ["'unsafe-inline'", fonts],
      "style-src-attr" => ["'unsafe-inline'"],
      "font-src" => ["data:", static],
      "img-src" => ["data:", origin, "https://plandalf.dev", "https://*.r2.cloudflarestorage.com", objects]
    }.each do |key, additions|
      fallback = {"script-src-elem" => "script-src", "frame-src" => "child-src",
                  "style-src-elem" => "style-src", "style-src-attr" => "style-src"}[key]
      base = directives[key] || directives[fallback] || directives["default-src"]
      directives[key] = (base - ["'none'"]) | additions if base.is_a?(Array)
    end
    request.content_security_policy = policy
  end

  def self.script(view, sitewide: false)
    host, _, every = options
    return if (sitewide && !every) || view.request.env["alchemy.plandalf"]
    view.request.env["alchemy.plandalf"] = true
    origin = "https://#{host}"
    allow_sdk(view.request, origin)
    view.tag.script("", src: "#{origin}/js/plandalf-sdk.js", async: true)
  end

  def self.render(view, element)
    name = element.name
    keys = ELEMENTS.fetch(name).last
    values = keys.to_h { |key| [key, element.value_for(key)] }
    return if values.any? { |key, value| error(name, key, value) }
    mode = values[:mode] == "default" ? options[1] : values[:mode]
    link = slug(values[:checkout_link], link: true)
    timer = slug(values[:timer_slug])
    preview = view.element_preview_code_attributes(element)
    html = case name
    when "plandalf_timer"
      view.tag.div("", **preview, data: {plandalf_promo: timer, plandalf_frame: values[:shows_as]})
    when "plandalf_inline"
      view.tag.div("", **preview, style: "margin:1em 0;isolation:isolate;width:100%",
        data: {plandalf_mount: link, plandalf_mode: mode})
    else
      data = {plandalf_present: link, plandalf_frame: values[:opens_as], plandalf_size: values[:checkout_size],
              plandalf_mode: mode, plandalf_apply_promo: timer}.compact
      starter = values[:css_class].to_s.strip == "plandalf-buy" ? "background:#12645e;color:#fff;font:inherit;font-weight:600;border:0;border-radius:4px;" : ""
      button = view.tag.button(values[:button_text], type: "button", class: values[:css_class].presence,
        style: "#{starter}float:none;width:auto;padding:.7em 1.2em;cursor:pointer", data: data)
      view.tag.div(button, **preview, style: "margin:1em 0;text-align:#{values[:alignment]}")
    end
    view.safe_join([html, script(view)])
  end
end
