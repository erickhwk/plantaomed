class RemoveNotifyTimeFromSubscribers < ActiveRecord::Migration[8.1]
  def change
    remove_column :subscribers, :notify_time, :time, default: "19:00:00", null: false
  end
end
