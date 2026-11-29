class Invoice < ApplicationRecord
  belongs_to :booking
  belongs_to :user

  STATUSES = %w[pending paid cancelled].freeze

  validates :amount, presence: true, numericality: { greater_than_or_equal_to: 0 }
  validates :status, presence: true, inclusion: { in: STATUSES }

  def status_ru
    case status
    when "pending" then "Ожидает оплаты"
    when "paid" then "Оплачен"
    when "cancelled" then "Отменен"
    else status
    end
  end
end