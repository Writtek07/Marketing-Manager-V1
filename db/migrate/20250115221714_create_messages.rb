class CreateMessages < ActiveRecord::Migration[7.2]
  def change
    create_table :messages do |t|
      t.references :task, null: false, foreign_key: true
      t.string :phone_number
      t.string :name
      t.boolean :sent, default: false
      t.datetime :sent_at    

      t.timestamps
    end
  end
end
