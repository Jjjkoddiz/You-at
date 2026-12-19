class CreateComments < ActiveRecord::Migration[8.1]
  def change
    create_table :comments do |t|
      t.references :internship, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true

      t.references :comment,
                   foreign_key: { to_table: :comments }

      t.string :kind, null: false, default: "question"
      t.string :title
      t.text :body, null: false

      t.timestamps
    end
  end
end