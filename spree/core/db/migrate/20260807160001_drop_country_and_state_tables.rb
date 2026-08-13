class DropCountryAndStateTables < ActiveRecord::Migration[7.2]
  def up
    # Countries and states are reference data supplied by the countries gem in
    # 6.0 (docs/plans/6.0-drop-country-state-models.md); every consumer names
    # them by ISO code, backfilled by spree:upgrade:migrate_country_state_isos.
    remove_column :spree_addresses, :country_id
    remove_column :spree_addresses, :state_id

    remove_column :spree_delivery_zone_members, :country_id
    remove_column :spree_delivery_zone_members, :state_id

    # Dropped explicitly: SQLite rebuilds a table to remove a column and
    # rewrites this index to the columns that survive, leaving it unique on
    # market_id alone — which would allow a market only one country.
    remove_index :spree_market_countries, name: 'index_spree_market_countries_on_market_id_and_country_id'
    remove_column :spree_market_countries, :country_id

    remove_column :spree_stock_locations, :country_id
    remove_column :spree_stock_locations, :state_id

    remove_column :spree_stores, :default_country_id

    drop_table :spree_states
    drop_table :spree_countries
  end

  def down
    raise ActiveRecord::IrreversibleMigration,
          'Countries and states are no longer database-backed; restore from a backup to go back.'
  end
end
