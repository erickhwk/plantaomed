class CreateUsers < ActiveRecord::Migration[8.1]
  def change
    create_table :users do |t|
      t.string :provider, null: false
      t.string :uid, null: false
      t.string :name, null: false
      t.string :email, null: false
      t.string :avatar_url
      t.boolean :notify_self, default: true, null: false
      t.time :notify_time, default: "19:00", null: false
      t.boolean :notify_push, default: true, null: false
      t.boolean :notify_email, default: false, null: false

      t.timestamps
    end

    add_index :users, :email, unique: true
    add_index :users, [ :provider, :uid ], unique: true
  end
end
