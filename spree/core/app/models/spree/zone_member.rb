module Spree
  # DEFUNCT alongside {Spree::Zone}. `zoneable` pointed at country and state
  # rows, which no longer exist, so the association is gone and a member is
  # now just the type/id pair it was storing.
  class ZoneMember < Spree.base_class
    belongs_to :zone, class_name: 'Spree::Zone', counter_cache: true, inverse_of: :zone_members

    validates :zone, presence: true
    validates :zoneable_id, uniqueness: { scope: spree_base_uniqueness_scope + [:zone_id, :zoneable_type] }, allow_nil: true

    # @return [nil] always — the countries and states it pointed at are gone
    def zoneable
      nil
    end

    scope :defunct_without_kind, ->(kind) do
      where('zoneable_id IS NULL OR zoneable_type != ?', "Spree::#{kind.classify}")
    end
  end
end
