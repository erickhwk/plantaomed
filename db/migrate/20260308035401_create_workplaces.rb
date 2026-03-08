class CreateWorkplaces < ActiveRecord::Migration[8.1]
  def change
    create_table :workplaces do |t|
      t.references :user, null: false, foreign_key: true
      t.string :name, null: false
      t.string :color, default: "#6B7280"
      t.boolean :active, default: true, null: false

      t.timestamps
    end

    add_index :workplaces, [ :user_id, :name ], unique: true
    add_index :workplaces, [ :user_id, :active ]
  end
end
