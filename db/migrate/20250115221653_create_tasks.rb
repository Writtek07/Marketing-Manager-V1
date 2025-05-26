class CreateTasks < ActiveRecord::Migration[7.2]
  def change
    create_table :tasks do |t|
      t.string :name
      t.string :file_path
      t.text :content_sid
      t.integer :daily_limit, default: 0
      t.integer :current_line, default: 0
      t.integer :success_count, default: 0
      t.integer :failure_count, default: 0
      t.boolean :completed, default: false

      t.timestamps
    end
  end
end
