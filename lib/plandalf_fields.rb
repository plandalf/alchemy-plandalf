module AlchemyPlandalf
  NOTE = "Add your site's address in Plandalf under Settings > Advanced > Test domains and connect a Stripe test account. Without both the checkout is live even when you choose Test."
  TIMER = "Deadline timers need your shop's own Plandalf host."
  FIELDS = {
    checkout_link: [nil, nil, "Paste a Checkout link or enter a slug like spring-sale."],
    button_text: ["Buy now"],
    opens_as: ["modal", [["Centred box", "modal"], ["Panel from the side", "slideout"], ["Sheet from the bottom", "bottom"], ["Full screen", "fullscreen"]]],
    checkout_size: ["standard", [["Standard", "standard"], ["Compact", "compact"], ["Wide", "wide"], ["Full screen", "fullscreen"]]],
    timer_slug: [nil, nil, TIMER],
    alignment: ["left", [["Left", "left"], ["Centre", "center"], ["Right", "right"]]],
    css_class: ["plandalf-buy", nil, "The starter style is used until you enter your own class."],
    mode: ["default", [["Site default", "default"], ["Live", "live"], ["Test", "test"]], NOTE],
    shows_as: ["inline", [["In the page", "inline"], ["Floating bar", "bar"], ["Strip at the top of the page", "banner"]]]
  }.freeze
  ELEMENTS = {
    "plandalf_buy" => ["Open a Checkout from a button.", %i[checkout_link button_text opens_as checkout_size timer_slug alignment css_class mode]],
    "plandalf_inline" => ["Place a Checkout in the page.", %i[checkout_link mode]],
    "plandalf_timer" => ["Show the time left before a deadline.", %i[timer_slug shows_as]]
  }.freeze

  def self.register
    ELEMENTS.each do |name, (hint, keys)|
      next if Alchemy::ElementDefinition.get(name)
      ingredients = keys.map do |key|
        default, choices, help = FIELDS.fetch(key)
        {role: key.to_s, type: choices ? "Select" : "Text", default: default, hint: help,
         settings: choices ? {select_values: choices, allow_clear: false} : {}}
      end
      Alchemy::ElementDefinition.add(name: name, hint: hint, ingredients: ingredients, page_cache: false)
    end
    Alchemy::PageDefinition.all.each do |layout|
      layout.elements |= ELEMENTS.keys if layout.elements.is_a?(Array) && !layout.layoutpage
    end
    Alchemy::Ingredient.include(Validation) unless Alchemy::Ingredient < Validation
  end

  def self.slug(input, link: false)
    value = input.to_s.gsub(/\A(?:[[:space:]]|&nbsp;)+|(?:[[:space:]]|&nbsp;)+\z/i, "")
    if link && value.match?(%r{\Ahttps?://}i)
      url = URI.parse(value)
      return unless url.host.present? && !url.userinfo
      value = url.path.split("/").last
    end
    value if /\A[a-z0-9_-]+\z/i.match?(value)
  rescue URI::InvalidURIError
    nil
  end

  def self.error(name, key, value)
    case key
    when :checkout_link
      "Invalid Checkout link. Paste a link or enter a slug like spring-sale." unless slug(value, link: true)
    when :timer_slug
      return if name == "plandalf_buy" && value.blank?
      "Invalid Timer slug. Enter a slug like spring-sale." unless slug(value)
    when :button_text
      "Missing Button text. Enter Buy now or another label." if value.blank?
    else
      choices = FIELDS.fetch(key)[1]
      if choices && !choices.map(&:last).include?(value)
        "Invalid #{key.to_s.humanize}. Choose #{choices.map(&:first).join(', ')}."
      end
    end
  end

  module Validation
    extend ActiveSupport::Concern
    included do
      validate :validate_plandalf_value, on: :update
    end

    def validate_plandalf_value
      return unless ELEMENTS.key?(element&.name) && !element.skip_ingredient_validations
      return unless ELEMENTS.fetch(element.name).last.include?(role.to_sym)
      message = AlchemyPlandalf.error(element.name, role.to_sym, value)
      errors.add(:value, message) if message
    end
  end
end
