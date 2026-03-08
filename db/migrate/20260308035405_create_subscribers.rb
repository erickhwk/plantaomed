class CreateSubscribers < ActiveRecord::Migration[8.1]
  def change
    create_table :subscribers do |t|
      t.references :share_link, null: false, foreign_key: true
      t.string :name, null: false
      t.string :email, null: false
      t.boolean :notify_push, default: true, null: false
      t.boolean :notify_email, default: false, null: false

      t.timestamps
    end

    add_index :subscribers, [ :share_link_id, :email ], unique: true
  end
end
