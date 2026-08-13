FactoryBot.define do
  # Spree::Zone is defunct — it addressed its members by country and state row
  # id, and those are reference data now. The factories still build zones so
  # existing specs load, but a zone has no members and matches nothing.
  # Shipping geography belongs on :delivery_zone.
  factory :zone, class: Spree::Zone do
    name        { generate(:random_string) }
    description { generate(:random_string) }

    factory :zone_with_country do
      kind { :country }

      factory :global_zone, class: Spree::Zone do
        name { 'GlobalZone' }
      end
    end
  end
end
