class CreateShifts < ActiveRecord::Migration[8.1]
  def change
    create_table :shifts do |t|
      t.references :user, null: false, foreign_key: true
      t.references :workplace, null: false, foreign_key: true
      t.references :category, null: false, foreign_key: true
      t.date :date, null: false
      t.integer :period, null: false
      t.text :notes

      t.timestamps
    end

    add_index :shifts, [ :user_id, :date, :period ], unique: true
    add_index :shifts, [ :user_id, :date ]
  end
end
