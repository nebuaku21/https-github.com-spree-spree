module Spree
  # DEFUNCT — being replaced by {Spree::DeliveryZone} for shipping and by the
  # tax provider for tax (see docs/plans/6.0-delivery-zones.md Phase D and
  # docs/plans/6.0-tax-provider.md Phase 5).
  #
  # Zones addressed their members by country and state row id. Countries and
  # states became reference data rather than records in 6.0
  # (docs/plans/6.0-drop-country-state-models.md), so there are no ids left to
  # match on and every geography method here is inert: `match` finds nothing,
  # `include?` is false, and the member lists are empty. The model stays
  # loadable only so the tax rewrite has something to delete rather than a
  # missing constant.
  #
  # Nothing new should be built on this. Shipping geography belongs on
  # DeliveryZone, which matches by ISO code.
  class Zone < Spree.base_class
    has_prefix_id :zone

    include Spree::UniqueName

    with_options dependent: :destroy, inverse_of: :zone do
      has_many :zone_members, class_name: 'Spree::ZoneMember'
      has_many :tax_rates
    end

    scope :with_default_tax, -> { where(default_tax: true) }

    after_save :remove_defunct_members
    after_save :remove_previous_default, if: %i[default_tax? saved_change_to_default_tax?]

    alias members zone_members
    accepts_nested_attributes_for :zone_members, allow_destroy: true, reject_if: proc { |a| a['zoneable_id'].blank? }

    self.whitelisted_ransackable_attributes = ['description']

    def self.default_tax
      Spree::Current.default_tax_zone
    end

    # @return [ActiveRecord::Relation] always empty — see the class note
    def self.potential_matching_zones(_zone)
      none
    end

    # @return [nil] always — see the class note
    def self.match(_address_or_country)
      nil
    end

    def kind
      if self[:kind].present?
        self[:kind]
      else
        not_nil_scope = members.where.not(zoneable_type: nil)
        zone_type = not_nil_scope.order('created_at ASC').pluck(:zoneable_type).last
        zone_type&.demodulize&.underscore
      end
    end

    def country?
      kind == 'country'
    end

    def state?
      kind == 'state'
    end

    # @return [Boolean] always false — see the class note
    def include?(_address)
      false
    end

    # @return [Array] always empty — see the class note
    def country_list
      []
    end

    def <=>(other)
      name <=> other.name
    end

    # @return [Array] always empty — see the class note
    def zoneables
      []
    end

    def country_ids
      []
    end

    def state_ids
      []
    end

    # Members can no longer be set by id — see the class note.
    def country_ids=(_ids)
      zone_members.destroy_all
    end

    def state_ids=(_ids)
      zone_members.destroy_all
    end

    # @return [Boolean] always false — see the class note
    def contains?(_target)
      false
    end

    # @return [Array] always empty — see the class note
    def state_list
      []
    end

    def state_list_for(_country)
      []
    end

    private

    def remove_defunct_members
      zone_members.defunct_without_kind(kind).destroy_all if zone_members.any?
    end

    def remove_previous_default
      Spree::Zone.with_default_tax.where.not(id: id).update_all(default_tax: false)
    end

    def set_zone_members(ids, type)
      zone_members.destroy_all
      ids.reject(&:blank?).map do |id|
        member = ZoneMember.new
        member.zoneable_type = type
        member.zoneable_id = id
        members << member
      end
    end

  end
end
