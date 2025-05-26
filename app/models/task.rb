class Task < ApplicationRecord
  mount_uploader :file_path, CsvUploader
  has_many :messages, dependent: :destroy
  validates :name, :daily_limit, :content_sid, presence: true
end
